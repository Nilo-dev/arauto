# Critérios de docs/specs/025-revisao.md
RSpec.describe "Revisão" do
  root = File.expand_path("..", __dir__)
  read = ->(path) { File.read(File.join(root, path), encoding: "UTF-8") }

  it "não cita nomes de tela antigos" do
    Dir.glob("#{root}/docs/{guides,getting-started,integrations,troubleshooting}/**/*.md").each do |file|
      expect(File.read(file, encoding: "UTF-8")).not_to include("Aparência e saudação"), file
    end
  end

  it "documenta a acessibilidade e a versão" do
    expect(read.("docs/guides/accessibility.md")).to include("Reduzir movimento", "Aumentar contraste")
    expect(read.("docs/README.md")).to include("guides/accessibility.md")
    expect(read.("docs/administration/updates.md")).to include("Ajustes → Sobre")
  end

  it "põe os controles antes das limitações" do
    voices = read.("docs/guides/voices.md")
    expect(voices.index("## Controles")).to be < voices.index("## Limitações")
  end

  it "leva da página inicial do site a todas as seções" do
    %w[installation browser-homepage connector remote-access environment troubleshooting setup].each do |page|
      expect(read.("site/landing.mdx")).to include(page), page
    end
  end

  it "usa a duração do fundo definida no CSS" do
    expect(read.("public/app.js")).to include("--motion-wallpaper")
    expect(read.("public/style.css").scan(/^\.narrate \{ background/).size).to eq(1)
  end
end
