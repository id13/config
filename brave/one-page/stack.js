export const MAX_ENTRIES = 200;

export function emptyStack() {
  return { entries: [], index: -1 };
}

function findNearest(stack, url) {
  for (let distance = 1; distance < stack.entries.length; distance++) {
    for (const candidate of [stack.index - distance, stack.index + distance]) {
      const entry = stack.entries[candidate];
      if (entry && !entry.carried && entry.url === url) {
        return candidate;
      }
    }
  }
  return null;
}

function push(stack, url) {
  const entries = [...stack.entries.slice(0, stack.index + 1), { url, title: "" }];
  const dropped = Math.max(0, entries.length - MAX_ENTRIES);
  return { entries: entries.slice(dropped), index: entries.length - 1 - dropped };
}

export function applyCommit(stack, { url, kind }) {
  const current = stack.entries[stack.index];
  switch (kind) {
    case "reload":
      return current?.url === url ? stack : push(stack, url);
    case "replace":
      if (!current) {
        return push(stack, url);
      }
      return {
        entries: stack.entries.map((e, i) => (i === stack.index ? { url, title: "" } : e)),
        index: stack.index,
      };
    case "traverse": {
      if (current?.url === url) {
        return stack;
      }
      const target = findNearest(stack, url);
      return target === null ? push(stack, url) : { entries: stack.entries, index: target };
    }
    case "push":
      return current?.url === url ? stack : push(stack, url);
  }
}

export function applyTitle(stack, { url, title }) {
  const current = stack.entries[stack.index];
  if (!current || current.url !== url || !title || current.title === title) {
    return stack;
  }
  return { entries: stack.entries.map((e, i) => (i === stack.index ? { ...e, title } : e)), index: stack.index };
}

export function inherit(stack, from) {
  const carried = from.entries.slice(0, from.index + 1).map((e) => ({ ...e, carried: true }));
  const entries = [...carried, ...stack.entries];
  const dropped = Math.max(0, entries.length - MAX_ENTRIES);
  return { entries: entries.slice(dropped), index: carried.length + stack.index - dropped };
}

export function commitKind({ transitionType, transitionQualifiers }) {
  if (transitionQualifiers.includes("forward_back")) {
    return "traverse";
  }
  if (transitionQualifiers.includes("client_redirect")) {
    return "replace";
  }
  if (transitionType === "reload") {
    return "reload";
  }
  return "push";
}

function pageKey(url) {
  const parsed = URL.parse(url);
  if (!parsed) {
    return url;
  }
  parsed.search = "";
  parsed.hash = "";
  return parsed.href;
}

export function collapse(stack) {
  const groups = [];
  stack.entries.forEach((entry, i) => {
    const last = groups.at(-1);
    const key = pageKey(entry.url);
    if (last && (last.key === key || (entry.title && last.title === entry.title))) {
      last.indexes.push(i);
      last.key = key;
      last.title = entry.title || last.title;
    } else {
      groups.push({ key, title: entry.title, indexes: [i] });
    }
  });
  return groups.map(({ indexes }) => {
    const current = indexes.includes(stack.index);
    const target = current ? stack.index : indexes.at(-1);
    const entry = stack.entries[target];
    const title = entry.title || indexes.map((i) => stack.entries[i].title).findLast(Boolean) || "";
    return { entry: { ...entry, title }, target, current, forward: target > stack.index };
  });
}
