# Critérios de docs/specs/003-vozes.md
RSpec.describe "Ajuda sobre vozes" do
  def read(path)
    File.read(File.expand_path("../#{path}", __dir__), encoding: "UTF-8")
  end

  it "traz o aviso escondido, com link para o README" do
    notice = read("views/index.erb")[%r{<p id="no-voices"[^>]*hidden.*?</p>}m]
    expect(notice).to include("seu aparelho", "https://github.com/Nilo-dev/arauto#vozes")
  end

  it "liga o aviso à lista de vozes vazia" do
    expect(read("public/player.js")).to include('byId("no-voices")')
  end

  it "explica as vozes no README" do
    section = read("README.md")[/^## Vozes$.*?(?=^## )/m]
    expect(section).to include("Linux", "Windows", "Android", "iPhone", "macOS", "speech-dispatcher")
  end
end
