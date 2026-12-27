# Critérios de docs/specs/004-favicon.md
require "rack/test"
require "socket"
require_relative "../app"

PNG = "\x89PNG\r\n\x1A\nicone".b

RSpec.describe Arauto::Favicon do
  def finder(pages)
    described_class.new(get: ->(uri) { pages[uri.to_s] && [uri, pages[uri.to_s].b] })
  end

  it "usa o ícone declarado na página, com caminho relativo" do
    pages = { "https://a.com/jogo/" => '<link rel="shortcut icon" href="img/i.png">', "https://a.com/jogo/img/i.png" => PNG }
    expect(finder(pages).find("https://a.com/jogo/")).to eq(["image/png", PNG])
  end

  it "cai para /favicon.ico" do
    ico = "\x00\x00\x01\x00x".b
    expect(finder("https://a.com/favicon.ico" => ico).find("https://a.com/x")).to eq(["image/x-icon", ico])
  end

  it "reconhece SVG" do
    svg = '<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg"/>'
    expect(finder("https://a.com/favicon.ico" => svg).find("https://a.com").first).to eq("image/svg+xml")
  end

  it "recusa o que não é imagem" do
    expect(finder("https://a.com/favicon.ico" => "<!doctype html><svg></svg>").find("https://a.com")).to be_nil
  end

  it "segue redirecionamento e respeita o limite de tamanho num servidor local" do
    server = TCPServer.new("127.0.0.1", 0)
    thread = Thread.new do
      loop do
        client = server.accept
        path = client.gets.split[1]
        nil until client.gets == "\r\n"
        status, headers, body =
          case path
          when "/favicon.ico" then ["302 Found", "Location: /real.png\r\n", ""]
          when "/real.png" then ["200 OK", "", PNG]
          when "/grande/i.png" then ["200 OK", "", PNG + ("x" * 600_000)]
          when "/grande/" then ["200 OK", "", '<link rel="icon" href="i.png">']
          else ["404 Not Found", "", ""]
          end
        client.write("HTTP/1.1 #{status}\r\n#{headers}Content-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n")
        client.write(body) rescue nil
        client.close
      end
    end
    base = "http://127.0.0.1:#{server.addr[1]}"
    expect(described_class.new.find("#{base}/grande/")).to eq(["image/png", PNG])
    thread.kill
    server.close
  end
end

RSpec.describe "Ícone do atalho na página" do
  include Rack::Test::Methods

  def app = Arauto::App

  let(:store) { Arauto::Store.new(":memory:") }
  let(:calls) { [] }
  let(:result) { ["image/png", PNG] }
  let!(:id) { store.add_link("a", "https://a.com") }

  before do
    app.set :store, store
    app.set :password, nil
    found = result
    log = calls
    app.set :favicon, Class.new { define_method(:find) { |url| log << url; found } }.new
  end

  it "mostra a imagem do atalho" do
    get "/"
    expect(last_response.body).to include(%(src="links/#{id}/icon"))
    expect(calls).to be_empty
  end

  it "busca uma vez, guarda e serve sem permitir script" do
    2.times { get "/links/#{id}/icon" }
    expect(last_response.body.b).to eq(PNG)
    expect(last_response.content_type).to eq("image/png")
    expect(last_response.headers["content-security-policy"]).to include("sandbox")
    expect(last_response.headers["x-content-type-options"]).to eq("nosniff")
    expect(calls.size).to eq(1)
  end

  context "quando o site não tem ícone" do
    let(:result) { nil }

    it "responde 404 sem insistir" do
      2.times { get "/links/#{id}/icon" }
      expect(last_response.status).to eq(404)
      expect(calls.size).to eq(1)
    end
  end

  it "exige login" do
    app.set :password, "segredo"
    get "/links/#{id}/icon"
    expect(last_response.status).to eq(302)
    expect(calls).to be_empty
  end
end
