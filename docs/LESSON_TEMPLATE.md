# Lesson template

```yaml
---
title: A measurable lesson topic
lesson_id: stable-lesson-id
module: module-slug
order: 10
summary: Explain the concept and when to apply it.
concepts: [concept]
prerequisites: []
objectives:
  - Explain the invariant and predict the outcome of an example.
reviewed_on: 2026-12-09
versions: [Java 25]
---
```

Include the shared `handbook/lesson-start.html` and `handbook/lesson-end.html` around the lesson body.

1. Motivate the problem and show the objectives.
2. Explain the mental model, invariant and terms.
3. Walk through a diagram or small example and describe its limits.
4. Explain failure modes and trade-offs.
5. Ask for a prediction, then provide explained feedback.
6. Include a practical exercise with prerequisites, commands, expected output and cleanup.
7. Summarize and link to versioned official sources.

Enable `mermaid: true` only when needed. Register simulation and quiz IDs through the shared includes and document their assumptions.
