# .github

*Community health files and shared workflows for the [@VisiCore](https://github.com/VisiCore) organization*

GitHub uses these files in every VisiCore repository that does not have its own:

| File | Purpose |
| :--- | :--- |
| [`SUPPORT.md`](SUPPORT.md) | How to get help |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to contribute |
| [Issue templates](.github/ISSUE_TEMPLATE) | Bug report and feature request |
| [Pull request template](.github/pull_request_template.md) | What every pull request describes |
| [`profile/README.md`](profile/README.md) | The organization's profile page |

For more information, please see the article on
[creating a default community health file for your organization](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file).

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
