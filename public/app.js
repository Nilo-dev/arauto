(() => {
  const byId = (id) => document.getElementById(id);
  const pages = [...document.querySelectorAll(".page")];
  const links = [...document.querySelectorAll("a[data-nav]")];
  let focusNext = null;

  const still = matchMedia("(prefers-reduced-motion: reduce)");

  const show = (moveFocus) => {
    const id = location.hash.slice(1);
    const current = pages.find((page) => page.id === id) || pages[0];
    pages.forEach((page) => page.classList.toggle("current", page === current));
    links.forEach((link) => {
      if (link.hash === `#${current.id}`) link.setAttribute("aria-current", "page");
      else link.removeAttribute("aria-current");
    });
    window.scrollTo(0, 0);
    if (!moveFocus) return;
    const target = (focusNext && byId(focusNext)) || current.querySelector("h1");
    focusNext = null;
    target.focus({ preventScroll: target.tagName === "H1" });
  };

  // As áreas são um só documento: a narração segue durante a transição.
  let switching = 0;
  const navigate = () => {
    if (!document.startViewTransition || still.matches) return show(true);
    const mine = ++switching;
    document.documentElement.classList.add("switching");
    document.startViewTransition(() => show(true)).finished.finally(() => {
      if (mine === switching) document.documentElement.classList.remove("switching");
    });
  };

  window.addEventListener("hashchange", navigate);
  // O navegador rola até a âncora depois de carregar; volta ao topo.
  window.addEventListener("load", () => window.scrollTo(0, 0));
  show(false);

  const hour = new Date().getHours();
  const greeting = byId("greeting");
  const hello = hour < 5 ? "Boa noite" : hour < 12 ? "Bom dia" : hour < 18 ? "Boa tarde" : "Boa noite";
  greeting.textContent = greeting.dataset.name ? `${hello}, ${greeting.dataset.name}.` : `${hello}.`;

  // Guarda o HTML como veio do servidor, para só trocar o que mudou.
  const live = ["quota", "recent-list", "history-list"];
  const served = Object.fromEntries(live.map((id) => [id, byId(id).innerHTML]));

  const enhance = () => {
    document.querySelectorAll("time").forEach((el) => {
      el.textContent = new Date(el.dateTime).toLocaleString("pt-BR", { dateStyle: "short", timeStyle: "short" });
    });
    // Sem favicon, ficam as iniciais.
    document.querySelectorAll(".tile img").forEach((img) => {
      const loaded = () => img.parentElement.classList.add("loaded");
      if (img.complete) return img.naturalWidth ? loaded() : img.remove();
      img.addEventListener("load", loaded);
      img.addEventListener("error", () => img.remove());
    });
  };

  const filter = () => {
    const term = byId("history-search").value.trim().toLowerCase();
    const entries = [...byId("history-list").querySelectorAll("article")];
    entries.forEach((entry) => {
      const content = `${entry.querySelector("h3").textContent} ${entry.querySelector(".text").textContent}`;
      entry.hidden = !content.toLowerCase().includes(term);
    });
    byId("history-list").hidden = entries.length > 0 && entries.every((entry) => entry.hidden);
    byId("no-match").hidden = !byId("history-list").hidden;
  };

  const apply = (page) => {
    live.forEach((id) => {
      const fresh = page.getElementById(id).innerHTML;
      if (fresh === served[id]) return;
      const open = [...byId(id).querySelectorAll("details[open]")].map((el) => el.closest("article").dataset.id);
      byId(id).innerHTML = served[id] = fresh;
      open.forEach((entry) => byId(id).querySelector(`[data-id="${entry}"] details`)?.setAttribute("open", ""));
    });
    enhance();
    filter();
  };

  // Lança erro se a resposta não for a página inicial (sessão vencida, servidor fora).
  const load = async (url, options) => {
    const response = await fetch(url, options);
    const page = new DOMParser().parseFromString(await response.text(), "text/html");
    if (!response.ok || !page.getElementById("history-list")) throw new Error("resposta inesperada");
    return page;
  };

  // Envia sem recarregar, para a leitura não parar.
  const send = async (form) => {
    const buttons = [...form.querySelectorAll("button")];
    buttons.forEach((button) => { button.disabled = true; });
    const error = byId("error");
    try {
      const page = await load(form.action, { method: "POST", body: new URLSearchParams(new FormData(form)) });
      apply(page);
      const message = page.getElementById("error");
      error.hidden = message.hidden;
      error.textContent = message.textContent;
      if (message.hidden && form.id === "narration-form") {
        form.reset();
        byId("status").textContent = "Salvo no histórico.";
      }
    } catch (_) {
      error.hidden = false;
      error.textContent = "Não consegui salvar. Recarregue a página; o texto continua no campo até lá.";
    } finally {
      buttons.forEach((button) => { button.disabled = false; });
    }
  };

  document.addEventListener("click", (event) => {
    const link = event.target.closest("a[data-focus]");
    if (link) focusNext = link.dataset.focus;
  });

  // Confirmação na própria página; Esc cancela e o foco volta ao botão.
  const dialog = byId("confirm");
  let asking = null;
  const ask = (form) => {
    asking = form;
    byId("confirm-text").textContent = form.dataset.confirm;
    byId("confirm-ok").textContent = form.querySelector("button").textContent.trim().split(" ")[0];
    dialog.returnValue = "";
    dialog.showModal();
  };
  dialog.addEventListener("close", () => {
    const form = asking;
    asking = null;
    if (!form || dialog.returnValue !== "ok") return;
    form.dataset.confirmed = "1";
    form.requestSubmit();
  });

  document.addEventListener("submit", (event) => {
    const form = event.target;
    if (form.dataset.confirm && !form.dataset.confirmed) {
      event.preventDefault();
      return ask(form);
    }
    delete form.dataset.confirmed;
    if (form.dataset.busy) {
      const button = form.querySelector("button");
      button.innerHTML = '<svg class="icon spin" aria-hidden="true"><use href="#i-loader-circle"/></svg>';
      button.append(form.dataset.busy);
      button.disabled = true;
    }
    if (form.hasAttribute("data-async")) {
      event.preventDefault();
      send(form);
    }
  });

  const listen = byId("listen-now");
  if (window.speechSynthesis) listen.hidden = false;
  listen.addEventListener("click", () => {
    const form = byId("narration-form");
    if (!form.reportValidity()) return;
    const text = form.elements.text.value.trim();
    if (!text) return;
    // Fala primeiro: o navegador só libera o áudio dentro do toque.
    window.arauto.speak(form.elements.title.value.trim() || text.split("\n")[0].slice(0, 60), text);
    send(form);
  });

  byId("history-search").addEventListener("input", filter);

  // Ao voltar para a aba, busca o que o Claude enviou nesse meio tempo.
  document.addEventListener("visibilitychange", () => {
    if (document.visibilityState !== "visible") return;
    load(location.pathname).then(apply).catch(() => {});
  });

  // Plano de fundo: aplica na hora e salva em seguida, sem recarregar.
  const appearance = byId("appearance");
  const wallStyle = byId("wall-style");
  const fields = appearance.elements;
  let pending = null;
  let pendingWall = null;
  let failed = null;

  // O fundo só muda depois de a imagem estar pronta; até lá vale o anterior.
  const layer = document.querySelector(".wallpaper");
  const portrait = matchMedia("(max-width: 720px) and (orientation: portrait)");
  const loading = new Map();
  let shown = document.body.dataset.wallpaper;
  let turn = 0;

  const chosenRadio = () => appearance.querySelector("[name=wallpaper]:checked");
  const radio = (id) => appearance.querySelector(`[name=wallpaper][value="${id}"]`);
  const source = ({ desktop, mobile }) => (portrait.matches ? mobile : desktop);

  // Baixa e decodifica; pedidos repetidos enquanto baixa usam o mesmo.
  const prepare = (url) => {
    if (!loading.has(url)) {
      const image = new Image();
      const ready = new Promise((resolve, reject) => {
        image.onload = () => (image.decode ? image.decode().then(resolve, resolve) : resolve());
        image.onerror = reject;
        image.src = url;
      }).finally(() => loading.delete(url));
      loading.set(url, ready);
    }
    return loading.get(url);
  };

  const paint = (input) => {
    const { desktop, mobile, desktopPosition, mobilePosition } = input.dataset;
    document.body.dataset.wallpaper = shown = input.value;
    document.body.toggleAttribute("data-photo", Boolean(desktop));
    wallStyle.textContent = desktop
      ? `.wallpaper { background-image: url("${desktop}"); background-position: ${desktopPosition}; }
         @media (max-width: 720px) and (orientation: portrait) { .wallpaper { background-image: url("${mobile}"); background-position: ${mobilePosition}; } }`
      : "";
  };

  // Segunda camada por cima da atual; quando fica opaca, vira o fundo.
  const crossfade = async (input) => {
    layer.replaceChildren();
    if (!still.matches && layer.animate) {
      const next = document.createElement("div");
      next.className = "wallpaper-next";
      next.style.backgroundImage = `url("${source(input.dataset)}")`;
      next.style.backgroundPosition = portrait.matches ? input.dataset.mobilePosition : input.dataset.desktopPosition;
      layer.append(next);
      document.body.toggleAttribute("data-photo", true);
      const mine = turn;
      await next.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 450, easing: "ease" }).finished.catch(() => {});
      if (mine !== turn) return;
    }
    paint(input);
    layer.replaceChildren();
  };

  const settle = () => {
    appearance.querySelectorAll("[data-loading]").forEach((el) => el.removeAttribute("data-loading"));
    byId("wall-error").hidden = true;
  };

  const change = async (input) => {
    if (input.value === (pendingWall || shown)) return;
    const mine = ++turn;
    failed = null;
    settle();
    layer.replaceChildren();
    if (!input.dataset.desktop) {
      pendingWall = null;
      return paint(input);
    }
    pendingWall = input.value;
    // O indicador espera um pouco para não piscar quando a imagem vem do cache.
    const spinner = setTimeout(() => input.closest(".choice").setAttribute("data-loading", ""), 150);
    try {
      await prepare(source(input.dataset));
    } catch (_) {
      clearTimeout(spinner);
      if (mine !== turn) return;
      settle();
      pendingWall = null;
      failed = input.value;
      if (radio(shown)) radio(shown).checked = true;
      byId("wall-error").hidden = false;
      return;
    }
    clearTimeout(spinner);
    if (mine !== turn) return;
    settle();
    await crossfade(input);
    if (mine !== turn) return;
    pendingWall = null;
    store();
  };

  const preview = () => {
    const chosen = chosenRadio();
    const body = document.body;
    if (chosen) change(chosen);
    body.style.setProperty("--dim", fields.dim.value / 100);
    body.style.setProperty("--blur", `${fields.blur.value}px`);
    body.style.setProperty("--opacity", fields.opacity.value / 100);
    body.dataset.glass = appearance.querySelector("[type=checkbox]").checked ? "on" : "off";
    appearance.querySelectorAll("[type=range]").forEach((range) => {
      range.closest("label").querySelector("output").textContent = `${range.value}${range.dataset.unit}`;
    });
    byId("low-opacity").hidden = Number(fields.opacity.value) >= 65;
  };

  const store = () => {
    clearTimeout(pending);
    pending = null;
    // Só se grava o fundo que já está na tela.
    const data = new URLSearchParams(new FormData(appearance));
    data.set("wallpaper", shown);
    fetch(appearance.action, { method: "POST", body: data, keepalive: true })
      .then((response) => { if (!response.ok) throw new Error(); })
      .catch(() => { byId("status").textContent = "Não consegui salvar o plano de fundo. Recarregue a página."; });
  };

  byId("save-appearance").hidden = true;
  appearance.addEventListener("input", () => {
    preview();
    clearTimeout(pending);
    pending = setTimeout(store, 400);
  });
  appearance.addEventListener("submit", (event) => {
    event.preventDefault();
    if (event.submitter?.name === "reset") {
      appearance.querySelectorAll("[type=range]").forEach((range) => { range.value = range.dataset.default; });
      appearance.querySelector("[type=checkbox]").checked = true;
      const standard = appearance.querySelector(`[name=wallpaper][value="${appearance.dataset.default}"]`);
      if (standard) standard.checked = true;
      preview();
    }
    store();
  });
  window.addEventListener("pagehide", () => { if (pending) store(); });

  byId("wall-retry").addEventListener("click", () => {
    const input = radio(failed);
    failed = null;
    if (!input) return;
    input.checked = true;
    change(input);
  });

  // Ponteiro ou foco parado na miniatura: já vai baixando.
  let hover = null;
  const anticipate = (event) => {
    clearTimeout(hover);
    const input = event.target.closest?.(".choice")?.querySelector("input[data-desktop]");
    if (!input || input.value === shown || navigator.connection?.saveData) return;
    hover = setTimeout(() => prepare(source(input.dataset)).catch(() => {}), 150);
  };
  appearance.addEventListener("pointerover", anticipate);
  appearance.addEventListener("focusin", anticipate);

  enhance();
})();
