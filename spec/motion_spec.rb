# Critérios de docs/specs/018-movimento.md
require_relative "browser_helper"

RSpec.describe "Movimento", type: :feature, driver: :arauto do
  include_context "navegador"

  def computed(selector, property) = js("getComputedStyle(document.querySelector(#{selector.to_json})).#{property}")

  def press(selector)
    box = js("(() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; })()")
    mouse = page.driver.browser.page.mouse
    mouse.move(x: box[0], y: box[1]).down
    sleep 0.3
    yield
  ensure
    mouse&.up
  end

  it "comprime o botão pressionado" do
    visit "/"
    press(".narrate .button") { expect(computed(".narrate .button", "transform")).to start_with("matrix(0.98") }
  end

  it "não comprime nem transiciona com movimento reduzido" do
    emulate(["prefers-reduced-motion", "reduce"])
    visit "/"
    press(".narrate .button") { expect(computed(".narrate .button", "transform")).to eq("none") }
    expect(computed(".narrate .button", "transitionDuration")).to eq("0s")
  end

  it "não reage em cartão que não é clicável" do
    visit "/"
    press("#quota") { expect(computed("#quota", "transform")).to eq("none") }
  end

  it "troca de área com transição, leva o foco ao título e limpa o nome depois" do
    visit "/"
    page.execute_script("window.count = 0; const f = document.startViewTransition.bind(document); document.startViewTransition = (cb) => { window.count++; return f(cb); }")
    find("nav a[href='#historico']").click
    wait_until { js("document.activeElement.textContent") == "Histórico" }
    expect(js("window.count")).to eq(1)
    expect(page).to have_no_css("html.switching")
    expect(computed("main", "viewTransitionName")).to eq("none")
  end

  it "troca direto com movimento reduzido ou sem suporte" do
    emulate(["prefers-reduced-motion", "reduce"])
    visit "/"
    page.execute_script("window.count = 0; document.startViewTransition = () => { window.count++; }")
    find("nav a[href='#narrar']").click
    expect(page).to have_css("#narrar.current")
    expect(js("window.count")).to eq(0)
    emulate
    page.execute_script("document.startViewTransition = undefined")
    find("nav a[href='#ajustes']").click
    expect(page).to have_css("#ajustes.current")
  end
end
