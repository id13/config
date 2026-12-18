const SAME_WINDOW_TARGETS = new Set(["", "_self", "_top", "_parent"]);

function linkOf(event) {
  for (const node of event.composedPath()) {
    if (node instanceof HTMLAnchorElement || node instanceof HTMLAreaElement) {
      return node;
    }
  }
  return null;
}

window.addEventListener("click", (event) => {
  if (event.defaultPrevented || event.button !== 0) {
    return;
  }
  if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) {
    return;
  }
  const link = linkOf(event);
  if (!link || link.hasAttribute("download") || SAME_WINDOW_TARGETS.has(link.target.toLowerCase())) {
    return;
  }
  const url = new URL(link.href, document.baseURI);
  if (url.protocol !== "http:" && url.protocol !== "https:") {
    return;
  }
  event.preventDefault();
  location.assign(url.href);
});
