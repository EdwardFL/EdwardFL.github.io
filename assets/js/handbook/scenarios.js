export function setupScenarios(root) {
  const controls = root.querySelector("[data-scenario-controls]");
  const selector = root.querySelector("[data-scenario-select]");
  const previous = root.querySelector("[data-scenario-previous]");
  const next = root.querySelector("[data-scenario-next]");
  const status = root.querySelector("[data-scenario-announcement]");
  const panels = Array.from(root.querySelectorAll("[data-scenario-panel]"));

  function show(index, announce = true) {
    selector.selectedIndex = index;
    panels.forEach((panel, position) => {
      panel.hidden = position !== index;
    });
    previous.setAttribute("aria-disabled", String(index === 0));
    next.setAttribute("aria-disabled", String(index === panels.length - 1));
    if (announce) status.textContent = selector.options[index].text;
  }

  previous.addEventListener("click", () => {
    if (selector.selectedIndex > 0) show(selector.selectedIndex - 1);
  });
  next.addEventListener("click", () => {
    if (selector.selectedIndex < panels.length - 1) show(selector.selectedIndex + 1);
  });
  selector.addEventListener("change", () => show(selector.selectedIndex));

  show(0, false);
  controls.hidden = false;
}
