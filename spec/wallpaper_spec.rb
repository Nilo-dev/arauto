# Critérios de docs/specs/010-wallpapers.md
require "cgi"
require "json"
require "rack/test"
require "tmpdir"
require_relative "../app"

RSpec.describe "Planos de fundo" do
  include Rack::Test::Methods

  def app = Arauto::App

  ROOT = File.expand_path("..", __dir__)
  PHOTOS = %w[ember-dunes forest alpine-lake coastline glacier ice-lake aurora silver-flow meadow tropical neon-city sakura obsidian aquamarine].freeze

  let(:store) { Arauto::Store.new(":memory:") }

  before do
    app.set :store, store
    app.set :password, nil
  end

  def page
    get "/"
    last_response.body.dup.force_encoding("UTF-8")
  end

  def csrf = page[/name="csrf" value="([^"]+)"/, 1]

  def save(params) = post("/appearance", params.merge(csrf: csrf))

  def body_tag = page[/<body[^>]*>/]

  it "traz o manifesto com arquivos, tamanhos e licença" do
    manifest = JSON.parse(File.read("#{ROOT}/public/wallpapers/manifest.json"))
    expect(manifest["wallpapers"].map { |item| item["id"] }).to eq(PHOTOS)
    manifest["wallpapers"].each do |item|
      expect(item["licenseStatus"]).to eq("CC0-1.0")
      item["variants"].each_value do |variant|
        expect(File.size("#{ROOT}/public/wallpapers/#{variant['path']}")).to eq(variant["bytes"])
      end
    end
    expect(File.read("#{ROOT}/public/wallpapers/LICENSE.md")).to include("CC0")
  end

  it "usa Ember Dunes e os padrões sem preferência gravada" do
    expect(body_tag).to include('data-wallpaper="ember-dunes"', "data-photo", 'data-glass="on"',
                                "--dim:0.25", "--blur:20px", "--opacity:0.7")
  end

  it "oferece dezesseis fundos com nome e miniatura preguiçosa" do
    (PHOTOS + %w[resonance solid]).each do |id|
      expect(page).to match(/<input type="radio" name="wallpaper" value="#{id}"/)
    end
    expect(page.scan(%r{<img[^>]*thumbnail\.webp\?v=\h+"[^>]*loading="lazy"}).size).to eq(PHOTOS.size)
  end

  it "pede cada variante só na orientação certa, com versão no endereço" do
    html = page
    expect(html).to match(/\.wallpaper \{[^}]*ember-dunes\/desktop\.webp\?v=\h+[^}]*65% center/)
    expect(html).to match(/\(max-width: 720px\) and \(orientation: portrait\)[^@]*ember-dunes\/mobile\.webp\?v=/)
    expect(html[%r{<style id="wall-style">.*?</style>}m]).not_to include("forest")
  end

  it "guarda o fundo e os ajustes" do
    save(wallpaper: "forest", dim: "40", blur: "8", opacity: "55", glass: "0")
    expect(last_response.location).to end_with("/#ajustes")
    expect(body_tag).to include('data-wallpaper="forest"', 'data-glass="off"', "--dim:0.4", "--blur:8px", "--opacity:0.55")
  end

  it "mantém a escolha e os ajustes gravados antes da coleção crescer" do
    { "wallpaper" => "coastline", "dim" => "40", "opacity" => "55" }.each { |key, value| store.save_setting(key, value) }
    expect(body_tag).to include('data-wallpaper="coastline"', "--dim:0.4", "--opacity:0.55")
  end

  it "limita valores fora da faixa e recusa fundo desconhecido" do
    save(wallpaper: "../../etc", dim: "500", blur: "-3", opacity: "abc")
    expect(body_tag).to include('data-wallpaper="ember-dunes"', "--dim:0.8", "--blur:0px", "--opacity:0.7")
  end

  it "restaura os padrões sem mexer em tema e nome" do
    post "/preferences", name: "Ana", theme: "light", csrf: csrf
    save(wallpaper: "solid", dim: "0")
    save(reset: "1")
    expect(body_tag).to include('data-wallpaper="ember-dunes"', "--dim:0.25")
    expect(store.setting("name")).to eq("Ana")
    expect(store.setting("theme")).to eq("light")
  end

  it "não carrega imagem nos fundos Resonance e sólido" do
    %w[resonance solid].each do |id|
      save(wallpaper: id)
      expect(body_tag).to include(%(data-wallpaper="#{id}"))
      expect(body_tag).not_to include("data-photo")
      expect(page[%r{<style id="wall-style">.*?</style>}m]).not_to include("webp")
    end
  end

  it "cai no padrão quando o fundo gravado não existe mais" do
    store.save_setting("wallpaper", "removido")
    expect(body_tag).to include('data-wallpaper="ember-dunes"')
  end

  it "continua de pé com o manifesto quebrado" do
    original = app.wallpapers
    Dir.mktmpdir do |dir|
      File.write("#{dir}/manifest.json", "{")
      app.set :wallpapers, Arauto::Wallpapers.new(dir)
      expect(body_tag).to include('data-wallpaper="resonance"')
      expect(last_response).to be_ok
    end
  ensure
    app.set :wallpapers, original
  end

  it "exige CSRF e login" do
    post "/appearance", wallpaper: "solid"
    expect(last_response.status).to eq(403)
    app.set :password, "segredo"
    get "/login"
    token = last_response.body[/name="csrf" value="([^"]+)"/, 1]
    post "/appearance", wallpaper: "solid", csrf: token
    expect(store.setting("wallpaper")).to be_nil
  ensure
    app.set :password, nil
  end

  it "usa o mesmo fundo no login" do
    app.set :password, "segredo"
    get "/login"
    expect(last_response.body).to include('data-wallpaper="ember-dunes"', "ember-dunes/desktop.webp")
  ensure
    app.set :password, nil
  end

  it "põe versão em CSS e JS e guarda por muito tempo só o que tem versão" do
    html = page
    %w[style.css app.js player.js].each { |file| expect(html).to match(/#{Regexp.escape(file)}\?v=\h+/) }
    get "/wallpapers/ember-dunes/desktop.webp?v=1"
    expect(last_response.headers["cache-control"]).to include("max-age=31536000", "immutable")
    get "/wallpapers/ember-dunes/desktop.webp"
    expect(last_response.headers["cache-control"].to_s).not_to include("immutable")
  end

  it "desliga o vidro também sem suporte ou com menos transparência" do
    css = File.read("#{ROOT}/public/style.css", encoding: "UTF-8")
    expect(css).to include('[data-glass="off"]', "prefers-reduced-transparency", "@supports not")
  end

  # Pior caso possível: branco puro atrás do vidro escuro e preto puro atrás do claro.
  describe "contraste sobre paisagem, com os padrões" do
    let(:css) { File.read("#{ROOT}/public/style.css", encoding: "UTF-8") }

    def tokens(selector)
      css[/^#{Regexp.escape(selector)} \{(.*?)\}/m, 1].to_s.scan(/--([\w-]+):\s*(#\h{6});/).to_h
    end

    def rgb(hex) = hex.delete("#").scan(/../).map { |pair| pair.to_i(16) }

    def luminance(color)
      r, g, b = color.map do |channel|
        value = channel / 255.0
        value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055)**2.4
      end
      (0.2126 * r) + (0.7152 * g) + (0.0722 * b)
    end

    def ratio(a, b)
      low, high = [luminance(a), luminance(b)].sort
      (high + 0.05) / (low + 0.05)
    end

    def over(top, alpha, bottom) = top.zip(bottom).map { |t, b| (t * alpha) + (b * (1 - alpha)) }

    {
      "escuro" => [[":root", "body[data-photo]"], [255, 255, 255]],
      "claro" => [[':root[data-theme="light"]', ':root[data-theme="light"] body[data-photo]'], [0, 0, 0]]
    }.each do |theme, (selectors, worst)|
      it "atende AA no tema #{theme}" do
        t = selectors.map { |selector| tokens(selector) }.reduce(:merge)
        surface = over(rgb(t.fetch("glass")), 0.7, over([0, 0, 0], 0.25, worst))
        %w[text muted accent green danger].each do |name|
          expect(ratio(rgb(t.fetch(name)), surface)).to be >= 4.5, name
        end
      end
    end

    it "protege o texto solto sobre a imagem" do
      plate = css[/--plate: rgba\(16, 18, 30, ([\d.]+)\);/, 1].to_f
      surface = over([16, 18, 30], plate, over([0, 0, 0], 0.25, [255, 255, 255]))
      expect(ratio([245, 243, 255], surface)).to be >= 4.5
    end
  end
end
