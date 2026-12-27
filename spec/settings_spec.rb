# Critérios de docs/specs/021-ajustes-por-categorias.md
require "rack/test"
require_relative "browser_helper"

CATEGORIES = %w[geral aparencia atalhos voz integracoes acessibilidade sobre].freeze

RSpec.describe "Ajustes por categorias", type: :feature, driver: :arauto do
  include_context "navegador"

  def shown = js("[...document.querySelectorAll('#ajustes .panel')].filter((p) => p.offsetParent).map((p) => p.dataset.category)")

  def open(category)
    visit "/#ajustes/#{category}"
    expect(page).to have_css(".panel[data-category=#{category}]")
  end

  it "mostra uma categoria por vez e anuncia a atual" do
    visit "/#ajustes"
    expect(shown).to eq(["geral"])
    find(".categories a[href='#ajustes/voz']").click
    wait_until { shown == ["voz"] }
    expect(page).to have_css(".categories a[href='#ajustes/voz'][aria-current=page]")
    expect(page).to have_css("nav a[data-nav][href='#ajustes'][aria-current=page]")
    wait_until { js("document.activeElement.textContent") == "Voz e narração" }
  end

  it "usa o voltar do navegador sem recarregar" do
    visit "/#ajustes/geral"
    page.execute_script("window.same = true")
    find(".categories a[href='#ajustes/sobre']").click
    wait_until { shown == ["sobre"] }
    page.go_back
    wait_until { shown == ["geral"] }
    expect(js("window.same")).to be(true)
  end

  it "leva os atalhos da página à categoria certa" do
    visit "/"
    click_link "Editar"
    wait_until { shown == ["atalhos"] && js("document.activeElement.id") == "new-link" }
    visit "/"
    expect(page).to have_css("a[href='#ajustes/atalhos']", text: "Adicionar", visible: :all)
  end

  it "no celular, abre a lista e depois a categoria, sem rolagem lateral em 320px" do
    page.current_window.resize_to(320, 640)
    visit "/#ajustes"
    expect(page).to have_css(".categories a", count: 7)
    expect(shown).to eq([])
    CATEGORIES.each do |category|
      open(category)
      expect(page).to have_no_css(".categories a")
      expect(js("document.documentElement.scrollWidth - document.documentElement.clientWidth")).to eq(0), category
    end
    click_link "Voltar"
    expect(page).to have_css(".categories a", count: 7)
  ensure
    page.current_window.resize_to(1280, 800)
  end

  it "guarda reduzir movimento e contraste neste navegador" do
    open("acessibilidade")
    find("label.check", text: "Reduzir movimento").click
    find("label.check", text: "Aumentar contraste").click
    visit "/#ajustes/acessibilidade"
    expect(page).to have_css("html[data-motion=reduce][data-contrast=more]")
    expect(js("getComputedStyle(document.querySelector('.categories a')).transitionDuration")).to eq("0s")
    expect(js("getComputedStyle(document.querySelector('#ajustes .glass')).backdropFilter")).to eq("none")
    page.execute_script("localStorage.clear()")
  end

  it "salva nome e tema em formulários separados sem apagar um ao outro" do
    open("geral")
    fill_in "name", with: "Danilo"
    click_button "Salvar"
    wait_until { store.setting("name") == "Danilo" }
    open("aparencia")
    find(".segmented label", text: "Claro").click
    first(".panel[data-category=aparencia] button", text: "Salvar").click
    wait_until { store.setting("theme") == "light" }
    expect(store.setting("name")).to eq("Danilo")
  end
end

RSpec.describe "Marcação dos Ajustes" do
  include Rack::Test::Methods

  def app = Arauto::App

  before do
    app.set :store, Arauto::Store.new(":memory:")
    app.set :password, nil
  end

  def html
    get "/"
    last_response.body.dup.force_encoding("UTF-8")
  end

  it "tem as sete categorias e todos os campos de antes" do
    CATEGORIES.each { |category| expect(html).to include(%(data-category="#{category}"), %(href="#ajustes/#{category}")) }
    expect(html).to include('name="name"', 'name="theme"', 'name="wallpaper"', 'name="engine"', 'id="voice"', 'id="rate"', 'id="integrations"', 'id="links-card"')
    expect(html[%r{<header>.*?</header>}m]).not_to include(%(href="#ajustes"))
  end

  it "mostra a versão em execução" do
    expect(html).to include("desenvolvimento")
    app.set :version, "abc1234"
    expect(html).to include("abc1234")
  ensure
    app.set :version, nil
  end

  it "passa o commit para o container na atualização" do
    root = File.expand_path("..", __dir__)
    %w[scripts/update.sh compose.yaml Dockerfile].each do |file|
      expect(File.read("#{root}/#{file}")).to include("ARAUTO_VERSION"), file
    end
  end
end
