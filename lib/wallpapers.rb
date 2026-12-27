require "digest"
require "json"

module Arauto
  # Fundos nativos, lidos de public/wallpapers/manifest.json.
  class Wallpapers
    Photo = Struct.new(:id, :name, :position, :files)
    PLAIN = { "resonance" => "Resonance", "solid" => "Sólido" }.freeze
    SAFE_PATH = %r{\A[\w-]+/[\w-]+\.webp\z}
    SAFE_POSITION = /\A(\d{1,3}% )?center\z/

    attr_reader :photos, :default

    def initialize(dir)
      manifest = JSON.parse(File.read(File.join(dir, "manifest.json"), encoding: "UTF-8"))
      @photos = manifest.fetch("wallpapers").filter_map { |item| photo(dir, item) }
      @default = find(manifest["default"])&.id || "resonance"
    rescue SystemCallError, JSON::ParserError, KeyError, TypeError, NoMethodError
      # Sem manifesto, ficam só os fundos sem imagem.
      @photos = []
      @default = "resonance"
    end

    def find(id)
      photos.find { |photo| photo.id == id }
    end

    def known?(id)
      PLAIN.key?(id) || !find(id).nil?
    end

    private

    # O que vai para o CSS é conferido: nada do manifesto entra sem formato conhecido.
    def photo(dir, item)
      files = %w[desktop mobile thumbnail].to_h do |variant|
        path = item.dig("variants", variant, "path").to_s
        return unless path.match?(SAFE_PATH) && File.file?(File.join(dir, path))

        [variant.to_sym, "wallpapers/#{path}?v=#{Digest::SHA256.file(File.join(dir, path)).hexdigest[0, 10]}"]
      end
      position = %w[desktop mobile].to_h do |variant|
        value = item.dig("position", variant).to_s
        [variant.to_sym, value.match?(SAFE_POSITION) ? value : "center"]
      end
      Photo.new(item.fetch("id"), item.fetch("name"), position, files)
    end
  end
end
