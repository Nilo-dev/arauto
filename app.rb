require "rack/utils"
require "securerandom"
require "sinatra/base"
require_relative "lib/store"

module Arauto
  class App < Sinatra::Base
    set :root, __dir__
    set :store, nil
    set :password, ENV["ARAUTO_PASSWORD"]
    set :database, ENV.fetch("ARAUTO_DB", File.join(__dir__, "data", "arauto.db"))
    enable :sessions
    secret = ENV["ARAUTO_SECRET"].to_s
    set :session_secret, secret.empty? ? SecureRandom.hex(64) : secret

    helpers do
      # Todo valor vindo do usuário passa por aqui na view.
      def h(value)
        Rack::Utils.escape_html(value.to_s)
      end

      def store
        settings.store || self.class.settings.set(:store, Store.new(settings.database)).store
      end

      def csrf_token
        session[:csrf] ||= SecureRandom.hex(32)
      end
    end

    before do
      protect_with_password
      check_csrf if request.post?
    end

    get "/" do
      @links = store.links
      @narrations = store.narrations
      @error = session.delete(:error)
      erb :index
    end

    post "/links" do
      with_validation { store.add_link(params[:title], params[:url]) }
    end

    post "/links/:id/delete" do
      store.delete_link(params[:id])
      redirect to("/")
    end

    post "/narrations" do
      with_validation { store.add_narration(params[:title], params[:text]) }
    end

    post "/narrations/:id/delete" do
      store.delete_narration(params[:id])
      redirect to("/")
    end

    private

    def with_validation
      yield
      redirect to("/")
    rescue Invalid => e
      session[:error] = e.message
      redirect to("/")
    end

    # Sem senha definida a página fica aberta, o que só serve para uso local.
    def protect_with_password
      password = settings.password.to_s
      return if password.empty?

      auth = Rack::Auth::Basic::Request.new(request.env)
      return if auth.provided? && auth.basic? && Rack::Utils.secure_compare(password, auth.credentials.last.to_s)

      headers["WWW-Authenticate"] = 'Basic realm="Arauto"'
      halt 401, "Senha necessária."
    end

    def check_csrf
      return if Rack::Utils.secure_compare(csrf_token, params[:csrf].to_s)

      halt 403, "Sessão expirada. Recarregue a página."
    end
  end
end
