import { progressStore } from "./progress.js";
import { setupScenarios } from "./scenarios.js";

function setupProgress() {
  let storage;
  try {
    storage = window.localStorage;
  } catch {
    return;
  }

  const store = progressStore(storage);
  const lesson = document.querySelector("[data-handbook-lesson]");
  const progressPanel = document.querySelector("[data-handbook-progress]");
  const destinations = new Map(
    Array.from(document.querySelectorAll("[data-handbook-destination]"), link => [
      link.dataset.handbookDestination, link
    ])
  );

  function renderCatalog() {
    const { completed, lastVisited } = store.read();
    const matchingCount = completed.filter(id => destinations.has(id)).length;

    if (progressPanel) {
      progressPanel.hidden = false;
      progressPanel.querySelector("[data-handbook-count]").textContent =
        `${matchingCount} of ${destinations.size} published lessons complete`;
      const resume = document.querySelector("[data-handbook-resume]");
      const destination = destinations.get(lastVisited);
      resume.hidden = !destination;
      if (destination) {
        resume.href = destination.href;
        resume.textContent = `Resume: ${destination.textContent.trim()}`;
      }
    }

    for (const marker of document.querySelectorAll("[data-handbook-status]")) {
      marker.hidden = !completed.includes(marker.dataset.handbookStatus);
    }
  }

  if (lesson) {
    const id = lesson.dataset.handbookLesson;
    const complete = lesson.querySelector("[data-handbook-complete]");
    const updateButton = () => {
      const completed = store.read().completed.includes(id);
      complete.setAttribute("aria-pressed", String(completed));
    };

    if (store.write({ ...store.read(), lastVisited: id })) {
      complete.hidden = false;
      updateButton();
      complete.addEventListener("click", () => {
        const current = store.read();
        const completed = new Set(current.completed);
        if (!completed.delete(id)) completed.add(id);
        if (store.write({ completed: [...completed], lastVisited: id })) updateButton();
      });
      window.addEventListener("storage", updateButton);
    }
  }

  progressPanel?.querySelector("[data-handbook-reset]").addEventListener("click", () => {
    if (window.confirm("Clear all handbook progress in this browser?") && store.reset()) {
      renderCatalog();
    }
  });

  renderCatalog();
  window.addEventListener("storage", renderCatalog);
}

async function setupSimulation(root) {
  const { simulationAt } = await import("./lost-updates.js");
  const scenario = root.querySelector("[data-scenario]");
  const step = root.querySelector("[data-step]");
  const log = root.querySelector("[data-simulation-log]");
  const stateLabel = root.querySelector("[data-simulation-state]");
  const feedback = root.querySelector("[data-simulation-feedback]");
  let index = 0;

  function render() {
    const state = simulationAt(scenario.value, index);
    const { A, B } = state.snapshots;
    stateLabel.textContent = `Counter: ${state.counter}. Thread A snapshot: ${A ?? "none"}. Thread B snapshot: ${B ?? "none"}.`;
    feedback.textContent = state.finished
      ? `${state.events.at(-1)} Final counter: ${state.counter}.`
      : state.events.at(-1) ?? "Ready. The counter starts at zero.";
    log.replaceChildren(...state.events.map(event => {
      const entry = document.createElement("li");
      entry.textContent = event;
      return entry;
    }));
    step.setAttribute("aria-disabled", String(state.finished));
  }

  function reset() {
    index = 0;
    render();
  }

  step.addEventListener("click", () => {
    if (step.getAttribute("aria-disabled") === "true") return;
    index += 1;
    render();
  });
  scenario.addEventListener("change", reset);
  root.querySelector("[data-reset]").addEventListener("click", reset);
  render();
  root.hidden = false;
}

setupProgress();
for (const activity of document.querySelectorAll("[data-handbook-scenarios]")) {
  setupScenarios(activity);
}
for (const simulator of document.querySelectorAll("[data-handbook-simulator]")) {
  setupSimulation(simulator).catch(error => console.error("Could not load handbook simulation.", error));
}
