ENV["RACK_ENV"] = "test"

require "rack/test"
require_relative "../app"

RSpec.describe Arauto::App do
  include Rack::Test::Methods

  def app
    Arauto::App
  end

  let(:store) { Arauto::Store.new(":memory:") }
  let(:token) { "a" * 64 }

  before do
    app.set :store, store
    app.set :password, nil
  end

  def submit(path, params = {})
    post path, params.merge(csrf: token), "rack.session" => { csrf: token }
  end

  it "mostra a página" do
    get "/"
    expect(last_response).to be_ok
    expect(last_response.body).to include("Narrar um texto")
  end

  it "salva um atalho e completa o https" do
    submit "/links", title: "", url: "exemplo.com"
    expect(store.links.first).to include("title" => "exemplo.com", "url" => "https://exemplo.com")
  end

  it "recusa endereços que executam código" do
    ["javascript:alert(1)", "data:text/html,oi", "http://", "com espaço"].each do |url|
      submit "/links", url: url
    end
    expect(store.links).to be_empty
  end

  it "salva um texto e usa a primeira linha como título" do
    submit "/narrations", text: "Primeira linha\nSegunda linha"
    expect(store.narrations.first["title"]).to eq("Primeira linha")
  end

  it "recusa texto vazio e texto grande demais" do
    submit "/narrations", text: "   "
    submit "/narrations", text: "a" * (Arauto::Store::MAX_TEXT + 1)
    expect(store.narrations).to be_empty
  end

  it "escapa o HTML do que foi colado" do
    store.add_narration("<script>x</script>", "<img src=x onerror=alert(1)>")
    get "/"
    expect(last_response.body).not_to include("<script>x", "<img src=x")
  end

  it "apaga atalhos e narrações" do
    link = store.add_link("a", "https://a.com")
    narration = store.add_narration("b", "c")
    submit "/links/#{link}/delete"
    submit "/narrations/#{narration}/delete"
    expect(store.links + store.narrations).to be_empty
  end

  it "recusa envio sem o token do formulário" do
    post "/narrations", text: "oi"
    expect(last_response.status).to eq(403)
    expect(store.narrations).to be_empty
  end

  it "exige a senha quando ela está definida" do
    app.set :password, "segredo"
    get "/"
    expect(last_response.status).to eq(401)

    basic_authorize "qualquer", "errada"
    get "/"
    expect(last_response.status).to eq(401)

    basic_authorize "qualquer", "segredo"
    get "/"
    expect(last_response).to be_ok
  end
end
