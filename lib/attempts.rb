module Arauto
  # Limita erros de senha. A contagem é global: o IP pode ser forjado.
  class Attempts
    LIMIT = 10
    WINDOW = 60

    def initialize
      @failures = []
      @lock = Mutex.new
    end

    def blocked?
      @lock.synchronize do
        limit = now - WINDOW
        @failures.reject! { |time| time < limit }
        @failures.size >= LIMIT
      end
    end

    def fail!
      @lock.synchronize { @failures << now }
    end

    private

    def now
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end
  end
end
