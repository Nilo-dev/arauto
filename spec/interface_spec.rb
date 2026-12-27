# Critérios de docs/specs/009-interface-resonance.md
require "cgi"
require "digest"
require "rack/test"
require "tmpdir"
require_relative "../app"

RSpec.describe "Interface Resonance" do
  include Rack::Test::Methods

  def app = Arauto::App

  let(:store) { Arauto::Store.new(":memory:") }
  let(:root) { File.expand_path("..", __dir__) }

  before do
    app.set :store, store
    app.set :password, nil
  end

  def read(path) = File.read(File.join(root, path), encoding: "UTF-8")

  def page
    get "/"
    last_response.body.dup.force_encoding("UTF-8")
  end

  def area(name) = page[%r{<section class="page" id="#{name}".*?<!-- /#{name} -->}m].to_s

  def save(params)
    post "/preferences", params.merge(csrf: page[/name="csrf" value="([^"]+)"/, 1])
  end

  it "usa o logo aprovado, sem alteração" do
    expect(Digest::SHA256.file(File.join(root, "public/logo.svg")).hexdigest)
      .to eq("acda1ca88157912f1858fca88f96eeb2bcba451153b5a33395b26bdc4d801daa")
    expect(page).to include('rel="icon" type="image/svg+xml" href="logo.svg"', 'src="logo.svg"')
    expect(read("views/login.erb")).to include("logo.svg")
    expect(read("views/authorize.erb")).to include("logo.svg")
  end

  it "tem quatro áreas e a navegação para elas" do
    %w[inicio narrar historico ajustes].each do |name|
      expect(area(name)).not_to be_empty, name
      expect(page).to match(/<a[^>]*data-nav[^>]*href="##{name}"/)
    end
  end

  it "põe a busca no Início e o buscador nos Ajustes" do
    expect(area("inicio")).to include('name="q"', "autofocus")
    expect(area("inicio")).not_to include('name="engine"', "<textarea")
    expect(area("ajustes")).to include('name="engine"', 'name="theme"', 'id="voice"', 'name="url"')
  end

  it "mostra só as duas narrações mais recentes no Início" do
    %w[primeira segunda terceira].each { |title| store.add_narration(title, "texto") }
    expect(area("inicio")).to include("terceira", "segunda")
    expect(area("inicio")).not_to include("primeira")
    expect(area("historico")).to include("primeira", 'type="search"')
  end

  it "diferencia histórico vazio de busca sem resultado" do
    expect(area("historico")).to include("Nada por aqui ainda")
    expect(area("historico")).to match(/id="no-match"[^>]*hidden/)
  end

  it "começa no tema escuro, sem nome" do
    expect(page).to include('<html lang="pt-BR" data-theme="dark">')
    expect(area("inicio")).to include(">Olá.<")
  end

  it "guarda tema e nome" do
    save(name: "Danilo", theme: "light")
    expect(last_response.location).to end_with("/#ajustes")
    expect(page).to include('data-theme="light"')
    expect(area("inicio")).to include(">Olá, Danilo.<")
    get "/login"
    follow_redirect!
    expect(last_response.body).to include('data-theme="light"')
  end

  it "recusa tema desconhecido e escapa o nome" do
    save(name: "<script>x</script>", theme: '"><script>')
    expect(page).to include('data-theme="dark"')
    expect(page).not_to include("<script>x")
  end

  it "exige CSRF nas preferências" do
    post "/preferences", name: "x", theme: "light"
    expect(last_response.status).to eq(403)
    expect(store.setting("theme")).to be_nil
  end

  it "mostra o estado do Claude e como ligar a cota" do
    app.set :shared, Dir.mktmpdir
    expect(area("inicio")).to include("Não conectado", "#cota-do-claude")
  ensure
    app.set :shared, File.join(root, "shared")
  end

  it "avisa quando a leitura da cota está antiga" do
    dir = Dir.mktmpdir
    app.set :shared, dir
    File.write("#{dir}/enabled", "")
    File.write("#{dir}/usage.json", '{"result":"Current session: 5% used"}')
    expect(area("inicio")).not_to include("Leitura antiga")
    File.utime(Time.now - 3600, Time.now - 3600, "#{dir}/usage.json")
    expect(area("inicio")).to include("Leitura antiga", "5%")
  ensure
    app.set :shared, File.join(root, "shared")
  end

  it "oferece ouvir agora, player e velocidades" do
    expect(area("narrar")).to include('id="listen-now"')
    expect(page).to include('id="player"', 'id="pause"', 'id="stop"')
    %w[0.75 1 1.25 1.5 2].each { |rate| expect(area("ajustes")).to include(%(value="#{rate}")) }
  end

  it "não carrega nada de terceiros e pesa menos de 120 KB" do
    assets = Dir.glob(File.join(root, "public", "*.{css,js,woff2}"))
    expect(assets.sum { |file| File.size(file) }).to be < 120 * 1024
    expect(assets.map { |file| File.extname(file) }).to include(".woff2")
    expect(read("public/style.css")).not_to match(%r{url\(["']?(https?:)?//|@import})
    expect(page).not_to match(%r{<(script|img|link)[^>]+(src|href)="(https?:)?//})
    expect(File).to exist(File.join(root, "public", "inter-LICENSE.txt"))
  end

  describe "contraste" do
    def tokens(selector)
      block = read("public/style.css")[/^#{Regexp.escape(selector)} \{(.*?)\}/m, 1].to_s
      block.scan(/--([\w-]+):\s*(#\h{6});/).to_h
    end

    def luminance(hex)
      r, g, b = hex.delete("#").scan(/../).map do |pair|
        value = pair.to_i(16) / 255.0
        value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055)**2.4
      end
      (0.2126 * r) + (0.7152 * g) + (0.0722 * b)
    end

    def ratio(a, b)
      low, high = [luminance(a), luminance(b)].sort
      (high + 0.05) / (low + 0.05)
    end

    [":root", ':root[data-theme="light"]'].each do |selector|
      it "atende AA em #{selector}" do
        t = tokens(selector)
        %w[bg card].each do |background|
          %w[text muted accent green danger].each do |name|
            expect(ratio(t.fetch(name), t.fetch(background))).to be >= 4.5, "#{name} em #{background}"
          end
          %w[control orange].each do |name|
            expect(ratio(t.fetch(name), t.fetch(background))).to be >= 3, "#{name} em #{background}"
          end
        end
        expect(ratio(t.fetch("on-primary"), t.fetch("primary"))).to be >= 4.5
      end
    end
  end

  it "respeita movimento reduzido, safe area e falta de desfoque" do
    expect(read("public/style.css")).to include(
      "prefers-reduced-motion", "safe-area-inset-bottom", "@supports not", 'data-theme="system"'
    )
  end
end
