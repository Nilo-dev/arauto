# Critérios de docs/specs/023-fundo-estavel.md
RSpec.describe "Fundo estável" do
  rule = File.read(File.expand_path("../public/style.css", __dir__))[/^\.wallpaper \{[^}]*\}/]

  it "usa a maior altura da tela, com alternativa, sem prender na borda de baixo" do
    expect(rule).to include("position: fixed", "height: 100vh; height: 100lvh;")
    expect(rule).not_to match(/inset|bottom/)
  end
end
