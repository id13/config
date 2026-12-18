import { collapse } from "./stack.js";

const list = document.getElementById("stack");
const empty = document.getElementById("empty");
const { id: windowId } = await chrome.windows.getCurrent();
let activeTabId = null;
let stack = null;

const stackKey = (tabId) => `stack:${tabId}`;

function hostOf(url) {
  try {
    const { protocol, host } = new URL(url);
    return host || protocol;
  } catch {
    return url;
  }
}

function faviconOf(url) {
  return chrome.runtime.getURL(`/_favicon/?pageUrl=${encodeURIComponent(url)}&size=32`);
}

async function jump(target) {
  const tabId = activeTabId;
  const entry = stack.entries[target];
  if (entry.carried) {
    await chrome.tabs.update(tabId, { url: entry.url });
    return;
  }
  const delta = target - stack.index;
  const viaPage = await chrome.scripting
    .executeScript({ target: { tabId }, func: (d) => history.go(d), args: [delta] })
    .then(() => true, () => false);
  if (viaPage) {
    return;
  }
  for (let step = 0; step < Math.abs(delta); step++) {
    await (delta < 0 ? chrome.tabs.goBack(tabId) : chrome.tabs.goForward(tabId));
  }
}

function render() {
  list.replaceChildren();
  const rows = stack ? collapse(stack).reverse() : [];
  empty.hidden = rows.length > 0;
  for (const { entry, target: i, current, forward } of rows) {
    const item = document.createElement("li");
    item.title = entry.url;
    item.classList.toggle("current", current);
    item.classList.toggle("forward", forward);

    const icon = Object.assign(document.createElement("img"), { src: faviconOf(entry.url), alt: "" });
    const title = Object.assign(document.createElement("span"), {
      className: "title",
      textContent: entry.title || entry.url,
    });
    const host = Object.assign(document.createElement("span"), { className: "host", textContent: hostOf(entry.url) });
    item.append(icon, title, host);

    item.addEventListener("click", (event) => {
      if (event.metaKey || event.ctrlKey) {
        chrome.windows.create({ url: entry.url, focused: true });
      } else if (i !== stack.index) {
        jump(i);
      }
    });
    item.addEventListener("auxclick", (event) => {
      if (event.button === 1) {
        chrome.windows.create({ url: entry.url, focused: true });
      }
    });
    list.append(item);
  }
}

async function load() {
  const [tab] = await chrome.tabs.query({ active: true, windowId });
  activeTabId = tab?.id ?? null;
  if (activeTabId === null) {
    stack = null;
  } else {
    const key = stackKey(activeTabId);
    ({ [key]: stack } = await chrome.storage.session.get(key));
  }
  render();
}

chrome.commands.onCommand.addListener((command, tab) => {
  if (command === "toggle-sidebar" && tab?.windowId === windowId) {
    window.close();
  }
});

chrome.tabs.onActivated.addListener((info) => {
  if (info.windowId === windowId) {
    load();
  }
});

chrome.tabs.onAttached.addListener((_tabId, info) => {
  if (info.newWindowId === windowId) {
    load();
  }
});

chrome.storage.session.onChanged.addListener((changes) => {
  const change = activeTabId === null ? undefined : changes[stackKey(activeTabId)];
  if (change) {
    stack = change.newValue;
    render();
  }
});

await load();
