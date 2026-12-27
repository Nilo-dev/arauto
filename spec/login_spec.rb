ENV["RACK_ENV"] = "test"

require "rack/test"
require "tmpdir"
require_relative "../app"

# Critérios de docs/specs/001-login.md
RSpec.describe "Login" do
  include Rack::Test::Methods

  def app
    Arauto::App
  end

  let(:store) { Arauto::Store.new(":memory:") }

  before do
    app.set :store, store
    app.set :password, "segredo"
    app.set :attempts, Arauto::Attempts.new
  end

  after { app.set :password, nil }

  def csrf
    get "/login"
    last_response.body[/name="csrf" value="([^"]+)"/, 1]
  end

  def login(password)
    post "/login", password: password, csrf: csrf
  end

  it "leva quem não entrou para a tela com um único campo de senha" do
    get "/"
    expect(last_response.location).to end_with("/login")
    follow_redirect!
    expect(last_response.body.scan(/<input(?![^>]*type="hidden")/).size).to eq(1)
    expect(last_response.body).to include('type="password"')
  end

  it "abre a página com a senha certa" do
    login "segredo"
    follow_redirect!
    expect(last_response.body).to include("Narrar um texto", "Sair")
  end

  it "avisa quando a senha está errada" do
    login "errada"
    expect(last_response.status).to eq(401)
    expect(last_response.body).to include("Senha incorreta.")
    get "/"
    expect(last_response).to be_redirect
  end

  it "bloqueia alterações sem sessão" do
    token = csrf
    id = store.add_narration("a", "b")
    post "/narrations", text: "oi", csrf: token
    post "/links", url: "a.com", csrf: token
    post "/narrations/#{id}/delete", csrf: token
    expect(store.narrations.size).to eq(1)
    expect(store.links).to be_empty
  end

  it "guarda a sessão por 30 dias" do
    login "segredo"
    cookie = Array(last_response.headers["set-cookie"]).join("\n")
    expires = Time.parse(cookie[/expires=([^;\n]+)/i, 1])
    expect(expires - Time.now).to be_within(120).of(30 * 24 * 3600)
  end

  it "mantém a chave de sessão entre reinícios" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, "secret")
      first = Arauto::SessionSecret.load(path, nil)
      expect(first.length).to be >= 64
      expect(Arauto::SessionSecret.load(path, "")).to eq(first)
      expect(File.stat(path).mode & 0o777).to eq(0o600)
      expect(Arauto::SessionSecret.load(path, "x" * 64)).to eq("x" * 64)
    end
  end

  it "encerra a sessão quando a senha muda" do
    login "segredo"
    app.set :password, "outra"
    get "/"
    expect(last_response).to be_redirect
  end

  it "permite sair" do
    login "segredo"
    follow_redirect!
    token = last_response.body[/name="csrf" value="([^"]+)"/, 1]
    post "/logout", csrf: token
    get "/"
    expect(last_response).to be_redirect
  end

  it "recusa tentativas depois de 10 erros em um minuto" do
    10.times { login "errada" }
    login "segredo"
    expect(last_response.status).to eq(429)

    allow(Process).to receive(:clock_gettime).and_return(Process.clock_gettime(Process::CLOCK_MONOTONIC) + 61)
    login "segredo"
    expect(last_response).to be_redirect
  end

  it "exige o token no login" do
    post "/login", password: "segredo"
    expect(last_response.status).to eq(403)
  end

  it "fica aberta e sem botão de sair quando não há senha" do
    app.set :password, nil
    get "/"
    expect(last_response).to be_ok
    expect(last_response.body).not_to include("Sair")
  end

  it "aceita o login atrás de um proxy HTTPS" do
    proxy = { "HTTP_HOST" => "arauto.exemplo.com", "HTTP_X_FORWARDED_PROTO" => "https" }
    get "/login", {}, proxy
    token = last_response.body[/name="csrf" value="([^"]+)"/, 1]
    post "/login", { password: "segredo", csrf: token }, proxy.merge("HTTP_ORIGIN" => "https://arauto.exemplo.com")
    expect(last_response.location).to eq("https://arauto.exemplo.com/")
  end
end
