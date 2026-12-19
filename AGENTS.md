# AGENTS.md

Instructions for anyone, person or AI agent, who changes a VisiCore repository. A repository's own `AGENTS.md`
adds to these.

## Pull requests

Write every pull request description from the
[organization pull request template](https://github.com/VisiCore/.github/blob/main/.github/pull_request_template.md),
or from the repository's own `.github/pull_request_template.md` when it has one. Fill in each section that applies
and delete the rest. GitHub fills in the template for a pull request opened in the browser. With `gh pr create`,
pass the finished text with `--body-file`.

Keep each pull request to one change, and write its text short and plain: what it does, why, and how it was tested.

## Review

One person develops and a different person reviews. Nobody approves or merges their own pull request.

## Repositories

- One repository per app or pack.
- Keep the README accurate in every pull request: when code changes what the README says, change the README too.
- A release version only goes up, and sits above any build already installed anywhere, including test builds.
- Cribl packs start from [vct-visicore-pack-template](https://github.com/VisiCore/vct-visicore-pack-template). Every
  Cribl app and pack README ends with the Author, Support, Contributing and License sections that template uses.

## CI

Keep CI simple: lint, build and test, plus [actionlint](https://github.com/rhysd/actionlint) for workflows. Use
GitHub's own actions at their major version tags (`actions/checkout@v7`). Fix what a linter reports instead of turning
the rule off. Cribl packs call the shared workflows in this repository instead of copying them.
