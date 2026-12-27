require "fileutils"
require "sqlite3"
require "uri"

module Arauto
  class Invalid < StandardError; end

  # Links e histórico de narrações em um único arquivo SQLite.
  class Store
    MAX_TITLE = 200
    MAX_TEXT = 100_000
    MAX_URL = 2_000

    def initialize(path)
      FileUtils.mkdir_p(File.dirname(path)) unless path == ":memory:"
      @db = SQLite3::Database.new(path)
      @db.results_as_hash = true
      @db.busy_timeout = 5_000
      @lock = Mutex.new
      migrate
    end

    def links
      query("SELECT id, title, url FROM links ORDER BY id")
    end

    def add_link(title, url)
      url = clean_url(url)
      title = title.to_s.strip
      title = URI.parse(url).host if title.empty?
      insert("INSERT INTO links (title, url) VALUES (?, ?)", [title[0, MAX_TITLE], url])
    end

    def update_link(id, title, url)
      url = clean_url(url)
      title = title.to_s.strip
      title = URI.parse(url).host if title.empty?
      # Endereço novo pede ícone novo.
      query("DELETE FROM icons WHERE link_id = ?", [id.to_i]) if link(id)&.fetch("url") != url
      query("UPDATE links SET title = ?, url = ? WHERE id = ?", [title[0, MAX_TITLE], url, id.to_i])
    end

    def link(id)
      query("SELECT id, title, url FROM links WHERE id = ?", [id.to_i]).first
    end

    def delete_link(id)
      query("DELETE FROM icons WHERE link_id = ?", [id.to_i])
      query("DELETE FROM links WHERE id = ?", [id.to_i])
    end

    # Uma busca sem resultado vale por um dia.
    def icon(link_id)
      query(<<~SQL, [link_id]).first
        SELECT type, data FROM icons
        WHERE link_id = ? AND (type IS NOT NULL OR checked_at > datetime('now', '-1 day'))
      SQL
    end

    def save_icon(link_id, type, data)
      blob = data && SQLite3::Blob.new(data)
      query("INSERT OR REPLACE INTO icons (link_id, type, data) VALUES (?, ?, ?)", [link_id, type, blob])
      { "type" => type, "data" => data }
    end

    def setting(name)
      query("SELECT value FROM settings WHERE name = ?", [name]).first&.fetch("value")
    end

    def save_setting(name, value)
      query("INSERT OR REPLACE INTO settings (name, value) VALUES (?, ?)", [name, value])
    end

    def narrations(limit = 50)
      query("SELECT id, title, text, created_at FROM narrations ORDER BY id DESC LIMIT ?", [limit])
    end

    def add_narration(title, text)
      text = text.to_s.strip
      raise Invalid, "O texto está vazio." if text.empty?
      raise Invalid, "O texto passa de #{MAX_TEXT} caracteres." if text.length > MAX_TEXT

      title = title.to_s.strip
      title = text.lines.first.strip[0, 60] if title.empty?
      insert("INSERT INTO narrations (title, text) VALUES (?, ?)", [title[0, MAX_TITLE], text])
    end

    def delete_narration(id)
      query("DELETE FROM narrations WHERE id = ?", [id.to_i])
    end

    def add_grant(kind, digest, owner, ttl, client_id, redirect_uri, challenge)
      query("DELETE FROM grants WHERE expires_at <= ?", [Time.now.to_i])
      query("INSERT INTO grants VALUES (?, ?, ?, ?, ?, ?, ?)",
            [digest, kind, owner, Time.now.to_i + ttl, client_id, redirect_uri, challenge])
    end

    def grant(kind, digest, owner)
      query("SELECT * FROM grants WHERE kind = ? AND digest = ? AND owner = ? AND expires_at > ?",
            [kind, digest, owner, Time.now.to_i]).first
    end

    # Lê e apaga de uma vez: código e token de atualização valem uma única vez.
    def take_grant(kind, digest, owner)
      @lock.synchronize do
        row = @db.execute("SELECT * FROM grants WHERE kind = ? AND digest = ? AND owner = ? AND expires_at > ?",
                          [kind, digest, owner, Time.now.to_i]).first
        @db.execute("DELETE FROM grants WHERE digest = ?", [digest]) if row
        row
      end
    end

    def grants
      query("SELECT * FROM grants")
    end

    def connected?(owner)
      !query("SELECT 1 FROM grants WHERE kind = 'refresh' AND owner = ? AND expires_at > ?", [owner, Time.now.to_i]).empty?
    end

    def delete_grants
      query("DELETE FROM grants")
    end

    private

    # Só aceita http e https: um link "javascript:" executaria código na página.
    def clean_url(url)
      url = url.to_s.strip
      url = "https://#{url}" unless url.match?(%r{\A[a-z][a-z0-9+.-]*:}i)
      parsed = URI.parse(url)
      valid = parsed.is_a?(URI::HTTP) && !parsed.host.to_s.empty? && url.length <= MAX_URL
      raise Invalid, "Endereço inválido. Use http ou https." unless valid

      url
    rescue URI::InvalidURIError
      raise Invalid, "Endereço inválido. Use http ou https."
    end

    def query(sql, params = [])
      @lock.synchronize { @db.execute(sql, params) }
    end

    def insert(sql, params)
      @lock.synchronize do
        @db.execute(sql, params)
        @db.last_insert_row_id
      end
    end

    def migrate
      @db.execute_batch(<<~SQL)
        CREATE TABLE IF NOT EXISTS links (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          url TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS grants (
          digest TEXT PRIMARY KEY,
          kind TEXT NOT NULL,
          owner TEXT NOT NULL,
          expires_at INTEGER NOT NULL,
          client_id TEXT NOT NULL,
          redirect_uri TEXT,
          challenge TEXT
        );
        CREATE TABLE IF NOT EXISTS settings (
          name TEXT PRIMARY KEY,
          value TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS icons (
          link_id INTEGER PRIMARY KEY,
          type TEXT,
          data BLOB,
          checked_at TEXT NOT NULL DEFAULT (datetime('now'))
        );
        CREATE TABLE IF NOT EXISTS narrations (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          text TEXT NOT NULL,
          created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now'))
        );
      SQL
    end
  end
end
