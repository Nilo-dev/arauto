require "digest"
require "openssl"
require "rack/utils"
require "securerandom"
require "sinatra/base"
require_relative "lib/attempts"
require_relative "lib/connector"
require_relative "lib/favicon"
require_relative "lib/search"
require_relative "lib/session_secret"
require_relative "lib/store"
require_relative "lib/usage"
require_relative "lib/wallpapers"

module Arauto
  class App < Sinatra::Base
    THEMES = %w[dark light system].freeze
    MAX_NAME = 40
    STALE_AFTER = 30 * 60
    # nome => [padrão, mínimo, máximo]
    SLIDERS = { "dim" => [25, 0, 80], "blur" => [20, 0, 40], "opacity" => [70, 10, 95] }.freeze

    set :root, __dir__
    # As chamadas do Claude vêm de fora e não usam cookie.
    set :protection, allow_if: ->(env) { Connector::MACHINE.match?(env["PATH_INFO"]) }
    set :store, nil
    set :password, ENV["ARAUTO_PASSWORD"]
    set :database, ENV.fetch("ARAUTO_DB", File.join(__dir__, "data", "arauto.db"))
    set :attempts, Attempts.new
    set :favicon, Favicon.new
    set :shared, ENV.fetch("ARAUTO_SHARED", File.join(__dir__, "shared"))
    set :usage_wait, 15
    set :wallpapers, Wallpapers.new(File.join(__dir__, "public", "wallpapers"))
    set :version, ENV["ARAUTO_VERSION"]
    set :sessions, expire_after: 30 * 24 * 3600, same_site: :lax, httponly: true
    set :session_secret, (proc do
      @session_secret ||= SessionSecret.load(File.join(File.dirname(database), "session_secret"), ENV["ARAUTO_SECRET"])
    end)

    helpers do
      # Todo valor vindo do usuário passa por aqui na view.
      def h(value)
        Rack::Utils.escape_html(value.to_s)
      end

      def store
        settings.store || self.class.settings.set(:store, Store.new(settings.database)).store
      end

      def usage
        Usage.new(settings.shared)
      end

      def search_engine
        store.setting("search_engine") || Search::DEFAULT
      end

      def search_template
        return store.setting("search_url") if search_engine == "custom"

        Search::ENGINES.fetch(search_engine, Search::ENGINES[Search::DEFAULT]).last
      end

      def wallpapers
        settings.wallpapers
      end

      def wallpaper
        chosen = store.setting("wallpaper")
        wallpapers.known?(chosen) ? chosen : wallpapers.default
      end

      def slider(name)
        (store.setting(name) || SLIDERS.fetch(name).first).to_i
      end

      def glass?
        store.setting("glass") != "0"
      end

      # Endereço com o resumo do conteúdo: depois de um deploy, o cache antigo não vale.
      def asset(file)
        "#{file}?v=#{Digest::SHA256.file(File.join(settings.public_folder, file)).hexdigest[0, 10]}"
      end

      def version
        settings.version.to_s.empty? ? "desenvolvimento" : settings.version
      end

      def theme
        store.setting("theme") || THEMES.first
      end

      def display_name
        store.setting("name").to_s
      end

      # Iniciais que ficam no lugar do favicon quando o site não tem um.
      def initials(title)
        words = title.to_s.scan(/[[:alnum:]]+/)
        (words.size > 1 ? words.first(2).map { |word| word[0] }.join : words.first.to_s[0, 2]).upcase
      end

      def password?
        !settings.password.to_s.empty?
      end

      def authenticated?
        !password? || Rack::Utils.secure_compare(password_mark, session[:auth].to_s)
      end

      # Vai no cookie no lugar da senha; muda quando a senha muda.
      def password_mark
        OpenSSL::HMAC.hexdigest("SHA256", settings.session_secret, settings.password.to_s)
      end

      def csrf_token
        session[:csrf] ||= SecureRandom.hex(32)
      end
    end

    before do
      next if Connector::MACHINE.match?(request.path_info)

      check_csrf if request.post?
      next if request.path_info == "/login" || authenticated?

      # Depois do login, volta para a confirmação que o Claude pediu.
      session[:return_to] = request.fullpath if request.get? && request.path_info == "/oauth/authorize"
      redirect to("/login")
    end

    register Connector

    get "/login" do
      redirect to("/") if authenticated?
      erb :login
    end

    post "/login" do
      if settings.attempts.blocked?
        login_error(429, "Muitas tentativas. Espere um minuto.")
      elsif Rack::Utils.secure_compare(settings.password.to_s, params[:password].to_s)
        back = session[:return_to]
        session.clear
        session[:auth] = password_mark
        redirect to(back || "/")
      else
        settings.attempts.fail!
        login_error(401, "Senha incorreta.")
      end
    end

    post "/logout" do
      session.clear
      redirect to("/login")
    end

    get "/" do
      @links = store.links
      @narrations = store.narrations
      @error = session.delete(:error)
      erb :index
    end

    post "/usage/refresh" do
      halt 404 unless usage.enabled?
      begin
        session[:error] = "O servidor não respondeu. Veja: journalctl -u arauto-usage.service" unless usage.refresh(settings.usage_wait)
      rescue SystemCallError
        session[:error] = "Sem permissão para pedir a leitura. Rode o install-usage.sh de novo."
      end
      redirect to("/")
    end

    # POST para o termo não ficar em URL nem em log de acesso.
    post "/go" do
      text = params[:q].to_s
      redirect to("/") if text.strip.empty?
      redirect Search.destination(text, search_template), 303
    end

    post "/search-engine" do
      engine = params[:engine].to_s
      url = params[:url].to_s.strip
      if Search::ENGINES.key?(engine)
        store.save_setting("search_engine", engine)
      elsif engine == "custom" && Search.valid_template?(url)
        store.save_setting("search_url", url)
        store.save_setting("search_engine", engine)
      else
        session[:error] = "Informe um endereço http ou https com %s no lugar do termo."
      end
      redirect to("/#ajustes")
    end

    post "/preferences" do
      store.save_setting("name", params[:name].to_s.strip[0, MAX_NAME]) if params.key?(:name)
      store.save_setting("theme", params[:theme]) if THEMES.include?(params[:theme])
      redirect to("/#ajustes")
    end

    post "/appearance" do
      if params[:reset]
        store.save_setting("wallpaper", wallpapers.default)
        SLIDERS.each { |name, (default, _, _)| store.save_setting(name, default.to_s) }
        store.save_setting("glass", "1")
      else
        store.save_setting("wallpaper", params[:wallpaper].to_s) if wallpapers.known?(params[:wallpaper].to_s)
        SLIDERS.each do |name, (_, min, max)|
          value = Integer(params[name].to_s, 10, exception: false)
          store.save_setting(name, value.clamp(min, max).to_s) if value
        end
        store.save_setting("glass", params[:glass] == "1" ? "1" : "0") if params.key?(:glass)
      end
      redirect to("/#ajustes")
    end

    post "/links" do
      with_validation("/#ajustes") { store.add_link(params[:title], params[:url]) }
    end

    post "/links/:id" do
      halt 404 unless store.link(params[:id])

      with_validation("/#ajustes") { store.update_link(params[:id], params[:title], params[:url]) }
    end

    # A busca acontece quando o navegador pede a imagem, sem atrasar a página.
    get "/links/:id/icon" do
      request.session_options[:skip] = true
      link = store.link(params[:id]) or halt 404
      icon = store.icon(link["id"])
      unless icon
        type, data = settings.favicon.find(link["url"])
        icon = store.save_icon(link["id"], type, data)
      end
      halt 404 unless icon["type"]

      headers "content-type" => icon["type"],
              "cache-control" => "private, max-age=86400",
              "x-content-type-options" => "nosniff",
              "content-security-policy" => "default-src 'none'; style-src 'unsafe-inline'; sandbox"
      icon["data"]
    end

    post "/links/:id/delete" do
      store.delete_link(params[:id])
      redirect to("/#ajustes")
    end

    post "/narrations" do
      with_validation("/#historico") { store.add_narration(params[:title], params[:text]) }
    end

    post "/narrations/:id/delete" do
      store.delete_narration(params[:id])
      redirect to("/#historico")
    end

    private

    # Arquivo pedido com versão no endereço pode ficar guardado por muito tempo.
    def static!(*)
      # O cookie de sessão não pode ser regravado por arquivo estático: a resposta de um
      # deles, chegando depois de um envio, apagaria a mensagem de erro guardada ali.
      file = File.expand_path(Rack::Utils.unescape_path(request.path_info).sub(%r{\A/}, ""), settings.public_folder)
      request.session_options[:skip] = true if File.file?(file)

      versioned = request.path_info.match?(/\.(css|js|webp|woff2)\z/) && request.GET["v"] &&
                  File.file?(File.join(settings.public_folder, request.path_info))
      cache_control :public, :immutable, max_age: 31_536_000 if versioned
      super
    end

    def with_validation(back)
      yield
      redirect to(back)
    rescue Invalid => e
      session[:error] = e.message
      redirect to(back)
    end

    def login_error(code, message)
      status code
      @error = message
      erb :login
    end

    def check_csrf
      return if Rack::Utils.secure_compare(csrf_token, params[:csrf].to_s)

      halt 403, "Sessão expirada. Recarregue a página."
    end
  end
end
