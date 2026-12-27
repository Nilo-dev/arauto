# Critérios de docs/specs/014-legibilidade.md
RSpec.describe "Legibilidade sobre o wallpaper" do
  read = ->(path) { File.read(File.expand_path("../#{path}", __dir__), encoding: "UTF-8") }
  let(:css) { read.("public/style.css") }
  let(:home) { read.("views/index.erb")[%r{id="inicio".*?<!-- /inicio -->}m] }

  it "não usa mais fundo individual atrás do texto" do
    expect(css).not_to include("--plate")
  end

  it "tem scrim em CSS por tema, que chega a zero" do
    expect(css).to include("--scrim: rgba(0, 0, 0, .42)", "--scrim: rgba(255, 255, 255, .65)")
    expect(css[/^\.wallpaper::after \{.*$/]).to include("linear-gradient", "var(--scrim)", "transparent", "var(--dim")
  end

  it "põe sombra pequena só no texto solto" do
    expect(css.scan(/text-shadow:/).size).to eq(1)
    expect(css).to include("body[data-photo] :is(.hero, header small, .brand.mobile, .login .brand)",
                           "--halo: 0 1px 2px rgb(0 0 0 / .35), 0 2px 6px rgb(0 0 0 / .15)",
                           "--halo: 0 1px 3px rgb(255 255 255 / .2)")
  end

  it "põe Atalhos e Recentes em painéis de vidro, sem vidro dentro de vidro" do
    expect(home.scan('<div class="block glass">').size).to eq(2)
    expect(home).to include('<div id="recent-list">')
  end

  it "define a cor do placeholder" do
    expect(css).to include("::placeholder { color: var(--muted); opacity: 1; }")
  end
end
