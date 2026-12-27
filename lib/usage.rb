require "json"

module Arauto
  # Lê o que scripts/usage.sh deixa em shared/: a resposta do `claude -p /usage`.
  class Usage
    Window = Struct.new(:label, :percent, :resets)
    LINE = /^Current (session|week)(?: \(([^)]*)\))?: (\d+(?:\.\d+)?)% used(.*)$/
    WHEN = /\A([A-Z][a-z]{2}) (\d{1,2}), (\d{1,2})(?::(\d\d))?(am|pm)/
    MONTHS = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec].freeze

    def initialize(dir)
      @dir = dir
    end

    def enabled?
      File.exist?(path("enabled"))
    end

    def windows
      text = JSON.parse(File.read(path("usage.json"), encoding: "UTF-8"))["result"].to_s
      text.scan(LINE).map do |kind, scope, percent, rest|
        Window.new(label(kind, scope), percent.to_f.round, resets(rest[/resets ([^(·]+)/, 1]))
      end
    rescue Errno::ENOENT, JSON::ParserError, TypeError
      []
    end

    def read_at
      modified("usage.json")
    end

    def failed?
      failure = modified("failed")
      return true if failure && (!read_at || failure >= read_at)

      !read_at.nil? && windows.empty?
    end

    # Pede uma leitura e espera o servidor responder. Devolve false se não responder.
    def refresh(wait)
      before = stamps
      File.write(path("refresh"), "")
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + wait
      loop do
        return true if stamps != before
        return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) >= deadline

        sleep 0.2
      end
    end

    private

    def path(name)
      File.join(@dir, name)
    end

    def modified(name)
      File.mtime(path(name))
    rescue Errno::ENOENT
      nil
    end

    def stamps
      [modified("usage.json"), modified("failed")]
    end

    def label(kind, scope)
      return "Sessão (5 h)" if kind == "session"

      "Semana (#{scope == 'all models' ? 'todos os modelos' : scope})"
    end

    # "Dec 27, 1:20pm" vira "27/12 às 13:20"; o que não for reconhecido passa como veio.
    def resets(text)
      return if text.nil?

      month, day, hour, minute, half = text.match(WHEN)&.captures
      return text.strip unless month && MONTHS.include?(month)

      hour = hour.to_i % 12 + (half == "pm" ? 12 : 0)
      format("%02d/%02d às %02d:%s", day.to_i, MONTHS.index(month) + 1, hour, minute || "00")
    end
  end
end
