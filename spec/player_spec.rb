# Critérios de docs/specs/022-miniplayer.md
require_relative "browser_helper"

# Voz simulada: guarda o que foi pedido e só termina quando o teste manda.
FAKE_VOICE = <<~JS
  window.SpeechSynthesisUtterance = function (text) { this.text = text; };
  Object.defineProperty(window, "speechSynthesis", { configurable: true, value: {
    spoken: [], rates: [],
    speak(u) { this.spoken.push(u.text); this.rates.push(u.rate); this.current = u; },
    cancel() {}, pause() {}, resume() {}, getVoices() { return []; }, addEventListener() {},
  } });
JS

RSpec.describe "Miniplayer de narração", type: :feature, driver: :arauto do
  include_context "navegador"

  let(:sentences) { %w[primeiro segundo terceiro].map { |name| "O #{name} trecho #{'continua falando ' * 6}até o fim." } }

  before do
    store.add_narration("Três trechos", sentences.join(" "))
    page.driver.browser.page.command("Page.addScriptToEvaluateOnNewDocument", source: FAKE_VOICE)
  end

  def spoken = js("window.speechSynthesis.spoken")

  def listen
    visit "/#historico"
    find("#history-list button.play").click
    expect(page).to have_css("#player")
  end

  def finish = page.execute_script("window.speechSynthesis.current.onend()")

  it "só aparece durante a leitura e mostra o trecho que está sendo lido" do
    visit "/"
    expect(page).to have_no_css("#player")
    listen
    expect(page).to have_css("#player", text: "Lendo")
    expect(page).to have_css("#position", text: "trecho 1 de 3")
    finish
    expect(page).to have_css("#position", text: "trecho 2 de 3")
    expect(spoken.last).to eq(sentences[1])
    2.times { finish }
    expect(page).to have_no_css("#player")
  end

  it "pausa e retoma o mesmo trecho" do
    listen
    finish
    click_button "Pausar"
    expect(page).to have_css("#player", text: "Pausado")
    click_button "Continuar"
    expect(spoken.last(2)).to eq([sentences[1], sentences[1]])
    expect(page).to have_css("#position", text: "trecho 2 de 3")
  end

  it "volta e avança um trecho, também pausado" do
    listen
    find("#next[aria-label='Próximo trecho']").click
    expect(spoken.last).to eq(sentences[1])
    click_button "Pausar"
    total = spoken.size
    find("#prev[aria-label='Trecho anterior']").click
    expect(page).to have_css("#position", text: "trecho 1 de 3")
    expect(spoken.size).to eq(total)
    click_button "Continuar"
    expect(spoken.last).to eq(sentences[0])
  end

  it "muda a velocidade a partir do próximo trecho e acompanha os Ajustes" do
    listen
    select "1,5×", from: "player-rate"
    expect(spoken.size).to eq(1)
    finish
    expect(js("window.speechSynthesis.rates.at(-1)")).to eq(1.5)
    expect(js("document.querySelector('#rate').value")).to eq("1.5")
  end

  it "abre o texto da narração no histórico" do
    listen
    find("nav a[href='#inicio']").click
    click_button "Ver texto"
    expect(page).to have_css("#historico.current #history-list details[open]")
  end

  it "no celular, uma linha que abre ao tocar, sem cobrir o menu nem o fim da página" do
    page.current_window.resize_to(320, 640)
    listen
    expect(page).to have_no_css("#position")
    find("#expand").click
    expect(page).to have_css("#expand[aria-expanded=true]")
    expect(page).to have_css("#position")
    expect(js("document.documentElement.scrollWidth - document.documentElement.clientWidth")).to eq(0)
    expect(js("document.querySelector('#player').getBoundingClientRect().bottom <= document.querySelector('aside').getBoundingClientRect().top")).to be(true)
    expect(js("[...document.querySelectorAll('#player button, #player select')].every((el) => el.getBoundingClientRect().height >= 44 && el.getBoundingClientRect().width >= 44)")).to be(true)
    page.execute_script("window.scrollTo(0, document.body.scrollHeight)")
    expect(js("document.querySelector('#history-list').getBoundingClientRect().bottom <= document.querySelector('#player').getBoundingClientRect().top")).to be(true)
  ensure
    page.current_window.resize_to(1280, 800)
  end
end
