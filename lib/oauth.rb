require "digest"
require "securerandom"
require "uri"

module Arauto
  # Autorização OAuth 2.1 para um único dono: a senha da página.
  class OAuth
    CLAUDE_CALLBACK = "https://claude.ai/api/mcp/auth_callback"
    CODE_TTL = 300
    ACCESS_TTL = 3600
    REFRESH_TTL = 90 * 24 * 3600

    # Só o Claude e o próprio computador (Claude Code) podem receber um código.
    def self.allowed_redirect?(uri)
      return true if uri == CLAUDE_CALLBACK

      parsed = URI.parse(uri.to_s)
      parsed.scheme == "http" && ["localhost", "127.0.0.1"].include?(parsed.host) &&
        parsed.path == "/callback" && parsed.userinfo.nil? && parsed.query.nil? && parsed.fragment.nil?
    rescue URI::Error
      false
    end

    # owner muda quando a senha muda, o que invalida tudo que foi emitido.
    def initialize(store, owner)
      @store = store
      @owner = owner
    end

    def code(client_id:, redirect_uri:, challenge:)
      issue("code", CODE_TTL, client_id: client_id, redirect_uri: redirect_uri, challenge: challenge)
    end

    def exchange(code:, verifier:, client_id:, redirect_uri:)
      grant = take("code", code)
      return unless grant && grant["client_id"] == client_id && grant["redirect_uri"] == redirect_uri
      return unless grant["challenge"] == pkce(verifier.to_s)

      tokens(client_id)
    end

    def refresh(token:, client_id:)
      grant = take("refresh", token)
      tokens(client_id) if grant && grant["client_id"] == client_id
    end

    def valid_access?(token)
      !@store.grant("access", digest(token), @owner).nil?
    end

    private

    def tokens(client_id)
      { access_token: issue("access", ACCESS_TTL, client_id: client_id),
        token_type: "Bearer",
        expires_in: ACCESS_TTL,
        refresh_token: issue("refresh", REFRESH_TTL, client_id: client_id) }
    end

    def issue(kind, ttl, client_id:, redirect_uri: nil, challenge: nil)
      secret = SecureRandom.urlsafe_base64(32)
      @store.add_grant(kind, digest(secret), @owner, ttl, client_id, redirect_uri, challenge)
      secret
    end

    def take(kind, secret)
      @store.take_grant(kind, digest(secret), @owner)
    end

    def digest(secret)
      Digest::SHA256.hexdigest(secret.to_s)
    end

    def pkce(verifier)
      [Digest::SHA256.digest(verifier)].pack("m0").tr("+/", "-_").delete("=")
    end
  end
end
