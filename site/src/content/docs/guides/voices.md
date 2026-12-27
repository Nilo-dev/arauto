---
title: "Ouvir textos e escolher a voz"
editUrl: https://github.com/Nilo-dev/arauto/edit/main/docs/guides/voices.md
---
A leitura usa as vozes do aparelho e do navegador em que a página está aberta. O servidor não gera áudio, por isso o Arauto é leve e a lista muda de um aparelho para outro.

## Escolher voz e velocidade

1. Abra **Ajustes → Voz e narração**.
2. Escolha em **Voz do aparelho** e ajuste **Velocidade**.

## Instalar uma voz

Se a lista estiver vazia ou sem português, instale uma voz e reabra o navegador. Os nomes dos menus variam entre versões.

- **Linux:** `sudo apt install speech-dispatcher espeak-ng` (Debian e Ubuntu). A voz do eSpeak soa robótica. Em navegadores instalados por Snap ou Flatpak, as vozes podem não aparecer.
- **Windows:** Configurações → Hora e idioma → Fala → Adicionar vozes.
- **Android:** procure "conversão de texto em voz" nas configurações e baixe o português.
- **iPhone e iPad:** Ajustes → Acessibilidade → Conteúdo Falado → Vozes.
- **macOS:** Ajustes do Sistema → Acessibilidade → Conteúdo Falado.

Se mesmo assim não houver vozes, teste outro navegador.

## Limitações

- A qualidade varia entre aparelhos.
- No celular, a leitura pode parar com a tela apagada.
- Algumas vozes enviam o texto a um serviço do fabricante. Veja [privacidade](/arauto/reference/privacy/).
