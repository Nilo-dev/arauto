# Critérios de docs/specs/024-repositorio-sem-gerados.md
RSpec.describe "Repositório" do
  root = File.expand_path("..", __dir__)

  it "não versiona o que o .gitignore exclui" do
    ignored = IO.popen(["git", "-C", root, "ls-files", "-ci", "--exclude-standard"], &:read).lines
    expect(ignored.size).to eq(0), "#{ignored.size} arquivos, como #{ignored.first(3).join}"
  end

  it "mantém os arquivos-fonte do site" do
    %w[astro.config.mjs check.mjs landing.mdx package.json package-lock.json prepare.mjs theme.css src/content.config.ts].each do |file|
      expect(File.file?("#{root}/site/#{file}")).to be(true), file
    end
  end
end
