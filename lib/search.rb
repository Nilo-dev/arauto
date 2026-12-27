require "uri"

module Arauto
  # Decide se o que foi digitado é um endereço ou uma busca.
  module Search
    ENGINES = {
      "google" => ["Google", "https://www.google.com/search?q=%s"],
      "duckduckgo" => ["DuckDuckGo", "https://duckduckgo.com/?q=%s"],
      "brave" => ["Brave Search", "https://search.brave.com/search?q=%s"]
    }.freeze
    DEFAULT = "google"

    PATH = %r{(?:[/?#]\S*)?}
    # localhost, IP ou nome:porta, que costumam ser serviços da rede local sem HTTPS.
    LOCAL = /\A(?:localhost(?::\d+)?|\d{1,3}(?:\.\d{1,3}){3}(?::\d+)?|[a-z0-9-]+:\d+)#{PATH}\z/i
    DOMAIN = /\A(?:[\p{L}\p{N}-]+\.)+\p{L}{2,}(?::\d+)?#{PATH}\z/

    def self.destination(text, template)
      text = text.strip
      return search(text.delete_prefix("?").strip, template) if text.start_with?("?")
      return address(text) || search(text, template)
    end

    def self.address(text)
      candidate =
        if text.match?(%r{\Ahttps?://\S+\z}i) then text
        elsif text.match?(LOCAL) then "http://#{text}"
        elsif text.match?(DOMAIN) then "https://#{text}"
        end
      return unless candidate

      # Acentos viram %XX para o cabeçalho de redirecionamento.
      candidate = URI::DEFAULT_PARSER.escape(candidate) unless candidate.ascii_only?
      candidate if URI.parse(candidate).host
    rescue URI::Error
      nil
    end

    def self.search(term, template)
      template.gsub("%s") { URI.encode_www_form_component(term) }
    end

    def self.valid_template?(url)
      url.include?("%s") && url.length <= 2_000 && url.match?(%r{\Ahttps?://[^\s/]+\S*\z}i)
    end
  end
end
