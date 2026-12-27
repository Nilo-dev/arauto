# Critérios de docs/specs/006-guia-conector.md
require "cgi"
require "rack/test"
require_relative "../app"

RSpec.describe "Guia do conector" do
  include Rack::Test::Methods

  def app = Arauto::App

  let(:store) { Arauto::Store.new(":memory:") }
  let(:https) { { "HTTP_X_FORWARDED_PROTO" => "https", "HTTP_HOST" => "arauto.exemplo.com" } }

  before do
    app.set :store, store
    app.set :password, "segredo"
    app.set :attempts, Arauto::Attempts.new
  end

  def home(env = https)
    get "/login", {}, env
    token = last_response.body[/name="csrf" value="([^"]+)"/, 1]
    post "/login", { password: "segredo", csrf: token }, env
    get "/", {}, env
    CGI.unescapeHTML(last_response.body.dup.force_encoding("UTF-8"))
  end

  it "mostra o endereço do conector e os passos" do
    page = home
    expect(page).to include("https://arauto.exemplo.com/mcp", "Registro automático (DCR)")
    expect(page).not_to include("só conecta por HTTPS")
  end

  it "avisa quando a página não está em HTTPS" do
    expect(home({})).to include("só conecta por HTTPS")
  end

  it "some depois de conectado" do
    home
    owner = OpenSSL::HMAC.hexdigest("SHA256", app.session_secret, "segredo")
    store.add_grant("refresh", "x", owner, 60, "claude", nil, nil)
    get "/", {}, https
    expect(CGI.unescapeHTML(last_response.body)).not_to include("arauto.exemplo.com/mcp")
  end

  it "não aparece sem senha" do
    app.set :password, nil
    get "/", {}, https
    expect(CGI.unescapeHTML(last_response.body)).not_to include("arauto.exemplo.com/mcp")
  end

  it "tem na documentação o passo a passo e os problemas conhecidos" do
    docs = lambda do |path|
      File.read(File.expand_path("../docs/#{path}.md", __dir__), encoding: "UTF-8")
    end
    expect(docs.("integrations/claude/connector")).to include("Registro automático (DCR)")
    expect(docs.("integrations/claude/claude-code")).to include("claude mcp add --transport http")
    expect(docs.("administration/remote-access")).to include("X-Forwarded-Proto", "Bad Gateway")
    expect(docs.("troubleshooting/claude")).to include("160.79.104.0/21", "Bot Fight Mode", "403", "/mcp/")
    expect(docs.("troubleshooting/connection")).to include("Bad Gateway")
  end
end
