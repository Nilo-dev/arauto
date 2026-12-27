require "json"

module Arauto
  # O mínimo do protocolo MCP (Streamable HTTP, sem sessão) para uma ferramenta.
  class Mcp
    VERSIONS = ["2025-11-25", "2025-06-18", "2025-03-26"].freeze

    TOOL = {
      name: "narrar",
      title: "Enviar texto para o Arauto",
      description: "Salva um texto no histórico do Arauto, para a pessoa ouvir em voz alta depois. " \
                   "Use quando ela pedir para enviar algo ao Arauto ou ao assistente de voz. " \
                   "Envie o texto em prosa simples, sem marcação Markdown, pois ele será lido em voz alta.",
      inputSchema: {
        type: "object",
        properties: {
          texto: { type: "string", description: "Texto a ser lido" },
          titulo: { type: "string", description: "Título curto para o histórico" }
        },
        required: ["texto"]
      },
      annotations: { readOnlyHint: false, destructiveHint: false }
    }.freeze

    def initialize(store)
      @store = store
    end

    # Devolve a resposta, ou nil para notificações.
    def handle(message)
      return error(nil, -32600, "Pedido inválido") unless message.is_a?(Hash) && message["method"].is_a?(String)
      return unless message.key?("id")

      id = message["id"]
      params = message["params"].is_a?(Hash) ? message["params"] : {}
      case message["method"]
      when "initialize" then result(id, hello(params["protocolVersion"]))
      when "ping" then result(id, {})
      when "tools/list" then result(id, { tools: [TOOL] })
      when "tools/call" then call(id, params)
      else error(id, -32601, "Método desconhecido")
      end
    end

    private

    def hello(version)
      { protocolVersion: VERSIONS.include?(version) ? version : VERSIONS.first,
        capabilities: { tools: {} },
        serverInfo: { name: "arauto", version: "1" } }
    end

    def call(id, params)
      return error(id, -32602, "Ferramenta desconhecida") unless params["name"] == TOOL[:name]

      arguments = params["arguments"].is_a?(Hash) ? params["arguments"] : {}
      @store.add_narration(arguments["titulo"], arguments["texto"])
      result(id, text("Salvo no histórico do Arauto. Recarregue a página para ouvir.", false))
    rescue Invalid => e
      result(id, text(e.message, true))
    end

    def text(message, failed)
      { content: [{ type: "text", text: message }], isError: failed }
    end

    def result(id, value)
      { jsonrpc: "2.0", id: id, result: value }
    end

    def error(id, code, message)
      { jsonrpc: "2.0", id: id, error: { code: code, message: message } }
    end
  end
end
