require "fileutils"
require "open3"
require "tmpdir"

# Critérios de docs/specs/002-atualizacao-automatica.md
RSpec.describe "Atualização automática" do
  let(:root) { File.expand_path("..", __dir__) }

  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      example.run
    end
  end

  def sh(*command, chdir: @dir)
    out, status = Open3.capture2e(*command, chdir: chdir)
    raise "#{command.join(' ')}: #{out}" unless status.success?

    out
  end

  def git(repo, *args)
    sh("git", "-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false", *args, chdir: repo)
  end

  def commit(repo, file)
    File.write(File.join(repo, file), "x")
    git(repo, "add", "-A")
    git(repo, "commit", "-qm", file)
  end

  let(:origin) { File.join(@dir, "origin") }
  let(:server) { File.join(@dir, "server") }
  let(:log) { File.join(@dir, "docker.log") }

  before do
    FileUtils.mkdir_p(File.join(origin, "scripts"))
    FileUtils.cp(File.join(root, "scripts", "update.sh"), File.join(origin, "scripts"))
    File.write(File.join(origin, ".gitignore"), ".deployed\n.update.lock\n")
    git(origin, "init", "-q", "-b", "main")
    commit(origin, "um")
    sh("git", "clone", "-q", origin, server)

    FileUtils.mkdir_p(File.join(@dir, "bin"))
    File.write(File.join(@dir, "bin", "docker"), "#!/bin/sh\necho \"$@\" >> #{log}\nexit ${DOCKER_EXIT:-0}\n")
    FileUtils.chmod(0o755, File.join(@dir, "bin", "docker"))
  end

  def update(docker_exit: 0)
    env = { "PATH" => "#{@dir}/bin:#{ENV['PATH']}", "DOCKER_EXIT" => docker_exit.to_s }
    Open3.capture2e(env, "bash", "scripts/update.sh", chdir: server)
  end

  def builds
    File.exist?(log) ? File.readlines(log).size : 0
  end

  it "constrói na primeira vez e não repete sem commit novo" do
    2.times { expect(update.last).to be_success }
    expect(builds).to eq(1)
    expect(File.read(log)).to include("compose up -d --build")
  end

  it "avança a cópia e reconstrói quando há commit novo" do
    update
    commit(origin, "dois")
    expect(update.last).to be_success
    expect(File).to exist(File.join(server, "dois"))
    expect(builds).to eq(2)
  end

  it "tenta de novo quando a construção falha" do
    expect(update(docker_exit: 1).last).not_to be_success
    expect(update.last).to be_success
    expect(builds).to eq(2)
  end

  it "não altera nada quando a cópia divergiu" do
    commit(server, "local")
    commit(origin, "dois")
    output, status = update
    expect(status).not_to be_success
    expect(output).to include("divergiu")
    expect(builds).to eq(0)
  end

  it "não altera nada em outra branch" do
    git(server, "checkout", "-qb", "teste")
    output, status = update
    expect(status).not_to be_success
    expect(output).to include("main")
    expect(builds).to eq(0)
  end

  it "instala o timer com o usuário que chamou o sudo" do
    units = File.join(@dir, "units")
    FileUtils.mkdir_p(units)
    env = { "UNIT_DIR" => units, "SYSTEMCTL" => "true", "SUDO_USER" => "server" }
    output, status = Open3.capture2e(env, "bash", File.join(root, "scripts", "install-auto-update.sh"))
    expect(status).to be_success, output
    service = File.read(File.join(units, "arauto-update.service"))
    expect(service).to include("User=server", "ExecStart=/bin/bash \"#{root}/scripts/update.sh\"")
    expect(File.read(File.join(units, "arauto-update.timer"))).to include("OnUnitActiveSec=2min")
  end
end
