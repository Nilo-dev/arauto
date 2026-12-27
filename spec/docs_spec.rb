# Critérios de docs/specs/012-documentacao.md
RSpec.describe "Documentação" do
  root = File.expand_path("..", __dir__)

  pages = %w[
    README.md CONTRIBUTING.md docs/README.md
    docs/getting-started/installation.md docs/getting-started/first-steps.md
    docs/guides/accessibility.md docs/guides/appearance.md docs/guides/browser-homepage.md docs/guides/voices.md
    docs/integrations/claude/connector.md docs/integrations/claude/claude-code.md
    docs/integrations/claude/usage-limits.md
    docs/administration/remote-access.md docs/administration/updates.md
    docs/troubleshooting/README.md docs/troubleshooting/connection.md
    docs/troubleshooting/authentication.md docs/troubleshooting/claude.md
    docs/troubleshooting/narration.md
    docs/reference/environment.md docs/reference/privacy.md docs/development/setup.md
  ]

  read = ->(path) { File.read(File.join(root, path), encoding: "UTF-8") }
  prose = ->(text) { text.gsub(/^ *```.*?^ *```/m, "") }
  anchors = lambda do |text|
    prose.(text).scan(/^#+ +(.+)$/).flatten.map { |title| title.strip.downcase.gsub(/[^\p{L}\p{N}\- _]/, "").tr(" ", "-") }
  end

  it "tem todas as páginas" do
    expect(pages.reject { |page| File.file?(File.join(root, page)) }).to eq([])
  end

  it "não tem link relativo, âncora ou imagem quebrados" do
    broken = pages.flat_map do |page|
      prose.(read.(page)).scan(/\]\(([^)\s]+)\)|<img[^>]*src="([^"]+)"/).map(&:compact).map(&:first).filter_map do |link|
        next if link.match?(%r{\A(https?://|mailto:)})

        path, anchor = link.split("#", 2)
        target = path.empty? ? File.join(root, page) : File.expand_path(path, File.dirname(File.join(root, page)))
        ok = File.exist?(target) && (!anchor || anchors.(File.read(target, encoding: "UTF-8")).include?(anchor))
        "#{page} -> #{link}" unless ok
      end
    end
    expect(broken).to eq([])
  end

  it "descreve todas as imagens" do
    pages.each do |page|
      text = read.(page)
      expect(text).not_to match(/!\[\]\(/), page
      text.scan(/<img[^>]*>/).each { |tag| expect(tag).to match(/alt="[^"]+"/), page }
    end
  end

  it "mantém o README curto, com logo e captura" do
    readme = read.("README.md")
    expect(readme.lines.size).to be <= 80
    expect(readme).to include("public/logo.svg", "docs/assets/", "AGPL-3.0")
  end

  it "aponta os links de ajuda da aplicação para páginas e âncoras que existem" do
    links = read.("views/index.erb").scan(%r{https://github\.com/Nilo-dev/arauto(/blob/main/[^"]*)}).flatten
    expect(links.size).to eq(8)
    links.each do |link|
      path, anchor = link[%r{\A/blob/main/(.+)}, 1].to_s.split("#", 2)
      expect(File.file?(File.join(root, path.to_s))).to be(true), link
      expect(anchors.(read.(path))).to include(anchor) if anchor
    end
  end

  it "documenta as variáveis de ambiente" do
    reference = read.("docs/reference/environment.md")
    names = [".env.example", "compose.yaml", "app.rb"].flat_map { |file| read.(file).scan(/ARAUTO_\w+/) }.uniq
    expect(names.reject { |name| reference.include?("`#{name}`") }).to eq([])
  end

  it "libera no firewall as duas faixas, só nos caminhos de máquina" do
    page = read.("docs/troubleshooting/claude.md")
    expect(page).to include("160.79.104.0/21", "153.61.208.0/20", '"/mcp"', '"/oauth/token"', '"/oauth/register"',
                            '"/.well-known/oauth-"')
  end
end
