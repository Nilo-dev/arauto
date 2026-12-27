# Critérios de docs/specs/008-busca.md
require "cgi"
require "rack/test"
require_relative "../app"

RSpec.describe "Campo de busca e endereço" do
  include Rack::Test::Methods

  def app = Arauto::App

  before do
    app.set :store, Arauto::Store.new(":memory:")
    app.set :password, nil
  end

  def page
    get "/"
    CGI.unescapeHTML(last_response.body.dup.force_encoding("UTF-8"))
  end

  def csrf = page[/name="csrf" value="([^"]+)"/, 1]

  def go(text)
    post "/go", q: text, csrf: csrf
    last_response.headers["location"]
  end

  def choose(engine, url = "")
    post "/search-engine", engine: engine, url: url, csrf: csrf
  end

  it "tem o campo com foco automático" do
    expect(page).to match(/<input[^>]*name="q"[^>]*autofocus/)
  end

  {
    "github.com" => "https://github.com",
    "github.com/Nilo-dev/arauto?tab=readme" => "https://github.com/Nilo-dev/arauto?tab=readme",
    " http://exemplo.com " => "http://exemplo.com",
    "localhost:3000/admin" => "http://localhost:3000/admin",
    "192.168.0.10:8096" => "http://192.168.0.10:8096",
    "server:8096" => "http://server:8096"
  }.each do |text, address|
    it "abre #{text.strip}" do
      expect(go(text)).to eq(address)
      expect(last_response.status).to eq(303)
    end
  end

  ["receita de pão", "ruby 3.4", "javascript:alert(1)", "alguem@exemplo.com", "? node.js", "o que é.isso"].each do |text|
    it "pesquisa #{text}" do
      expect(go(text)).to start_with("https://www.google.com/search?q=")
    end
  end

  it "codifica o termo" do
    expect(go("a & b")).to eq("https://www.google.com/search?q=a+%26+b")
  end

  it "volta para a página quando o campo está vazio" do
    expect(go("   ")).to end_with("/")
  end

  it "troca e guarda o buscador" do
    choose("duckduckgo")
    expect(go("gato")).to eq("https://duckduckgo.com/?q=gato")
    choose("brave")
    expect(go("gato")).to eq("https://search.brave.com/search?q=gato")
  end

  it "aceita outro buscador com %s" do
    choose("custom", "https://busca.exemplo.com/?termo=%s&l=pt")
    expect(go("gato preto")).to eq("https://busca.exemplo.com/?termo=gato+preto&l=pt")
    expect(page).to include("https://busca.exemplo.com/?termo=%s&l=pt")
  end

  ["https://busca.exemplo.com/", "javascript:alert('%s')", ""].each do |url|
    it "recusa o buscador '#{url}'" do
      choose("custom", url)
      expect(page).to include("com %s")
      expect(go("gato")).to start_with("https://www.google.com/")
    end
  end

  it "não pesquisa sem CSRF" do
    post "/go", q: "gato"
    expect(last_response.status).to eq(403)
  end

  it "explica na documentação como definir a página inicial" do
    page = File.read(File.expand_path("../docs/guides/browser-homepage.md", __dir__), encoding: "UTF-8")
    expect(page).to include("# Usar como página inicial")
  end
end
