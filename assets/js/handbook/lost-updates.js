const schedules = {
  race: [["A", "read"], ["B", "read"], ["A", "write"], ["B", "write"]],
  lock: [["A", "read"], ["A", "write"], ["B", "read"], ["B", "write"]]
};

export function simulationAt(scenario, step) {
  const schedule = schedules[scenario];
  const snapshots = { A: null, B: null };
  let counter = 0;

  const events = schedule.slice(0, step).map(([thread, action]) => {
    if (action === "read") {
      snapshots[thread] = counter;
      return `Thread ${thread} reads ${counter}${scenario === "lock" ? " with the lock held" : ""}.`;
    }

    counter = snapshots[thread] + 1;
    return `Thread ${thread} writes ${counter}${scenario === "lock" ? " and releases the lock" : ""}.`;
  });

  return { counter, snapshots, events, finished: events.length === schedule.length };
}
