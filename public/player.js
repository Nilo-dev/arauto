(() => {
  const synth = window.speechSynthesis;
  const byId = (id) => document.getElementById(id);
  const voice = byId("voice");
  const rate = byId("rate");
  const pause = byId("pause");
  const stop = byId("stop");
  const status = byId("status");
  const noVoices = byId("no-voices");
  const player = byId("player");
  const playing = byId("playing");
  let run = 0;
  let paused = false;

  // localStorage pode estar indisponível; a preferência é só uma comodidade.
  const remember = (key, value) => {
    try { localStorage.setItem(key, value); } catch (_) {}
  };
  const recall = (key) => {
    try { return localStorage.getItem(key); } catch (_) { return null; }
  };

  if (!synth) {
    status.textContent = "Este navegador não tem leitura em voz alta.";
    return;
  }

  // Alguns navegadores cortam falas longas, então o texto vai em pedaços curtos.
  const split = (text, size = 200) => {
    const chunks = [];
    let current = "";
    text.split(/(?<=[.!?])\s+|\n+/).forEach((sentence) => {
      const words = sentence.trim().split(/\s+/).filter(Boolean);
      words.forEach((word) => {
        if (current && current.length + word.length + 1 > size) {
          chunks.push(current);
          current = "";
        }
        current = current ? `${current} ${word}` : word;
      });
      if (current.length > size / 2) {
        chunks.push(current);
        current = "";
      }
    });
    if (current) chunks.push(current);
    return chunks;
  };

  const loadVoices = () => {
    const voices = synth.getVoices();
    if (voices.length) noVoices.hidden = true;
    const saved = recall("voice");
    const preferred = voices.find((v) => v.voiceURI === saved) ||
      voices.find((v) => v.lang.replace("_", "-") === "pt-BR") ||
      voices.find((v) => v.lang.startsWith("pt"));
    voice.replaceChildren(...voices.map((v) => new Option(`${v.name} (${v.lang})`, v.voiceURI)));
    if (preferred) voice.value = preferred.voiceURI;
  };

  const idle = (message = "") => {
    player.hidden = true;
    paused = false;
    pause.textContent = "Pausar";
    status.textContent = message;
  };

  const halt = () => {
    run += 1;
    synth.cancel();
    idle();
  };

  const speak = (title, text) => {
    halt();
    const current = run;
    const chunks = split(text);
    const next = (index) => {
      if (current !== run) return;
      if (index >= chunks.length) return idle("Fim da leitura.");
      // Lidos a cada pedaço: dá para trocar voz e velocidade durante a leitura.
      const selected = synth.getVoices().find((v) => v.voiceURI === voice.value);
      const utterance = new SpeechSynthesisUtterance(chunks[index]);
      if (selected) utterance.voice = selected;
      utterance.lang = selected ? selected.lang : "pt-BR";
      utterance.rate = Number(rate.value);
      utterance.onend = () => next(index + 1);
      utterance.onerror = () => {
        if (current !== run) return;
        idle("Não consegui ler este texto. Confira a voz em Ajustes.");
        noVoices.hidden = synth.getVoices().length > 0;
      };
      synth.speak(utterance);
    };
    playing.textContent = title;
    player.hidden = false;
    status.textContent = `Lendo "${title}"`;
    next(0);
  };

  window.arauto = Object.assign(window.arauto || {}, { speak });

  document.addEventListener("click", (event) => {
    const button = event.target.closest("[data-play]");
    if (!button) return;
    const entry = document.querySelector(`#history-list article[data-id="${button.dataset.play}"]`);
    speak(entry.querySelector("h3").textContent, entry.querySelector(".text").textContent);
  });

  pause.addEventListener("click", () => {
    paused = !paused;
    if (paused) synth.pause(); else synth.resume();
    pause.textContent = paused ? "Continuar" : "Pausar";
  });
  stop.addEventListener("click", halt);
  voice.addEventListener("change", () => remember("voice", voice.value));
  rate.addEventListener("change", () => remember("rate", rate.value));
  if ([...rate.options].some((option) => option.value === recall("rate"))) rate.value = recall("rate");

  loadVoices();
  // As vozes podem demorar a carregar; só avisa se continuar sem nenhuma.
  setTimeout(() => { noVoices.hidden = synth.getVoices().length > 0; }, 2000);
  synth.addEventListener?.("voiceschanged", loadVoices);
  window.addEventListener("pagehide", halt);
})();
