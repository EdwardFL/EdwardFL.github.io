# Architecture

## Build and routes

Jekyll renders Markdown and Liquid to static HTML. GitHub Actions builds and checks the artifact. The approved manual Pages job uploads and deploys it. Jenkins is a curriculum topic. GitHub Pages continues to host the website.

- `_tabs/learn.md` is the catalog at `/learn/`.
- `_modules/<slug>.md` renders at `/learn/<slug>/`.
- `_lessons/<module>/<slug>.md` renders at `/learn/<module>/<slug>/`.
- Chirpy owns the existing homepage, `/posts/`, archive, tag, category and RSS routes.
- `_data/handbook.yml` defines catalog order and priority. A missing module document means its catalog entry is planned.
- `_includes/handbook/` contains shared Liquid UI. Lessons use the stock page layout to preserve Chirpy behavior.
- `assets/js/data/search.json` retains Chirpy's post entries and adds handbook entries in the same schema.
- `assets/js/handbook/` contains native ES modules. `assets/css/jekyll-theme-chirpy.scss` imports the theme and scopes education styles to handbook sections.
- Build-only documents, tools and examples are excluded from site output.

## Content and components

Stable IDs identify modules, lessons and components. Lesson front matter carries module, order, summary, concepts, prerequisites, objectives, reviewed date and target versions. Catalog, prerequisite and next lesson links use generated URLs through `relative_url`.

Mermaid runs through Chirpy per page. Supply a textual explanation and keep source close to the lesson. Simulations use deterministic state transitions, keyboard-accessible controls and a readable event log. Quizzes use native disclosures with explanations and work without JavaScript.

## Progress and compatibility

Progress uses `handbook.progress.v1` in localStorage. Store completed lesson IDs and the last visited lesson ID. Validate stored shape and resolve it against current HTML before use. Denied storage leaves reading and simulation usable. Reset requires confirmation. No learner data leaves the browser.

## Verification and releases

Check production HTML, internal links, curriculum schema, generated search entries and native JavaScript models. Exercise the browser in light and dark themes, narrow/wide layouts, keyboard-only and no-JavaScript modes. Test PWA upgrade behavior before publishing. Preserve the previous deployment SHA so an explicitly approved rollback can restore its source and redeploy. Verify GitHub environment protection and default branch before first publication.
