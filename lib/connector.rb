require "json"
require "securerandom"
require "sinatra/base"
require_relative "mcp"
require_relative "oauth"

module Arauto
  # Rotas do conector do Claude: descoberta, OAuth e MCP.
  module Connector
    # Chamadas de máquina: não usam o cookie, então não passam por login nem CSRF.
    MACHINE = %r{\A/(mcp\z|oauth/(token|register)\z|\.well-known/oauth-)}
    MAX_BODY = 1_000_000

    module Helpers
      def oauth
        OAuth.new(store, password_mark)
      end

      def send_json(code, body)
        status code
        content_type :json
        headers "cache-control" => "no-store"
        body(JSON.generate(body))
      end

      def read_json
        raw = request.body.read(MAX_BODY + 1).to_s
        halt 413 if raw.bytesize > MAX_BODY

        JSON.parse(raw.force_encoding("UTF-8"))
      rescue JSON::ParserError
        halt send_json(400, { jsonrpc: "2.0", id: nil, error: { code: -32700, message: "JSON inválido" } })
      end

      def check_authorization_request
        valid = OAuth.allowed_redirect?(params[:redirect_uri]) && params[:response_type] == "code" &&
                params[:code_challenge_method] == "S256" && !params[:code_challenge].to_s.empty? &&
                !params[:client_id].to_s.empty?
        halt 400, "Pedido de autorização inválido." unless valid
      end

      def redirect_to_client(values)
        uri = URI.parse(params[:redirect_uri])
        values[:state] = params[:state] if params[:state]
        values[:iss] = request.base_url
        uri.query = URI.encode_www_form(values)
        redirect uri.to_s, 303
      end
    end

    def self.registered(app)
      app.helpers Helpers

      app.before %r{/(mcp|oauth/.*|\.well-known/oauth-.*)} do
        halt 404 unless password?
      end

      app.get %r{/\.well-known/oauth-protected-resource(/mcp)?} do
        send_json 200, { resource: "#{request.base_url}/mcp", authorization_servers: [request.base_url] }
      end

      app.get "/.well-known/oauth-authorization-server" do
        base = request.base_url
        send_json 200, {
          issuer: base,
          authorization_endpoint: "#{base}/oauth/authorize",
          token_endpoint: "#{base}/oauth/token",
          registration_endpoint: "#{base}/oauth/register",
          response_types_supported: ["code"],
          grant_types_supported: ["authorization_code", "refresh_token"],
          code_challenge_methods_supported: ["S256"],
          token_endpoint_auth_methods_supported: ["none"],
          authorization_response_iss_parameter_supported: true
        }
      end

      # Nada é guardado: o que protege é a lista fixa de destinos.
      app.post "/oauth/register" do
        data = read_json
        uris = data.is_a?(Hash) && data["redirect_uris"]
        unless uris.is_a?(Array) && !uris.empty? && uris.all? { |uri| OAuth.allowed_redirect?(uri) }
          halt send_json(400, { error: "invalid_redirect_uri" })
        end

        send_json 201, { client_id: SecureRandom.uuid, redirect_uris: uris, token_endpoint_auth_method: "none",
                         grant_types: ["authorization_code", "refresh_token"], response_types: ["code"] }
      end

      app.get "/oauth/authorize" do
        check_authorization_request
        @destination = URI.parse(params[:redirect_uri]).host
        erb :authorize
      end

      app.post "/oauth/authorize" do
        check_authorization_request
        redirect_to_client(error: "access_denied") unless params[:decision] == "allow"

        redirect_to_client(code: oauth.code(client_id: params[:client_id], redirect_uri: params[:redirect_uri],
                                            challenge: params[:code_challenge]))
      end

      app.post "/oauth/token" do
        issued =
          case params[:grant_type]
          when "authorization_code"
            oauth.exchange(code: params[:code], verifier: params[:code_verifier],
                           client_id: params[:client_id], redirect_uri: params[:redirect_uri])
          when "refresh_token"
            oauth.refresh(token: params[:refresh_token], client_id: params[:client_id])
          else
            halt send_json(400, { error: "unsupported_grant_type" })
          end
        issued ? send_json(200, issued) : send_json(400, { error: "invalid_grant" })
      end

      app.post "/oauth/disconnect" do
        store.delete_grants
        redirect to("/#ajustes")
      end

      app.post "/mcp" do
        origin = request.env["HTTP_ORIGIN"]
        halt 403 if origin && ![request.base_url, "https://claude.ai"].include?(origin)

        token = request.env["HTTP_AUTHORIZATION"].to_s[/\ABearer (.+)\z/i, 1]
        unless token && oauth.valid_access?(token)
          metadata = "#{request.base_url}/.well-known/oauth-protected-resource/mcp"
          headers "www-authenticate" => %(Bearer resource_metadata="#{metadata}")
          halt 401
        end

        reply = Mcp.new(store).handle(read_json)
        reply ? send_json(200, reply) : halt(202)
      end

      app.get("/mcp") { halt 405 }
    end
  end
end
