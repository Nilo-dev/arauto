# Critério 17 de docs/specs/009-interface-resonance.md
require "rack/test"
require_relative "../app"

RSpec.describe "Edição de atalhos" do
  include Rack::Test::Methods

  def app = Arauto::App

  let(:store) { Arauto::Store.new(":memory:") }
  let!(:id) { store.add_link("Antigo", "https://a.com") }

  before do
    app.set :store, store
    app.set :password, nil
    store.save_icon(id, "image/png", "x")
  end

  def edit(params, link = id)
    get "/"
    post "/links/#{link}", params.merge(csrf: last_response.body[/name="csrf" value="([^"]+)"/, 1])
  end

  it "muda nome e endereço e descarta o ícone antigo" do
    edit(title: "Novo", url: "b.com")
    expect(store.link(id)).to include("title" => "Novo", "url" => "https://b.com")
    expect(store.icon(id)).to be_nil
    expect(last_response.location).to end_with("/#ajustes")
  end

  it "mantém o ícone quando só o nome muda" do
    edit(title: "Novo", url: "https://a.com")
    expect(store.icon(id)).not_to be_nil
  end

  it "recusa endereço inválido" do
    edit(title: "x", url: "javascript:alert(1)")
    expect(store.link(id)["title"]).to eq("Antigo")
  end

  it "responde 404 para atalho que não existe" do
    edit({ title: "x", url: "a.com" }, 999)
    expect(last_response.status).to eq(404)
  end

  it "exige CSRF e login" do
    post "/links/#{id}", url: "b.com"
    expect(last_response.status).to eq(403)
    app.set :password, "segredo"
    get "/login"
    token = last_response.body[/name="csrf" value="([^"]+)"/, 1]
    post "/links/#{id}", url: "b.com", csrf: token
    expect(store.link(id)["url"]).to eq("https://a.com")
  ensure
    app.set :password, nil
  end

  it "oferece o formulário de edição na página" do
    get "/"
    expect(last_response.body).to include(%(action="links/#{id}"), 'value="Antigo"')
  end
end
