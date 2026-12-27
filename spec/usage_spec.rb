# Critérios de docs/specs/007-cota.md
require "cgi"
require "fileutils"
require "json"
require "open3"
require "rack/test"
require "tmpdir"
require_relative "../app"

RSpec.describe "Cota do Claude" do
  include Rack::Test::Methods

  def app = Arauto::App

  RESULT = "You are currently using your subscription to power your Claude Code usage\n\n" \
           "Current session: 5% used · 39m of 5h · resets Dec 27, 1:20pm (America/Sao_Paulo)\n" \
           "Current week (all models): 24% used · day 4 of 7 · resets Dec 30, 12pm (America/Sao_Paulo)"

  let(:root) { File.expand_path("..", __dir__) }

  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      @shared = File.join(dir, "shared")
      FileUtils.mkdir_p(@shared)
      example.run
    end
  end

  before do
    app.set :store, Arauto::Store.new(":memory:")
    app.set :password, nil
    app.set :shared, @shared
    app.set :usage_wait, 0
  end

  after { app.set :shared, File.join(root, "shared") }

  def install = File.write(File.join(@shared, "enabled"), "")

  def reading(result = RESULT)
    File.write(File.join(@shared, "usage.json"), JSON.generate(is_error: false, result: result))
  end

  def page
    get "/"
    CGI.unescapeHTML(last_response.body.dup.force_encoding("UTF-8"))
  end

  def refresh
    token = page[/name="csrf" value="([^"]+)"/, 1]
    post "/usage/refresh", csrf: token
    follow_redirect!
    CGI.unescapeHTML(last_response.body.dup.force_encoding("UTF-8"))
  end

  describe "na página" do
    it "não aparece sem o recurso instalado" do
      expect(page).not_to include("Cota do Claude")
    end

    it "avisa que ainda não há leitura" do
      install
      expect(page).to include("Cota do Claude", "Nenhuma leitura ainda")
    end

    it "mostra sessão e semana com renovação e hora da leitura" do
      install
      reading
      html = page
      expect(html).to include("Sessão (5 h)", "5%", "renova 27/12 às 13:20")
      expect(html).to include("Semana (todos os modelos)", "24%", "renova 30/12 às 12:00")
      expect(html).to match(/lido em <time datetime="\d{4}-/)
    end

    it "mostra limites semanais por modelo" do
      install
      reading("#{RESULT}\nCurrent week (Fable): 0% used")
      expect(page).to include("Semana (Fable)", "0%")
    end

    it "mantém o último valor e avisa quando a leitura falha" do
      install
      reading
      File.write(File.join(@shared, "failed"), "")
      File.utime(Time.now + 5, Time.now + 5, File.join(@shared, "failed"))
      expect(page).to include("24%", "A última leitura falhou")
    end

    it "avisa quando o formato não é reconhecido" do
      install
      reading("outro formato")
      expect(page).to include("A última leitura falhou")
    end

    it "pede uma leitura nova e avisa se ninguém responder" do
      install
      expect(refresh).to include("O servidor não respondeu")
      expect(File).to exist(File.join(@shared, "refresh"))
    end

    it "não aceita pedido de leitura sem CSRF" do
      install
      post "/usage/refresh"
      expect(last_response.status).to eq(403)
      expect(File).not_to exist(File.join(@shared, "refresh"))
    end
  end

  describe "no servidor" do
    before do
      FileUtils.mkdir_p(File.join(@dir, "scripts"))
      FileUtils.cp(File.join(root, "scripts", "usage.sh"), File.join(@dir, "scripts"))
    end

    def run_script(output, code: 0)
      File.write(File.join(@dir, "out"), output)
      fake = File.join(@dir, "claude")
      File.write(fake, "#!/bin/sh\necho \"$@\" > #{@dir}/args\ncat #{@dir}/out\nexit #{code}\n")
      FileUtils.chmod(0o755, fake)
      Open3.capture2e({ "CLAUDE_BIN" => fake }, "bash", File.join(@dir, "scripts", "usage.sh"))
    end

    let(:good) { JSON.generate(is_error: false, result: RESULT) }

    it "grava a resposta e consome o pedido" do
      File.write(File.join(@shared, "refresh"), "")
      output, status = run_script(good)
      expect(status).to be_success, output
      expect(File.read(File.join(@shared, "usage.json"))).to eq(good)
      expect(File).not_to exist(File.join(@shared, "refresh"))
      expect(File.read(File.join(@dir, "args"))).to include("-p /usage --output-format json")
    end

    it "preserva o último valor quando o comando falha" do
      run_script(good)
      _, status = run_script("erro", code: 1)
      expect(status).not_to be_success
      expect(File.read(File.join(@shared, "usage.json"))).to eq(good)
      expect(File).to exist(File.join(@shared, "failed"))
    end

    it "instala o timer e o observador com o usuário do sudo" do
      units = File.join(@dir, "units")
      FileUtils.mkdir_p(units)
      FileUtils.cp(File.join(root, "scripts", "install-usage.sh"), File.join(@dir, "scripts"))
      run_script(good)
      env = { "UNIT_DIR" => units, "SYSTEMCTL" => "true", "CHGRP" => "true", "SUDO_USER" => "server",
              "CLAUDE_BIN" => File.join(@dir, "claude") }
      output, status = Open3.capture2e(env, "bash", File.join(@dir, "scripts", "install-usage.sh"))
      expect(status).to be_success, output
      expect(File.read(File.join(units, "arauto-usage.service"))).to include("User=server", "CLAUDE_BIN=")
      expect(File.read(File.join(units, "arauto-usage.timer"))).to include("OnUnitActiveSec=10min")
      expect(File.read(File.join(units, "arauto-usage.path"))).to include("PathExists=#{@dir}/shared/refresh")
      expect(File).to exist(File.join(@shared, "enabled"))
    end
  end

  it "está na documentação" do
    page = File.read(File.join(root, "docs/integrations/claude/usage-limits.md"), encoding: "UTF-8")
    expect(page).to include("## Cota do Claude", "claude auth login", "install-usage.sh")
  end
end
