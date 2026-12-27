require "cgi"
require "net/http"
require "openssl"
require "uri"

module Arauto
  # Procura o ícone de um site, sem passar por serviço de terceiros.
  class Favicon
    MAX_PAGE = 200_000
    MAX_ICON = 500_000
    TIMEOUT = 3
    REDIRECTS = 3

    def initialize(get: nil)
      @get = get || method(:download)
    end

    # Devolve [tipo, bytes] ou nil.
    def find(url)
      page_uri = URI.parse(url)
      final, page = @get.call(page_uri)
      candidates(final || page_uri, page).first(4).each do |uri|
        _, data = @get.call(uri)
        type = data && data.bytesize <= MAX_ICON && image_type(data)
        return [type, data] if type
      end
      nil
    rescue URI::Error
      nil
    end

    private

    def candidates(base, page)
      declared = page.to_s.dup.force_encoding("UTF-8").scrub.scan(/<link\b[^>]*>/i).filter_map do |tag|
        rel = attribute(tag, "rel").to_s.downcase.split
        href = attribute(tag, "href")
        join(base, CGI.unescapeHTML(href)) if href && rel.include?("icon")
      end
      (declared + [join(base, "/favicon.ico")]).compact.uniq
    end

    def attribute(tag, name)
      match = tag.match(/\s#{name}\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))/i)
      match && match.captures.compact.first
    end

    def join(base, href)
      uri = URI.join(base, href.strip)
      uri if uri.is_a?(URI::HTTP)
    rescue URI::Error
      nil
    end

    # Confere o conteúdo: o tipo informado pelo site não é confiável.
    def image_type(data)
      head = data.byteslice(0, 1000).b
      return "image/png" if head.start_with?("\x89PNG".b)
      return "image/x-icon" if head.start_with?("\x00\x00\x01\x00".b)
      return "image/gif" if head.start_with?("GIF8")
      return "image/jpeg" if head.start_with?("\xFF\xD8\xFF".b)
      return "image/webp" if head.start_with?("RIFF") && head.byteslice(8, 4) == "WEBP"

      "image/svg+xml" if head.lstrip.match?(/\A(<\?xml[^>]*>\s*)?(<!--.*?-->\s*)*<svg[\s>\/]/m)
    end

    # Devolve [endereço final, corpo] ou nil. Lê no máximo um pouco além do limite.
    def download(uri, redirects = REDIRECTS)
      options = { use_ssl: uri.scheme == "https", open_timeout: TIMEOUT, read_timeout: TIMEOUT }
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + TIMEOUT * 2
      location = body = nil

      Net::HTTP.start(uri.hostname, uri.port, **options) do |http|
        http.request_get(uri.request_uri, "User-Agent" => "Arauto") do |response|
          case response
          when Net::HTTPRedirection then location = response["location"]
          when Net::HTTPSuccess
            body = "".b
            response.read_body do |chunk|
              body << chunk
              break if body.bytesize > MAX_ICON || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
            end
          end
          break
        end
      end

      if location && redirects.positive? && (target = join(uri, location))
        return download(target, redirects - 1)
      end

      body && [uri, body]
    rescue StandardError
      # Site fora do ar, lento ou com certificado inválido: fica sem ícone.
      nil
    end
  end
end
