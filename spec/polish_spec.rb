# Critérios de docs/specs/015-polimento.md
require "cgi"
require "rack/test"
require_relative "../app"

RSpec.describe "Polimento da interface" do
  include Rack::Test::Methods

  def app = Arauto::App

  read = ->(path) { File.read(File.expand_path("../#{path}", __dir__), encoding: "UTF-8") }
  let(:css) { read.("public/style.css") }
  let(:store) { Arauto::Store.new(":memory:") }

  before do
    app.set :store, store
    app.set :password, nil
  end

  def page
    get "/"
    last_response.body.dup.force_encoding("UTF-8")
  end

  it "tem busca em uma peça, com lupa e botão nomeado" do
    form = page[%r{<form class="search".*?</form>}m]
    expect(form).to include('href="#i-search"', 'href="#i-arrow-right"', 'aria-label="Pesquisar"')
    expect(form).not_to include(">Ir<")
  end

  it "usa o sprite Lucide no lugar de caracteres" do
    %w[views/index.erb views/_status.erb public/style.css].each do |file|
      expect(read.(file)).not_to match(/[▶●○✓]|>\+</), file
    end
    %w[house audio-lines history settings search arrow-right play plus circle-check circle-dashed loader-circle circle-alert].each do |icon|
      expect(page).to include(%(<symbol id="i-#{icon}"))
    end
    expect(read.("public/lucide-LICENSE.txt")).to include("ISC License")
  end

  it "mostra o estado da conexão com ícone, texto e provedor" do
    expect(page).to include('data-state="disconnected" data-provider="claude"', "#i-circle-dashed", "Não conectado")
  end

  it "prevê os quatro estados em um componente" do
    component = read.("views/_status.erb")
    %w[connected disconnected loading error circle-check circle-dashed loader-circle circle-alert].each do |word|
      expect(component).to include(word)
    end
  end

  it "define os tokens" do
    %w[--control-h --icon-s --icon-m --motion-fast --motion-normal --radius-m --space-section].each do |token|
      expect(css).to include("#{token}:")
    end
  end

  it "estiliza a rolagem só com ponteiro fino e fora do alto contraste" do
    expect(css).to include("@media (pointer: fine) and (forced-colors: none)", "::-webkit-scrollbar { width: 8px; height: 8px; }",
                           "scrollbar-width: thin")
  end

  it "mantém o nome completo do atalho acessível quando cortado" do
    store.add_link("Um nome de atalho bem comprido mesmo", "exemplo.com")
    expect(page).to include('title="Um nome de atalho bem comprido mesmo"')
    expect(css).to include("-webkit-line-clamp: 2")
  end
end
