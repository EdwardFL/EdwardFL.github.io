import assert from "node:assert/strict";
import test from "node:test";
import { simulationAt } from "../assets/js/handbook/lost-updates.js";
import { progressStore } from "../assets/js/handbook/progress.js";

test("the interleaved schedule loses exactly one update", () => {
  assert.deepEqual(simulationAt("race", 2).snapshots, { A: 0, B: 0 });
  assert.equal(simulationAt("race", 4).counter, 1);
  assert.equal(simulationAt("race", 4).finished, true);
});

test("the locked schedule takes a fresh snapshot after the first write", () => {
  assert.equal(simulationAt("lock", 2).finished, false);
  assert.deepEqual(simulationAt("lock", 3).snapshots, { A: 0, B: 1 });
  assert.equal(simulationAt("lock", 4).counter, 2);
  assert.deepEqual(simulationAt("lock", 0).events, []);
});

test("progress survives a fresh adapter and reset clears it", () => {
  const values = new Map();
  const storage = {
    getItem: key => values.get(key) ?? null,
    setItem: (key, value) => values.set(key, value),
    removeItem: key => values.delete(key)
  };
  const state = { completed: ["lost-updates"], lastVisited: "module-boundaries" };
  assert.equal(progressStore(storage).write(state), true);
  assert.deepEqual(progressStore(storage).read(), state);
  assert.equal(progressStore(storage).reset(), true);
  assert.deepEqual(progressStore(storage).read(), { completed: [], lastVisited: null });
});

test("malformed and unavailable progress storage degrade to an empty state", () => {
  const malformed = progressStore({ getItem: () => "{" });
  assert.deepEqual(malformed.read(), { completed: [], lastVisited: null });
  const partlyInvalid = progressStore({
    getItem: () => JSON.stringify({ completed: ["java", null, "java"], lastVisited: 3 })
  });
  assert.deepEqual(partlyInvalid.read(), { completed: ["java"], lastVisited: null });
  assert.deepEqual(progressStore(undefined).read(), { completed: [], lastVisited: null });
  assert.equal(progressStore(undefined).write({ completed: [] }), false);
  assert.equal(progressStore(undefined).reset(), false);
});
