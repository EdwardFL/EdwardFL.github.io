const key = "handbook.progress.v1";

function emptyProgress() {
  return { completed: [], lastVisited: null };
}

export function progressStore(storage) {
  return {
    read() {
      try {
        const saved = JSON.parse(storage.getItem(key));
        if (!saved || typeof saved !== "object" || !Array.isArray(saved.completed)) {
          return emptyProgress();
        }

        return {
          completed: [...new Set(saved.completed.filter(id => typeof id === "string"))],
          lastVisited: typeof saved.lastVisited === "string" ? saved.lastVisited : null
        };
      } catch {
        return emptyProgress();
      }
    },
    write(progress) {
      try {
        storage.setItem(key, JSON.stringify(progress));
        return true;
      } catch {
        return false;
      }
    },
    reset() {
      try {
        storage.removeItem(key);
        return true;
      } catch {
        return false;
      }
    }
  };
}
