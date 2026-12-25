# Keep GitHub CI Active

A GitHub Action that keeps your repositories active by pushing an empty commit
when the last commit is older than a configurable number of days.

Useful for repositories that must stay active — for example to keep scheduled
workflows alive or to avoid inactivity warnings. The keep-alive commit includes
`[skip ci]` by default, so it does not trigger other workflows.

## Usage

Add a workflow to the repository you want to keep active, for example
`.github/workflows/keep-alive.yml`:

```yaml
name: keep-alive

on:
  schedule:
    # Every day at 00:00 UTC
    - cron: '0 0 * * *'
  workflow_dispatch:

jobs:
  keep-alive:
    runs-on: ubuntu-latest
    permissions:
      contents: write
    steps:
      - name: Keep repository active
        uses: worm-holes/keep-gh-ci-active-action@main
        with:
          days: '58'
```

The action checks out the repository, compares the timestamp of the latest
commit with the current time, and pushes an empty commit if the difference
exceeds `days`. Nothing is pushed while the repository is still active.

## Inputs

| Name             | Required | Default                                        | Description                                                    |
| ---------------- | -------- | ---------------------------------------------- | -------------------------------------------------------------- |
| `days`           | No       | `58`                                           | Days of inactivity before a keep-alive commit is pushed.       |
| `branch`         | No       | Branch the workflow runs on                    | Branch the keep-alive commit is pushed to.                     |
| `commit-message` | No       | `chore: keep repo active [skip ci]`            | Commit message used for the keep-alive commit.                 |
| `git-user-name`  | No       | `github-actions[bot]`                          | Git user name used for the keep-alive commit.                  |
| `git-user-email` | No       | `41898282+github-actions[bot]@users.noreply.github.com` | Git user email used for the keep-alive commit.                 |
| `dry-run`        | No       | `false`                                        | If `true`, log what would be done without creating or pushing. |
| `token`          | No       | `${{ github.token }}`                          | GitHub token used to check out and push to the repository.     |

## Outputs

| Name     | Description                                                  |
| -------- | ------------------------------------------------------------ |
| `pushed` | `true` if a keep-alive commit was pushed, `false` otherwise. |

## Permissions

The workflow needs `contents: write` so the action can push the keep-alive
commit:

```yaml
permissions:
  contents: write
```

## How it works

1. The action checks out the target repository with full history.
2. It reads the timestamp of the latest commit and compares it with the
   current time.
3. If the repository is active (newer than `days`), it exits without changes.
4. Otherwise it configures the git identity and pushes an empty commit to
   `branch`.

## Development

You can run the script locally for testing. Inside any git repository:

```bash
INPUT_DAYS=58 INPUT_DRY_RUN=true ./keep-active.sh
```

To test the action itself, this repository ships a self-test workflow
(`.github/workflows/self-test.yml`) that runs the action via `uses: ./` in
dry-run mode on `workflow_dispatch` and on a daily schedule.

## Releases

`@main` always tracks the latest commit on the default branch. For more
stability you can pin a release tag or a commit SHA:

```yaml
uses: worm-holes/keep-gh-ci-active-action@main
```

## License

This project is licensed under the Apache License 2.0. See [LICENSE](LICENSE).
