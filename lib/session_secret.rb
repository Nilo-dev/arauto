require "fileutils"
require "securerandom"

module Arauto
  # Sem ARAUTO_SECRET, a chave é gerada uma vez e guardada junto dos dados.
  module SessionSecret
    def self.load(path, from_env)
      return from_env unless from_env.to_s.empty?

      FileUtils.mkdir_p(File.dirname(path))
      begin
        File.open(path, File::WRONLY | File::CREAT | File::EXCL, 0o600) do |file|
          file.write(SecureRandom.hex(64))
        end
      rescue Errno::EEXIST
        # já foi criada em uma execução anterior
      end
      File.read(path)
    end
  end
end
