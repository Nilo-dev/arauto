# Critérios de docs/specs/026-acabamento.md
require_relative "browser_helper"

RSpec.describe "Acabamento", type: :feature, driver: :arauto do
  include_context "navegador"

  before { store.add_narration("Como funciona um túnel reverso", "Um trecho qualquer.") }

  def alpha(selector) = js("getComputedStyle(document.querySelector('#{selector}')).backgroundColor")[/rgba\(.*,\s*([\d.]+)\)/, 1]&.to_f || 1.0

  def phone
    page.current_window.resize_to(390, 844)
    page.driver.browser.page.command("Page.addScriptToEvaluateOnNewDocument", source: <<~JS)
      window.SpeechSynthesisUtterance = function (text) { this.text = text; };
      Object.defineProperty(window, "speechSynthesis", { configurable: true, value: {
        speak() {}, cancel() {}, getVoices() { return []; }, addEventListener() {} } });
    JS
    yield
  ensure
    page.current_window.resize_to(1280, 800)
  end

  it "mantém menu e player quase opacos no celular e deixa o título em duas linhas" do
    store.save_setting("opacity", "40")
    phone do
      visit "/#historico"
      find("#history-list button.play").click
      expect(page).to have_css("#player")
      expect(alpha("aside")).to be >= 0.94
      expect(alpha("#player")).to be >= 0.94
      expect(js("(() => { const t = document.querySelector('#playing'); return t.scrollWidth <= t.clientWidth && t.scrollHeight <= t.clientHeight })()")).to be(true)
    end
  end

  it "põe os ícones dos atalhos sobre fundo claro" do
    visit "/"
    color = js("(() => { const img = new Image(); document.querySelector('.tile').append(img); return getComputedStyle(img).backgroundColor })()")
    expect(color).to start_with("rgba(255, 255, 255, 0.9")
  end

  it "não repete Claude no card da cota" do
    allow_any_instance_of(Arauto::Usage).to receive(:enabled?).and_return(true)
    visit "/"
    expect(page).to have_css("#quota h2", exact_text: "Cota do Claude")
    expect(page).to have_no_css("#quota h3")
  end

  it "mostra computador e celular no README" do
    readme = File.read(File.expand_path("../README.md", __dir__), encoding: "UTF-8")
    expect(readme).to include("docs/assets/inicio.jpg", "docs/assets/celular.jpg")
  end
end
