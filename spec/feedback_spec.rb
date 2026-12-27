# Critérios de docs/specs/020-retorno-das-operacoes.md
require "json"
require "rack/test"
require "tmpdir"
require_relative "browser_helper"

RSpec.describe "Retorno das operações", type: :feature, driver: :arauto do
  include_context "navegador"

  # Deixa a página marcada: se ela recarregar, a marca some (e a narração iria junto).
  def mark = page.execute_script("window.same = true")
  def same_page? = js("window.same === true")

  def settings(category = "atalhos")
    visit "/#ajustes/#{category}"
    expect(page).to have_css("#ajustes.current")
    mark
  end

  def add_link(name, url)
    fill_in "new-link", with: name
    within("#links-card") do
      all("input[name=url]").last.set(url)
      click_button "Adicionar"
    end
  end

  it "adiciona e remove atalhos sem recarregar, avisando cada vez" do
    settings
    add_link "Exemplo", "exemplo.com"
    expect(page).to have_css("#toasts .toast", text: "Atalho adicionado.")
    find("#links-card summary", text: "Exemplo").click
    click_button "Remover Exemplo"
    find("#confirm-ok").click
    expect(page).to have_css("#toasts .toast", text: "Atalho removido.")
    expect(page).to have_no_css("#links-card summary", text: "Exemplo")
    expect(same_page?).to be(true)
  end

  it "troca tema, nome e buscador sem recarregar" do
    settings "aparencia"
    find(".segmented label", text: "Claro").click
    find(".segmented").ancestor("form").click_button("Salvar")
    expect(page).to have_css('html[data-theme="light"]')
    find(".categories a[href='#ajustes/geral']").click
    fill_in "name", with: "Ana"
    find("input[name=name]").ancestor("form").click_button("Salvar")
    expect(page).to have_css('#greeting[data-name="Ana"]', visible: :all)
    find(".categories a[href='#ajustes/atalhos']").click
    find("select[name=engine]").ancestor("form").click_button("Salvar")
    expect(page).to have_css("#toasts .toast", text: "Ajustes salvos.", minimum: 2)
    expect(same_page?).to be(true)
  end

  it "mostra o erro junto do formulário e preserva o que foi digitado" do
    settings
    add_link "Ruim", "javascript:alert(1)"
    expect(page).to have_css("#links-card .form-error[role=alert]")
    expect(find("#new-link").value).to eq("Ruim")
    expect(same_page?).to be(true)
  end

  it "avisa quando não há conexão, não some sozinho e permite tentar de novo" do
    settings
    page.execute_script("window.real = window.fetch; window.fetch = () => Promise.reject(new TypeError('offline'))")
    add_link "Exemplo", "exemplo.com"
    expect(page).to have_css("#toasts .toast[data-type=error][role=alert]", text: "Sem conexão")
    expect(find("#new-link").value).to eq("Exemplo")
    page.execute_script("window.fetch = window.real")
    within("#toasts") { click_button "Tentar de novo" }
    expect(page).to have_css("#links-card summary", text: "Exemplo")
  end

  it "ignora o segundo envio enquanto o primeiro não voltou" do
    settings
    page.execute_script("window.calls = 0; window.fetch = () => { window.calls++; return new Promise(() => {}); }")
    add_link "Exemplo", "exemplo.com"
    page.execute_script("const f = document.querySelector('#new-link').form; f.requestSubmit(); f.requestSubmit()")
    expect(js("window.calls")).to eq(1)
    expect(page).to have_css("#links-card button:disabled .spin")
  end

  it "guarda no máximo três avisos, no topo, longe do player e do menu" do
    settings
    page.execute_script("for (let i = 0; i < 5; i++) window.arauto.toast('info', 'aviso ' + i)")
    expect(page).to have_css("#toasts .toast", count: 3)
    expect(js("document.querySelector('#toasts').getBoundingClientRect().bottom < 300")).to be(true)
  end

  it "atualiza a cota sem recarregar e marca a leitura nova" do
    shared = Arauto::App.settings.shared
    wait = Arauto::App.settings.usage_wait
    Dir.mktmpdir do |dir|
      File.write("#{dir}/enabled", "")
      write = ->(percent) { File.write("#{dir}/usage.json", JSON.generate(is_error: false, result: "Current session: #{percent}% used")) }
      write.(10)
      Arauto::App.set :shared, dir
      Arauto::App.set :usage_wait, 3
      visit "/"
      expect(page).to have_css("#quota strong", text: "10%")
      mark
      server = Thread.new do
        Timeout.timeout(5) { sleep 0.05 until File.exist?("#{dir}/refresh") }
        write.(55)
        File.utime(Time.now + 2, Time.now + 2, "#{dir}/usage.json")
      end
      click_button "Atualizar"
      expect(page).to have_css("#quota strong", text: "55%")
      expect(page).to have_css("#quota [data-fresh]", text: "atualizado agora")
      expect(same_page?).to be(true)
      server.join
    end
  ensure
    Arauto::App.set :shared, shared
    Arauto::App.set :usage_wait, wait
  end
end

# Arquivo estático que regrava o cookie, chegando depois do envio, apagaria a mensagem de erro.
RSpec.describe "Sessão e arquivos estáticos" do
  include Rack::Test::Methods

  def app = Arauto::App

  it "não grava cookie ao entregar arquivo ou ícone" do
    store = Arauto::Store.new(":memory:")
    Arauto::App.set :store, store
    Arauto::App.set :password, nil
    %w[/style.css /app.js /wallpapers/forest/thumbnail.webp].each do |path|
      get path
      expect(last_response.headers["set-cookie"]).to be_nil, path
    end
    get "/links/999/icon"
    expect(last_response.headers["set-cookie"]).to be_nil
    get "/"
    expect(last_response.headers["set-cookie"]).not_to be_nil
  end
end
