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
  const state = byId("state");
  const position = byId("position");
  const progress = byId("chunks");
  const quickRate = byId("player-rate");
  const expand = byId("expand");
  const showText = byId("show-text");
  let run = 0;
  let paused = false;
  let chunks = [];
  let index = 0;
  let title = "";
  let source = "";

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

  // Cancelar invalida os avisos da fala anterior.
  const silence = () => {
    run += 1;
    synth.cancel();
  };

  const halt = () => {
    silence();
    idle();
  };

  const mark = () => {
    state.textContent = paused ? "Pausado" : "Lendo";
    pause.textContent = paused ? "Continuar" : "Pausar";
    position.textContent = `trecho ${index + 1} de ${chunks.length}`;
    progress.max = chunks.length;
    progress.value = index + 1;
    byId("prev").disabled = index === 0;
    byId("next").disabled = index >= chunks.length - 1;
  };

  const read = () => {
    if (index >= chunks.length) return idle("Fim da leitura.");
    mark();
    const current = run;
    // Lidos a cada pedaço: dá para trocar voz e velocidade durante a leitura.
    const selected = synth.getVoices().find((v) => v.voiceURI === voice.value);
    const utterance = new SpeechSynthesisUtterance(chunks[index]);
    if (selected) utterance.voice = selected;
    utterance.lang = selected ? selected.lang : "pt-BR";
    utterance.rate = Number(rate.value);
    utterance.onend = () => {
      if (current !== run) return;
      index += 1;
      read();
    };
    utterance.onerror = () => {
      if (current !== run) return;
      idle("Não consegui ler este texto. Confira a voz em Ajustes.");
      noVoices.hidden = synth.getVoices().length > 0;
    };
    synth.speak(utterance);
  };

  const flat = (text) => text.replace(/\s+/g, " ").trim();
  const inHistory = () => [...document.querySelectorAll("#history-list article")]
    .find((entry) => flat(entry.querySelector(".text").textContent) === flat(source));

  const speak = (name, text) => {
    halt();
    title = name;
    source = text;
    chunks = split(text);
    index = 0;
    playing.textContent = title;
    player.hidden = !chunks.length;
    showText.hidden = false;
    status.textContent = `Lendo "${title}"`;
    read();
  };

  const move = (step) => {
    index = Math.min(Math.max(index + step, 0), chunks.length - 1);
    if (paused) return mark();
    silence();
    read();
  };

  window.arauto = Object.assign(window.arauto || {}, { speak });

  document.addEventListener("click", (event) => {
    const button = event.target.closest("[data-play]");
    if (!button) return;
    const entry = document.querySelector(`#history-list article[data-id="${button.dataset.play}"]`);
    speak(entry.querySelector("h3").textContent, entry.querySelector(".text").textContent);
  });

  // O pause nativo falha em alguns navegadores: aqui a fala para e o trecho é relido.
  pause.addEventListener("click", () => {
    paused = !paused;
    if (!paused) return read();
    silence();
    mark();
  });
  byId("prev").addEventListener("click", () => move(-1));
  byId("next").addEventListener("click", () => move(1));

  const toggle = () => {
    const open = expand.getAttribute("aria-expanded") !== "true";
    expand.setAttribute("aria-expanded", open);
  };
  expand.addEventListener("click", toggle);
  byId("now").addEventListener("click", toggle);

  showText.addEventListener("click", () => {
    const entry = inHistory();
    if (!entry) return (showText.hidden = true);
    entry.querySelector("details").open = true;
    location.hash = "#historico";
    // Depois da troca de área.
    setTimeout(() => entry.scrollIntoView({ block: "center" }), 350);
  });

  // A mesma velocidade dos Ajustes, à mão durante a leitura.
  quickRate.replaceChildren(...[...rate.options].map((o) => new Option(o.textContent, o.value)));
  quickRate.addEventListener("change", () => {
    rate.value = quickRate.value;
    rate.dispatchEvent(new Event("change"));
  });
  // O fim da página não fica atrás do player, qualquer que seja a altura dele.
  if (window.ResizeObserver) {
    new ResizeObserver(() => document.documentElement.style.setProperty("--player-h", `${player.offsetHeight}px`)).observe(player);
  }

  stop.addEventListener("click", halt);
  voice.addEventListener("change", () => remember("voice", voice.value));
  rate.addEventListener("change", () => {
    quickRate.value = rate.value;
    remember("rate", rate.value);
  });
  if ([...rate.options].some((option) => option.value === recall("rate"))) rate.value = recall("rate");
  quickRate.value = rate.value;

  loadVoices();
  // As vozes podem demorar a carregar; só avisa se continuar sem nenhuma.
  setTimeout(() => { noVoices.hidden = synth.getVoices().length > 0; }, 2000);
  synth.addEventListener?.("voiceschanged", loadVoices);
  window.addEventListener("pagehide", halt);
})();
