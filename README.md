# Backend Engineering Handbook

A theory-first learning site for senior Java backend engineering, built with Jekyll and Chirpy. The homepage introduces the roadmap. The [Software Architecture track plan](docs/ARCHITECTURE_TRACK.md) describes the Atlas Commerce pilot and its follow-up lessons.

## Develop locally

Use Ruby 3.2 and Bundler, matching the workflow. Install the Gemfile dependencies and start Jekyll.

```sh
bundle install
bundle exec jekyll serve
```

## Verify

```sh
JEKYLL_ENV=production bundle exec jekyll build
bundle exec htmlproofer _site --disable-external=true
bundle exec ruby tools/check-handbook.rb _site
node --test tools/handbook.test.mjs
```

On Windows, use RubyInstaller with Devkit for native gems. HTMLProofer also needs libcurl available to Ruby. If automatic reload misses changes, run `bundle exec jekyll serve --force_polling`. PowerShell uses `$env:JEKYLL_ENV = 'production'` before the build.

Pull requests validate the static artifact on GitHub Actions. Publishing requires an authorized manual workflow run from the default branch.

Read [AGENTS.md](AGENTS.md) for contributor instructions and the [roadmap](docs/ROADMAP.md) for release scope. The inherited starter remains under the [MIT license](LICENSE).
