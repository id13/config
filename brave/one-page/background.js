import { applyCommit, applyTitle, commitKind, emptyStack, inherit } from "./stack.js";

const NEW_TAB_PAGES = new Set(["chrome://newtab/", "brave://newtab/"]);
const stackKey = (tabId) => `stack:${tabId}`;
const stacks = new Map();
const queues = new Map();

function serialize(tabId, task) {
  const next = (queues.get(tabId) ?? Promise.resolve()).then(task, task);
  queues.set(tabId, next);
  next.finally(() => {
    if (queues.get(tabId) === next) {
      queues.delete(tabId);
    }
  });
  return next;
}

async function readStack(tabId) {
  if (!stacks.has(tabId)) {
    const key = stackKey(tabId);
    const { [key]: stored } = await chrome.storage.session.get(key);
    stacks.set(tabId, stored ?? emptyStack());
  }
  return stacks.get(tabId);
}

function updateStack(tabId, update) {
  return serialize(tabId, async () => {
    const stack = await readStack(tabId);
    const next = update(stack);
    if (next !== stack) {
      stacks.set(tabId, next);
      await chrome.storage.session.set({ [stackKey(tabId)]: next });
    }
  });
}

function forgetStack(tabId) {
  return serialize(tabId, async () => {
    stacks.delete(tabId);
    await chrome.storage.session.remove(stackKey(tabId));
  });
}

function opensInForeground(tab) {
  const url = tab.pendingUrl || tab.url;
  return tab.active && url !== "" && !NEW_TAB_PAGES.has(url);
}

async function otherTabs(tab) {
  const window = await chrome.windows.get(tab.windowId, { populate: true }).catch(() => null);
  if (!window || window.type !== "normal") {
    return [];
  }
  return window.tabs.filter((t) => t.id !== tab.id);
}

async function placeNewTab(tab) {
  const others = await otherTabs(tab);
  if (others.length === 0) {
    return;
  }
  if (!opensInForeground(tab)) {
    await chrome.windows.create({ tabId: tab.id, focused: true });
    return;
  }
  const previous =
    others.find((t) => t.id === tab.openerTabId) ?? others.sort((a, b) => b.lastAccessed - a.lastAccessed)[0];
  const history = await serialize(previous.id, () => readStack(previous.id));
  chrome.tabs.remove(previous.id).catch(() => {});
  await updateStack(tab.id, (stack) => inherit(stack, history));
}

chrome.runtime.onInstalled.addListener(() => {
  chrome.sidePanel.setPanelBehavior({ openPanelOnActionClick: true });
});

chrome.commands.onCommand.addListener((command, tab) => {
  if (command === "toggle-sidebar" && tab) {
    chrome.sidePanel.open({ windowId: tab.windowId });
  }
});

chrome.tabs.onCreated.addListener((tab) => {
  placeNewTab(tab);
});

chrome.tabs.onAttached.addListener(async (tabId) => {
  const tab = await chrome.tabs.get(tabId).catch(() => null);
  if (tab && (await otherTabs(tab)).length > 0) {
    await chrome.windows.create({ tabId, focused: true });
  }
});

chrome.tabs.onRemoved.addListener((tabId) => {
  forgetStack(tabId);
});

chrome.tabs.onReplaced.addListener(async (addedTabId, removedTabId) => {
  const stack = await serialize(removedTabId, () => readStack(removedTabId));
  forgetStack(removedTabId);
  updateStack(addedTabId, () => stack);
});

chrome.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
  if (changeInfo.title !== undefined) {
    updateStack(tabId, (stack) => applyTitle(stack, tab));
  }
});

chrome.webNavigation.onCommitted.addListener((details) => {
  if (details.frameId !== 0 || details.documentLifecycle === "prerender") {
    return;
  }
  updateStack(details.tabId, (stack) => applyCommit(stack, { url: details.url, kind: commitKind(details) }));
});

for (const event of [chrome.webNavigation.onHistoryStateUpdated, chrome.webNavigation.onReferenceFragmentUpdated]) {
  event.addListener(async (details) => {
    if (details.frameId !== 0) {
      return;
    }
    const kind = details.transitionQualifiers.includes("forward_back") ? "traverse" : "push";
    updateStack(details.tabId, (stack) => applyCommit(stack, { url: details.url, kind }));
    const tab = await chrome.tabs.get(details.tabId).catch(() => null);
    if (tab) {
      updateStack(tab.id, (stack) => applyTitle(stack, tab));
    }
  });
}
