(() => {
  const synth = window.speechSynthesis;
  const byId = (id) => document.getElementById(id);
  const voice = byId("voice");
  const rate = byId("rate");
  const pause = byId("pause");
  const stop = byId("stop");
  const status = byId("status");
  const noVoices = byId("no-voices");
  let run = 0;

  // localStorage pode estar indisponível; a preferência é só uma comodidade.
  const remember = (key, value) => {
    try { localStorage.setItem(key, value); } catch (_) {}
  };
  const recall = (key) => {
    try { return localStorage.getItem(key); } catch (_) { return null; }
  };

  document.querySelectorAll("form[data-confirm]").forEach((form) => {
    form.addEventListener("submit", (event) => {
      if (!confirm(form.dataset.confirm)) event.preventDefault();
    });
  });

  document.querySelectorAll("time").forEach((el) => {
    el.textContent = new Date(el.dateTime).toLocaleString();
  });

  // Sem ícone, o atalho fica só com o nome.
  document.querySelectorAll("img.icon").forEach((img) => {
    const remove = () => img.remove();
    if (img.complete && !img.naturalWidth) remove();
    else img.addEventListener("error", remove);
  });

  if (!synth) {
    status.textContent = "Este navegador não tem leitura em voz alta.";
    document.querySelectorAll(".play").forEach((button) => { button.disabled = true; });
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
    pause.disabled = stop.disabled = true;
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
    const selected = synth.getVoices().find((v) => v.voiceURI === voice.value);
    const next = (index) => {
      if (current !== run) return;
      if (index >= chunks.length) return idle("Fim da leitura.");
      const utterance = new SpeechSynthesisUtterance(chunks[index]);
      if (selected) utterance.voice = selected;
      utterance.lang = selected ? selected.lang : "pt-BR";
      utterance.rate = Number(rate.value);
      utterance.onend = () => next(index + 1);
      utterance.onerror = () => {
        if (current === run) idle("Não consegui ler este texto.");
      };
      status.textContent = `Lendo "${title}" (${index + 1} de ${chunks.length})`;
      synth.speak(utterance);
    };
    pause.disabled = stop.disabled = false;
    next(0);
  };

  document.querySelectorAll("article").forEach((article) => {
    article.querySelector(".play").addEventListener("click", () => {
      speak(article.querySelector("h3").textContent, article.querySelector(".text").textContent);
    });
  });

  pause.addEventListener("click", () => {
    const paused = pause.textContent === "Continuar";
    if (paused) synth.resume(); else synth.pause();
    pause.textContent = paused ? "Pausar" : "Continuar";
  });
  stop.addEventListener("click", halt);
  voice.addEventListener("change", () => remember("voice", voice.value));
  rate.addEventListener("change", () => remember("rate", rate.value));
  if (recall("rate")) rate.value = recall("rate");

  loadVoices();
  // As vozes podem demorar a carregar; só avisa se continuar sem nenhuma.
  setTimeout(() => { noVoices.hidden = synth.getVoices().length > 0; }, 2000);
  synth.addEventListener?.("voiceschanged", loadVoices);
  window.addEventListener("pagehide", halt);
})();
