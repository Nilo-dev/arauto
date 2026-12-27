(() => {
  const byId = (id) => document.getElementById(id);
  const pages = [...document.querySelectorAll(".page")];
  const links = [...document.querySelectorAll("a[data-nav]")];
  let focusNext = null;

  const system = matchMedia("(prefers-reduced-motion: reduce)");
  // Vale o que o sistema pede ou o que foi marcado em Acessibilidade.
  const calm = () => system.matches || document.documentElement.dataset.motion === "reduce";

  document.querySelectorAll("[data-pref]").forEach((input) => {
    const { pref, value } = input.dataset;
    input.checked = document.documentElement.dataset[pref] === value;
    input.addEventListener("change", () => {
      if (input.checked) document.documentElement.dataset[pref] = value;
      else delete document.documentElement.dataset[pref];
      try { localStorage.setItem(pref, input.checked ? value : ""); } catch (_) {}
    });
  });

  // Ajustes tem endereço por categoria: #ajustes/aparencia.
  const settingsPage = byId("ajustes");
  const showCategory = (category) => {
    const current = category || "geral";
    settingsPage.toggleAttribute("data-open", Boolean(category));
    settingsPage.querySelectorAll(".panel").forEach((panel) => panel.classList.toggle("current", panel.dataset.category === current));
    settingsPage.querySelectorAll(".categories a").forEach((link) => {
      if (link.hash === `#ajustes/${current}`) link.setAttribute("aria-current", "page");
      else link.removeAttribute("aria-current");
    });
  };

  const show = (moveFocus) => {
    const [id, category] = location.hash.slice(1).split("/");
    showCategory(id === "ajustes" ? category : undefined);
    const current = pages.find((page) => page.id === id) || pages[0];
    pages.forEach((page) => page.classList.toggle("current", page === current));
    links.forEach((link) => {
      if (link.hash === `#${current.id}`) link.setAttribute("aria-current", "page");
      else link.removeAttribute("aria-current");
    });
    window.scrollTo(0, 0);
    if (!moveFocus) return;
    const heading = (current === settingsPage && category && current.querySelector(".panel.current h2")) || current.querySelector("h1");
    const target = (focusNext && byId(focusNext)) || heading;
    focusNext = null;
    if (target.matches("h2")) target.tabIndex = -1;
    target.focus({ preventScroll: /^H[12]$/.test(target.tagName) });
  };

  // As áreas são um só documento: a narração segue durante a transição.
  let switching = 0;
  const navigate = () => {
    if (!document.startViewTransition || calm()) return show(true);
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

  const greeting = byId("greeting");
  const greet = () => {
    const hour = new Date().getHours();
    const hello = hour < 5 ? "Boa noite" : hour < 12 ? "Bom dia" : hour < 18 ? "Boa tarde" : "Boa noite";
    greeting.textContent = greeting.dataset.name ? `${hello}, ${greeting.dataset.name}.` : `${hello}.`;
  };
  greet();

  // Avisos curtos. Erro fica até ser fechado; os outros saem sozinhos.
  const ICONS = { success: "circle-check", info: "info", warning: "triangle-alert", error: "circle-alert" };
  const icon = (name, extra = "") => `<svg class="icon${extra}" aria-hidden="true"><use href="#i-${name}"/></svg>`;
  const toast = (type, message, action) => {
    const box = byId("toasts");
    const item = document.createElement("div");
    item.className = "toast";
    item.dataset.type = type;
    item.setAttribute("role", type === "error" ? "alert" : "status");
    item.innerHTML = icon(ICONS[type]);
    const text = document.createElement("span");
    text.textContent = message;
    item.append(text);
    if (action) {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = action.label;
      button.addEventListener("click", () => { item.remove(); action.run(); });
      item.append(button);
    }
    const close = document.createElement("button");
    close.type = "button";
    close.className = "close";
    close.setAttribute("aria-label", "Fechar aviso");
    close.innerHTML = icon("x");
    close.addEventListener("click", () => item.remove());
    item.append(close);
    box.append(item);
    // No máximo três; os erros são os últimos a sair.
    while (box.children.length > 3) (box.querySelector(".toast:not([data-type=error])") || box.firstElementChild).remove();
    if (type !== "error" && !action) setTimeout(() => item.remove(), 5000);
  };
  window.arauto = Object.assign(window.arauto || {}, { toast });

  // Guarda o HTML como veio do servidor, para só trocar o que mudou.
  const live = ["quota", "shortcuts", "recent-list", "history-list", "integrations", "links-card"];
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

  const meters = () => [...byId("quota").querySelectorAll("progress")];

  const apply = (page) => {
    const before = Object.fromEntries(meters().map((bar) => [bar.getAttribute("aria-label"), bar.value]));
    live.forEach((id) => {
      const fresh = page.getElementById(id).innerHTML;
      if (fresh === served[id]) return;
      const open = [...byId(id).querySelectorAll("details[open]")].map((el) => el.closest("[data-id]")?.dataset.id);
      byId(id).innerHTML = served[id] = fresh;
      open.filter(Boolean).forEach((key) => {
        const host = byId(id).querySelector(`[data-id="${key}"]`);
        (host?.matches("details") ? host : host?.querySelector("details"))?.setAttribute("open", "");
      });
    });
    // As barras saem do valor antigo e vão até o novo.
    meters().forEach((bar) => {
      const old = before[bar.getAttribute("aria-label")];
      const value = bar.value;
      if (old === undefined || old === value) return;
      bar.value = old;
      requestAnimationFrame(() => requestAnimationFrame(() => { bar.value = value; }));
    });
    document.documentElement.dataset.theme = page.documentElement.dataset.theme;
    greeting.dataset.name = page.getElementById("greeting").dataset.name;
    greet();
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

  // Só o botão usado mostra o indicador, e só se a resposta demorar.
  const busy = (form, button) => {
    const buttons = [...form.querySelectorAll("button")];
    const label = button?.innerHTML;
    buttons.forEach((each) => { each.disabled = true; });
    const timer = setTimeout(() => {
      if (!button) return;
      button.innerHTML = icon("loader-circle", " spin");
      button.append(form.dataset.busy || "Salvando…");
    }, 150);
    return () => {
      clearTimeout(timer);
      buttons.forEach((each) => { each.disabled = false; });
      if (button) button.innerHTML = label;
    };
  };

  // O erro fica junto do formulário, que pode ter sido redesenhado.
  const complain = (action, message) => {
    const form = document.querySelector(`form[action="${action}"]`);
    if (!form) return toast("error", message);
    const note = document.createElement("p");
    note.className = "error form-error";
    note.setAttribute("role", "alert");
    note.textContent = message;
    if (action === "usage/refresh") {
      const again = document.createElement("button");
      again.textContent = "Tentar de novo";
      note.append(" ", again);
    }
    form.append(note);
  };

  // Envia sem recarregar, para a leitura não parar.
  const send = async (form, button = form.querySelector("button:not([type=button])")) => {
    if (form.dataset.sending) return;
    form.dataset.sending = "1";
    const action = form.getAttribute("action");
    const body = new URLSearchParams(new FormData(form));
    form.querySelectorAll(".form-error").forEach((note) => note.remove());
    const done = busy(form, button);
    let page;
    try {
      page = await load(form.action, { method: "POST", body });
    } catch (error) {
      done();
      delete form.dataset.sending;
      const offline = error instanceof TypeError;
      return toast("error", offline ? "Sem conexão com o Arauto. Nada foi salvo." : "Não consegui salvar. Recarregue a página.",
        { label: "Tentar de novo", run: () => { form.dataset.confirmed = "1"; form.requestSubmit(); } });
    }
    done();
    delete form.dataset.sending;
    apply(page);
    const message = page.getElementById("error");
    if (!message.hidden) return complain(action, message.textContent);
    if (action === "narrations" || action === "links") form.reset();
    if (action === "usage/refresh") {
      const read = byId("quota").querySelector("form small");
      read?.setAttribute("data-fresh", "");
      read?.prepend("atualizado agora · ");
    }
    if (form.dataset.done) toast("success", form.dataset.done);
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
    if (form.hasAttribute("data-async")) {
      event.preventDefault();
      send(form, event.submitter || undefined);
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
    if (!calm() && layer.animate) {
      const next = document.createElement("div");
      next.className = "wallpaper-next";
      next.style.backgroundImage = `url("${source(input.dataset)}")`;
      next.style.backgroundPosition = portrait.matches ? input.dataset.mobilePosition : input.dataset.desktopPosition;
      layer.append(next);
      document.body.toggleAttribute("data-photo", true);
      const mine = turn;
      await next.animate([{ opacity: 0 }, { opacity: 1 }], { duration: parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--motion-wallpaper")) || 450, easing: "ease" }).finished.catch(() => {});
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
      .catch(() => { toast("error", "Não consegui salvar o plano de fundo.", { label: "Tentar de novo", run: store }); });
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
