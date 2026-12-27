# Critérios de docs/specs/019-componentes.md
require_relative "browser_helper"

RSpec.describe "Componentes", type: :feature, driver: :arauto do
  include_context "navegador"

  def key(*keys) = page.driver.browser.page.keyboard.type(*keys)

  def settings(category = "aparencia")
    visit "/#ajustes/#{category}"
    expect(page).to have_css("#ajustes.current")
  end

  it "oferece o tema como opções segmentadas, operáveis por teclado, e salva o mesmo campo" do
    settings
    expect(page).to have_css(".segmented input[type=radio][name=theme]", count: 3, visible: :all)
    page.execute_script("document.querySelector('[name=theme]:checked').focus()")
    key(:right)
    expect(js("document.querySelector('[name=theme]:checked').value")).to eq("light")
    find("button", text: "Salvar", match: :first).click
    wait_until { store.setting("theme") == "light" }
  end

  it "apresenta o vidro como interruptor" do
    settings
    expect(page).to have_css("input[type=checkbox][role=switch][name=glass]", visible: :all)
    find("label.check").click
    wait_until { store.setting("glass") == "0" }
  end

  it "mantém os selects nativos e abre a lista dentro da tela em 320px" do
    page.current_window.resize_to(320, 640)
    settings("atalhos")
    expect(js("[...document.querySelectorAll('select')].map((s) => s.id || s.name)")).to eq(%w[engine voice rate player-rate])
    expect(js("getComputedStyle(document.querySelector('select[name=engine]')).appearance")).to eq("base-select")
    find("select[name=engine]").click
    right = js("Math.max(...[...document.querySelectorAll('select[name=engine] option')].map((o) => o.getBoundingClientRect().right))")
    expect(right).to be <= 320
    expect(js("document.documentElement.scrollWidth - document.documentElement.clientWidth")).to eq(0)
  ensure
    page.current_window.resize_to(1280, 800)
  end

  it "confirma a remoção em um diálogo: Esc cancela e devolve o foco" do
    link = store.add_link("Exemplo", "exemplo.com")
    settings("atalhos")
    find("summary", text: "Exemplo").click
    click_button "Remover Exemplo"
    expect(page).to have_css("dialog[open]", text: "Remover este atalho?")
    key(:escape)
    expect(page).to have_no_css("dialog[open]")
    expect(js("document.activeElement.textContent.trim()")).to eq("Remover Exemplo")
    expect(store.links.size).to be >= 1

    click_button "Remover Exemplo"
    find("#confirm-ok").click
    wait_until { store.links.none? { |item| item["title"] == "Exemplo" } }
    expect(link).not_to be_nil
  end

  it "mostra a dica no botão de ícone também por foco" do
    visit "/"
    page.execute_script("document.querySelector('.search .go').focus({ focusVisible: true })")
    expect(js("getComputedStyle(document.querySelector('.search .go'), '::after').content")).to eq('"Pesquisar"')
  end

  it "explica o vazio dos atalhos" do
    store.links.each { |link| store.delete_link(link["id"]) }
    visit "/"
    expect(page).to have_css("#inicio .empty", text: "Nenhum atalho ainda.")
  end
end
