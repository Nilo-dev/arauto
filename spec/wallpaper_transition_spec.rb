# Critérios de docs/specs/017-transicao-de-wallpaper.md, em um navegador de verdade.
require "uri"
require "capybara/rspec"
require "capybara/cuprite"
require_relative "../app"

# Fica na frente da aplicação para contar, atrasar ou derrubar o download dos fundos.
class WallpaperGate
  class << self
    attr_accessor :hold, :broken
    attr_reader :requests

    def reset
      @hold = nil
      @broken = nil
      @requests = []
    end
  end
  reset

  def initialize(app)
    @app = app
  end

  def call(env)
    path = env["PATH_INFO"]
    if path.match?(%r{/wallpapers/[^/]+/(desktop|mobile)\.webp})
      self.class.requests << path
      return [500, { "content-type" => "text/plain" }, ["falhou"]] if self.class.broken && path.include?(self.class.broken)

      sleep 0.05 while self.class.hold && path.include?(self.class.hold)
    end
    @app.call(env)
  end
end

Capybara.register_driver(:arauto) do |app|
  Capybara::Cuprite::Driver.new(app, window_size: [1280, 800], browser_options: { "no-sandbox" => nil }, process_timeout: 30)
end
Capybara.server = :puma, { Silent: true }

RSpec.describe "Transição de wallpaper", type: :feature, driver: :arauto do
  let(:store) { Arauto::Store.new(":memory:") }

  before do
    WallpaperGate.reset
    Arauto::App.set :store, store
    Arauto::App.set :password, nil
    Capybara.app = WallpaperGate.new(Arauto::App)
    page.driver.browser.page.command("Network.clearBrowserCache")
  end

  after { WallpaperGate.reset }

  def open_settings
    visit "/#ajustes"
    expect(page).to have_css("#appearance")
  end

  def choose_wallpaper(id) = find(%(.choice:has(input[value="#{id}"]))).click
  def shown = find("body")["data-wallpaper"]
  def base_image = page.evaluate_script("getComputedStyle(document.querySelector('.wallpaper')).backgroundImage")
  def large(id) = WallpaperGate.requests.grep(%r{/#{id}/(desktop|mobile)})

  def wait_until
    Timeout.timeout(5) { sleep 0.05 until yield }
  end

  it "baixa uma única imagem grande ao abrir" do
    open_settings
    wait_until { WallpaperGate.requests.any? }
    sleep 0.5
    expect(WallpaperGate.requests.size).to eq(1)
  end

  it "mantém o fundo anterior até o novo chegar, e só então salva" do
    open_settings
    WallpaperGate.hold = "/forest/"
    choose_wallpaper "forest"

    expect(page).to have_css(".choice[data-loading] input[value=forest]", visible: :all)
    expect(shown).to eq("ember-dunes")
    expect(base_image).to include("ember-dunes")
    sleep 0.6
    expect(store.setting("wallpaper")).not_to eq("forest")

    WallpaperGate.hold = nil
    expect(page).to have_css('body[data-wallpaper="forest"]')
    wait_until { store.setting("wallpaper") == "forest" }
    expect(page).to have_no_css(".wallpaper-next")
    expect(base_image).to include("forest")
    expect(page).to have_no_css(".choice[data-loading]")
  end

  it "fica com a última escolha, mesmo que a anterior chegue depois" do
    open_settings
    WallpaperGate.hold = "/forest/"
    choose_wallpaper "forest"
    choose_wallpaper "coastline"
    choose_wallpaper "glacier"
    expect(page).to have_css('body[data-wallpaper="glacier"]')
    WallpaperGate.hold = nil
    sleep 1
    expect(shown).to eq("glacier")
    expect(store.setting("wallpaper")).to eq("glacier")
  end

  it "não troca nem salva quando a imagem falha, e permite tentar de novo" do
    open_settings
    WallpaperGate.broken = "/forest/"
    choose_wallpaper "forest"

    expect(page).to have_css("#wall-error", text: "Não consegui carregar")
    expect(shown).to eq("ember-dunes")
    expect(page).to have_checked_field("wallpaper", with: "ember-dunes", visible: :all)
    sleep 0.6
    expect(store.setting("wallpaper")).not_to eq("forest")

    WallpaperGate.broken = nil
    click_button "Tentar de novo"
    expect(page).to have_css('body[data-wallpaper="forest"]')
    expect(page).to have_no_css("#wall-error")
    wait_until { store.setting("wallpaper") == "forest" }
  end

  it "troca para os fundos sem imagem e volta" do
    open_settings
    choose_wallpaper "solid"
    expect(page).to have_css('body[data-wallpaper="solid"]:not([data-photo])')
    wait_until { store.setting("wallpaper") == "solid" }
    choose_wallpaper "forest"
    expect(page).to have_css('body[data-wallpaper="forest"][data-photo]')
  end

  it "troca sem animação com movimento reduzido" do
    page.driver.browser.page.command("Emulation.setEmulatedMedia", features: [{ name: "prefers-reduced-motion", value: "reduce" }])
    open_settings
    page.execute_script(<<~JS)
      window.layers = 0;
      new MutationObserver((list) => list.forEach((m) => { window.layers += m.addedNodes.length; }))
        .observe(document.querySelector('.wallpaper'), { childList: true });
    JS
    choose_wallpaper "forest"
    expect(page).to have_css('body[data-wallpaper="forest"]')
    expect(page.evaluate_script("window.layers")).to eq(0)
  ensure
    page.driver.browser.page.command("Emulation.setEmulatedMedia", features: [])
  end

  it "antecipa o download quando o ponteiro para na miniatura" do
    open_settings
    find('.choice:has(input[value="forest"])').hover
    wait_until { large("forest").size == 1 }
    expect(shown).to eq("ember-dunes")
  end
end
