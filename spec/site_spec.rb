# Critérios de docs/specs/016-site-documentacao.md
require "yaml"
require "json"

RSpec.describe "Site da documentação" do
  root = File.expand_path("..", __dir__)
  read = ->(path) { File.read(File.join(root, path), encoding: "UTF-8") }
  workflow = -> { YAML.safe_load(read.(".github/workflows/site.yml"), aliases: true) }

  it "fica fora do contêiner do Arauto" do
    expect(read.(".dockerignore").split("\n")).to include("site")
  end

  it "não versiona o conteúdo gerado nem o resultado da montagem" do
    expect(read.(".gitignore").split("\n")).to include(
      "site/node_modules/", "site/dist/", "site/.astro/",
      "site/src/content/docs/", "site/src/assets/gerado/", "site/public/", "site/sidebar.json"
    )
  end

  it "fixa as versões" do
    package = JSON.parse(read.("site/package.json"))
    expect(package["dependencies"].values).to all(match(/\A\d+\.\d+\.\d+\z/))
    expect(File).to exist(File.join(root, "site/package-lock.json"))
  end

  it "monta em PR, só lê o repositório e publica apenas a partir da main" do
    config = workflow.()
    triggers = config["on"] || config[true] # YAML 1.1 lê "on" como booleano
    expect(triggers.keys).to include("pull_request", "push")
    expect(triggers["push"]["branches"]).to eq(["main"])
    expect(config["permissions"]).to eq("contents" => "read")
    expect(config["jobs"]["build"]).not_to have_key("permissions")
    deploy = config["jobs"]["deploy"]
    expect(deploy["permissions"]).to eq("pages" => "write", "id-token" => "write")
    expect(deploy["if"]).to include("github.ref == 'refs/heads/main'", "pull_request")
  end

  it "confere os links depois de montar" do
    commands = workflow.()["jobs"]["build"]["steps"].filter_map { |step| step["run"] }.join("\n")
    expect(commands).to include("npm ci", "npm run build")
    expect(JSON.parse(read.("site/package.json"))["scripts"]["build"]).to end_with("node check.mjs")
  end

  it "não carrega nada de fora" do
    sources = %w[site/astro.config.mjs site/landing.mdx site/theme.css].map(&read).join
    expect(sources).not_to match(%r{(@import|url\(|src=)\s*["']?https?://})
  end

  it "é citado no README" do
    expect(read.("README.md")).to include("https://nilo-dev.github.io/arauto/")
  end
end
