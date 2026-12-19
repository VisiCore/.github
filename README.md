# .github

*Community health files and shared workflows for the [@VisiCore](https://github.com/VisiCore) organization*

For more information, please see the article on [creating a default community health file for your organization](https://help.github.com/en/articles/creating-a-default-community-health-file-for-your-organization).

---

## Organization Reusable Workflows

### OpenTofu CI (`opentofu.yml`)

A self-contained, minimal reusable workflow for validating, formatting, testing, and linting OpenTofu configurations across VisiCore infrastructure repositories.

#### Usage

In your repository (e.g. `.github/workflows/tofu-ci.yml`):

```yaml
name: OpenTofu CI

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  opentofu:
    uses: VisiCore/.github/.github/workflows/opentofu.yml@main
    with:
      run_test: true
      run_tflint: true
```

#### Inputs

| Input | Description | Type | Default |
| :--- | :--- | :--- | :--- |
| `working_directory` | Directory to execute OpenTofu commands in | string | `.` |
| `run_fmt` | Run `tofu fmt -check -recursive` | boolean | `true` |
| `run_validate` | Run `tofu validate -no-color` | boolean | `true` |
| `run_test` | Run `tofu test -no-color` | boolean | `true` |
| `run_tflint` | Run `tflint` if `.tflint.hcl` is present | boolean | `true` |
| `tofu_version` | OpenTofu version to install | string | `1.10.0` |
| `tflint_version` | TFLint version to install | string | `v0.55.0` |

### Cribl pack checks and release (`cribl-pack-checks.yml`, `cribl-pack-release.yml`)

Shared reusable workflows for validating Cribl Stream and Edge packs and releasing `.crbl` archives when the package version changes.

#### Usage

In your pack repository, add `.github/workflows/pr-checks.yml`:

```yaml
name: Cribl pack checks

on:
  pull_request:
  push:
    branches: [main]

jobs:
  checks:
    uses: VisiCore/.github/.github/workflows/cribl-pack-checks.yml@main
```

In your pack repository, add `.github/workflows/release.yml`:

```yaml
name: Cribl pack release

on:
  push:
    branches: [main]
    paths: [package.json]

jobs:
  release:
    if: github.repository != 'VisiCore/vct-visicore-pack-template'
    permissions:
      contents: write
    uses: VisiCore/.github/.github/workflows/cribl-pack-release.yml@main
    with:
      dispensary: false
    secrets:
      PACKS_API_TOKEN: ${{ secrets.PACKS_API_TOKEN }}
      PACKS_API_TOKEN_STAGING: ${{ secrets.PACKS_API_TOKEN_STAGING }}
```

Both workflows run the shared scripts in `scripts/cribl-pack/` from this repository's `main`. The release caller passes only the two Dispensary tokens. A tag with `-staging` becomes a prerelease and uploads to the staging Dispensary.

#### Inputs

`cribl-pack-checks.yml` takes no inputs. `cribl-pack-release.yml` takes one:

| Input | Description | Type | Default |
| :--- | :--- | :--- | :--- |
| `dispensary` | Upload the `.crbl` archive to the Cribl Packs Dispensary | boolean | `false` |

The Dispensary upload stays off unless a pack sets `dispensary: true` and its organization has `DISPENSARY_ENDPOINT` / `PACKS_API_TOKEN` and the `_STAGING` pair for `-staging` tags.
