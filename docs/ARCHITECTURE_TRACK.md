# Software Architecture learning track

## Repository baseline

The merged pilot uses Jekyll collections for modules and lessons, Chirpy for navigation, search and theme controls, and GitHub Actions for build validation and manual Pages deployment. The root route still used Chirpy's post feed. Learn was a separate tab and the only blog post was a Linux test page. Search already supports collections, and the previous lesson added a quiz include, simulator and browser-local progress. These make the track an extension of the existing site.

## Structure

The [curriculum catalog](../_data/handbook.yml) owns module IDs and homepage lesson selection. The [architecture index](../_data/architecture_track.yml) owns the ordered 12 topics, their outcomes and links to published lesson IDs. Add other tracks as module pages with their own ordered data and lessons in the existing collection. Keep lesson IDs stable for progress, prerequisites and search. Design for publishing one completed lesson at a time.

The first iteration replaces the root feed with an English Senior Java roadmap landing page. Sidebar navigation centers on Home, Learn and About. Legacy listing URLs still resolve and the old Linux test URL leads readers to the relevant curriculum entry.

## Shared learning components

Scenario data holds named stages, directed paths and operational notes. The shared diagram renderer works with static figures and interactive sequences. Select or step through the same semantic HTML using keyboard-accessible native controls. All scenarios remain readable without JavaScript. Reuse the disclosure quiz for option-level explanations and Mermaid for compact sequence diagrams. Existing local progress and search include the pilot automatically.

## Atlas Commerce scenario

Atlas Commerce is fictional. Its four capabilities are Order Processing, Inventory Management, ERP Integration and Customer Notifications. Orders own order acceptance, Inventory owns stock reservations, ERP Integration owns external mapping and reconciliation, and Notifications owns delivery attempts. The pilot explores extracting Notifications while preserving the other capabilities in the monolith. Later lessons should add complexity only when it serves their learning objective.

## Implementation roadmap

1. **Pilot.** Ship the homepage, an ordered track page, and one comprehensive theory-first introduction. Verify root and subpath builds, legacy links, search, progress, keyboard interactions, mobile layouts and no-JavaScript reading.
2. **Boundaries.** Develop dedicated lessons on the monolith, modular monolith, microservices, coupling, cohesion and Domain-Driven Design. Show contracts and shared data risks using the same Atlas capabilities.
3. **Distributed behavior.** Expand communication, local commits, distributed transactions, scalability, resilience and integration patterns. Walk through failure evidence, replay and recovery.
4. **Migration decisions.** Add a full coexistence and rollback lesson and a senior decision exercise. Use measurable outcomes, explicit owners and trade-offs, with no lab as a prerequisite.

Add new technology claims only after checking the relevant primary documentation. Keep implementation and publishing approval separate.
