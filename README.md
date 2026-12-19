# .github

*Community health files and shared workflows for the [@VisiCore](https://github.com/VisiCore) organization*

For more information, please see the article on [creating a default community health file for your organization](https://help.github.com/en/articles/creating-a-default-community-health-file-for-your-organization).

Every pull request here runs [actionlint](https://github.com/rhysd/actionlint) on the workflows.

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
| `tofu_version` | OpenTofu version to install | string | `1.13.12` |
| `tflint_version` | TFLint version to install | string | `v0.66.0` |

### Cribl pack checks and release (`cribl-pack-checks.yml`, `cribl-pack-release.yml`)

`cribl-pack-checks.yml` lints a pack's YAML.

```yaml
name: Cribl pack checks
on:
  pull_request:
jobs:
  checks:
    uses: VisiCore/.github/.github/workflows/cribl-pack-checks.yml@main
```

`cribl-pack-release.yml` builds the `.crbl` and creates a GitHub release with it when the version in `package.json` has no release yet. The caller needs `contents: write`. The steps are in `scripts/cribl-pack-release.sh`.

```yaml
name: Cribl pack release
on:
  push:
    branches: [main]
jobs:
  release:
    permissions:
      contents: write
    uses: VisiCore/.github/.github/workflows/cribl-pack-release.yml@main
    with:
      dispensary: false
    secrets:
      PACKS_API_TOKEN: ${{ secrets.PACKS_API_TOKEN }}
      PACKS_API_TOKEN_STAGING: ${{ secrets.PACKS_API_TOKEN_STAGING }}
```

The Dispensary upload is off unless `dispensary: true`. It uses the organization's `DISPENSARY_ENDPOINT` variable and `PACKS_API_TOKEN` secret, or `DISPENSARY_ENDPOINT_STAGING` and `PACKS_API_TOKEN_STAGING` for a version with `-staging` in it.

