# Critérios de docs/specs/005-conector-claude.md
require "digest"
require "json"
require "rack/test"
require "securerandom"
require_relative "../app"

RSpec.describe "Conector do Claude" do
  include Rack::Test::Methods

  def app = Arauto::App

  CALLBACK = "https://claude.ai/api/mcp/auth_callback"

  let(:store) { Arauto::Store.new(":memory:") }
  let(:verifier) { SecureRandom.urlsafe_base64(48) }
  let(:challenge) { [Digest::SHA256.digest(verifier)].pack("m0").tr("+/", "-_").delete("=") }
  let(:query) do
    { response_type: "code", client_id: "claude", redirect_uri: CALLBACK, state: "xyz",
      code_challenge: challenge, code_challenge_method: "S256" }
  end

  before do
    app.set :store, store
    app.set :password, "segredo"
    app.set :attempts, Arauto::Attempts.new
  end

  def json = JSON.parse(last_response.body)

  def token_in_page = last_response.body[/name="csrf" value="([^"]+)"/, 1]

  def login
    get "/login"
    post "/login", password: "segredo", csrf: token_in_page
  end

  def authorize
    login
    get "/oauth/authorize", query
    post "/oauth/authorize", query.merge(csrf: token_in_page, decision: "allow")
    Rack::Utils.parse_query(URI.parse(last_response.location).query)
  end

  def exchange(code, extra = {})
    clear_cookies
    post "/oauth/token", { grant_type: "authorization_code", code: code, client_id: "claude",
                           redirect_uri: CALLBACK, code_verifier: verifier }.merge(extra)
  end

  def refresh(token)
    post "/oauth/token", grant_type: "refresh_token", refresh_token: token, client_id: "claude"
  end

  def tokens
    exchange(authorize["code"])
    json
  end

  def rpc(method, params = {}, token: nil, id: 1)
    env = { "CONTENT_TYPE" => "application/json" }
    env["HTTP_AUTHORIZATION"] = "Bearer #{token}" if token
    post "/mcp", JSON.generate({ jsonrpc: "2.0", id: id, method: method, params: params }.compact), env
  end

  describe "descoberta" do
    it "responde 401 apontando os metadados" do
      rpc "tools/list"
      expect(last_response.status).to eq(401)
      expect(last_response.headers["www-authenticate"])
        .to include('resource_metadata="http://example.org/.well-known/oauth-protected-resource/mcp"')
    end

    it "descreve o recurso e o servidor de autorização" do
      get "/.well-known/oauth-protected-resource/mcp"
      expect(json).to include("resource" => "http://example.org/mcp", "authorization_servers" => ["http://example.org"])
      get "/.well-known/oauth-authorization-server"
      expect(json).to include("code_challenge_methods_supported" => ["S256"],
                              "registration_endpoint" => "http://example.org/oauth/register")
    end

    it "fica desligado sem senha" do
      app.set :password, nil
      rpc "tools/list"
      expect(last_response.status).to eq(404)
      get "/.well-known/oauth-authorization-server"
      expect(last_response.status).to eq(404)
    end
  end

  describe "autorização" do
    def register(uri)
      post "/oauth/register", JSON.generate(redirect_uris: [uri]), "CONTENT_TYPE" => "application/json"
    end

    it "registra o Claude e o Claude Code, e mais ninguém" do
      register(CALLBACK)
      expect(last_response.status).to eq(201)
      expect(json["client_id"]).not_to be_empty
      register("http://localhost:3118/callback")
      expect(last_response.status).to eq(201)
      ["https://mal.example/cb", "http://localhost.mal.example/callback", "#{CALLBACK}/x"].each do |uri|
        register(uri)
        expect(last_response.status).to eq(400), uri
      end
    end

    it "pede a senha e volta para a confirmação" do
      get "/oauth/authorize", query
      expect(last_response.location).to end_with("/login")
      get "/login"
      post "/login", password: "segredo", csrf: token_in_page
      expect(last_response.location).to include("/oauth/authorize?")
      get last_response.location
      expect(last_response.body).to include("claude.ai", "Autorizar")
    end

    it "recusa destino desconhecido e pedido sem PKCE" do
      login
      get "/oauth/authorize", query.merge(redirect_uri: "https://mal.example/cb")
      expect(last_response.status).to eq(400)
      get "/oauth/authorize", query.merge(code_challenge: "")
      expect(last_response.status).to eq(400)
    end

    it "devolve o código e o state, ou a recusa" do
      expect(authorize).to include("state" => "xyz", "code" => a_string_matching(/\S{20}/))
      get "/oauth/authorize", query
      post "/oauth/authorize", query.merge(csrf: token_in_page, decision: "deny")
      expect(last_response.location).to include("error=access_denied")
    end

    it "troca o código uma única vez e só com o verificador certo" do
      code = authorize["code"]
      exchange(code, code_verifier: "errado")
      expect(json["error"]).to eq("invalid_grant")
      code = authorize["code"]
      exchange(code)
      expect(json).to include("token_type" => "Bearer", "expires_in" => 3600)
      exchange(code)
      expect(last_response.status).to eq(400)
    end

    it "renova trocando o token, e o antigo deixa de valer" do
      first = tokens["refresh_token"]
      refresh(first)
      expect(json["refresh_token"]).not_to eq(first)
      refresh(first)
      expect(json["error"]).to eq("invalid_grant")
    end

    it "guarda só o hash" do
      issued = tokens
      expect(store.grants.map { |g| g["digest"] }).not_to include(issued["access_token"], issued["refresh_token"])
    end
  end

  describe "ferramenta" do
    let(:access) { tokens["access_token"] }

    it "inicializa e lista a ferramenta narrar" do
      rpc "initialize", { protocolVersion: "2025-06-18" }, token: access
      expect(json["result"]).to include("protocolVersion" => "2025-06-18", "serverInfo" => include("name" => "arauto"))
      rpc "notifications/initialized", {}, token: access, id: nil
      expect(last_response.status).to eq(202)
      rpc "tools/list", token: access
      expect(json["result"]["tools"].map { |t| t["name"] }).to eq(["narrar"])
    end

    it "salva o texto no histórico" do
      rpc "tools/call", { name: "narrar", arguments: { titulo: "Receita", texto: "Bata os ovos." } }, token: access
      expect(json["result"]["isError"]).to be(false)
      expect(store.narrations.first).to include("title" => "Receita", "text" => "Bata os ovos.")
    end

    it "devolve o erro de texto vazio" do
      rpc "tools/call", { name: "narrar", arguments: { texto: " " } }, token: access
      expect(json["result"]["isError"]).to be(true)
    end

    it "recusa token inventado e de atualização" do
      rpc "tools/list", token: "inventado"
      expect(last_response.status).to eq(401)
      rpc "tools/list", token: tokens["refresh_token"]
      expect(last_response.status).to eq(401)
    end

    it "recusa chamada de outra página" do
      valid = access
      header "Origin", "https://mal.example"
      rpc "tools/list", token: valid
      expect(last_response.status).to eq(403)
    end

    it "perde o acesso quando a senha muda" do
      old = access
      app.set :password, "outra"
      rpc "tools/list", token: old
      expect(last_response.status).to eq(401)
    end

    it "perde o acesso ao desconectar na página" do
      old = access
      login
      get "/"
      post "/oauth/disconnect", csrf: token_in_page
      rpc "tools/list", token: old
      expect(last_response.status).to eq(401)
    end
  end
end
