# Roadmap

## Baseline and release controls

Establish the production build and record the resolved Ruby and Bundler platforms. Commit a verified lockfile once the supported toolchain resolves it. Confirm Pages source, environment protection and baseline public routes. Keep repository changes in review until explicitly authorized to merge or publish.

## First handbook release

Ship the 18-module catalog and the Java 25, lost-update and Spring module-boundary pilots. Include one rendered diagram, interactive simulation, explanatory quiz and browser-local learning progress. Acceptance requires working roadmap, module and lesson routes, search, legacy routes, keyboard operation, local persistence and readable no-JavaScript content. Smoke-test at 360, 768 and 1440 px in both themes and verify PWA cache updates.

Local verification on 2026-12-09 covered the locked Ruby 3.2 production build at root and a non-root base URL, HTMLProofer, generated catalog and search, four model tests and both JDK 25 labs. An Edge smoke test covered search, Mermaid, keyboard stepping, quiz feedback, saved progress, reset, both themes at three widths and the no-JavaScript fallback. GitHub Actions execution, repository environment protection and a service worker upgrade from the prior live release still need verification before publication.

## Priority learning path

Complete Java 25, concurrency, Spring Boot, migration, Kafka, Docker, Kubernetes and Jenkins. Each priority module needs reviewed core theory, a scenario quiz and a validated exercise. Extend simulations to thread scheduling, deadlocks, JVM reachability, Kafka partition assignment and consumer-group replay, and Pod lifecycle.

## Curriculum completion

Publish outcomes and substantive lessons for all 18 modules. Validate references, links, metadata and reproducible exercises. Review release-sensitive claims and record dates.

## Decisions

- 2026-12-09 — Keep Chirpy and GitHub Pages, use a static handbook with progressive enhancement, and teach migration with a fictional order-fulfillment example.
- 2026-12-09 — Remove automatic deployment from the proposed workflow. Pull requests and pushes validate. An explicitly authorized manual run from the default branch can deploy.
