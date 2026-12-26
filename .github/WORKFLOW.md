# Dependency updates

Dependency updates are merged automatically if the tests pass.

| What                                               | Updated by                                             | When                 | Waits for                | Reaches `main` through       |
| -------------------------------------------------- | ------------------------------------------------------ | -------------------- | ------------------------ | ---------------------------- |
| GitHub Actions in `.github/workflows`              | [Renovate](../renovate.json)                           | Daily, 0:00-0:59 JST | 7 days after publication | Pull request, automerged     |
| `flake.lock`, and `ZOLA_VERSION` in `netlify.toml` | [`flake-update` workflow](workflows/flake-update.yaml) | Wednesday, 12:00 JST | Nothing                  | Direct push, no pull request |

## Updates of GitHub Actions

1. Renovate opens a pull request for an update.
2. The [`test` workflow](workflows/test.yaml) runs.
3. The pull request is merged if `check` passes. This includes major updates.

Renovate also pins the actions to commit hashes. Those pull requests are merged without the 7 day wait, because they do not change the version.

If `check` fails, the pull request stays open and has to be handled by hand.

## Updates of `flake.lock` and `ZOLA_VERSION`

`flake.lock` decides the Zola version used in CI and in the development shell, `ZOLA_VERSION` the one used by Netlify. They are updated together, so that both build with the same version.

1. The `flake-update` workflow runs `nix flake update` and sets `ZOLA_VERSION` to the Zola version it provides. If nothing changes, it stops here.
2. It pushes the update to the branch `flake-update` and runs the `test` workflow there.
3. If `check` and `lefthook` pass, it reports the result as a commit status, pushes the commit to `main` and deletes the branch.

If it fails, `main` stays as it is and the next run tries again. To update at once, run the `flake-update` workflow by hand on `main`.

## What is tested

| Job              | Runs                                                  | Required |
| ---------------- | ----------------------------------------------------- | -------- |
| `check`          | `zola check --skip-external-links`, then `zola build` | Yes      |
| `lefthook`       | The [Git hooks](#git-hooks)                           | No       |
| `external-links` | `zola check`                                          | No       |

`lefthook` is not required by the ruleset, so it does not stop the automerge of Renovate. The updates of `flake.lock` and `ZOLA_VERSION` do wait for it.

`external-links` is not required, because external sites can fail for reasons unrelated to the update. The tests do not check how the site looks.

## Git hooks

[lefthook](https://github.com/evilmartians/lefthook) runs these commands before every commit. They are defined in [`lefthook.yml`](../lefthook.yml).

| Hook       | Runs                               |
| ---------- | ---------------------------------- |
| `check`    | `zola check --skip-external-links` |
| `build`    | `zola build`                       |
| `gitleaks` | `gitleaks protect --staged`        |

Entering the Nix dev shell (`nix develop` or direnv) in the root of the repository installs the hooks. Commit from there, because it also provides the tools.

Hooks can be skipped, and commits made on GitHub or by Renovate do not run them. So the [`lefthook` workflow](workflows/lefthook.yaml) runs them again on all files, fails if they change a file, and scans the whole history with gitleaks. It is called by the `test` workflow as the job `lefthook`.

## Setup

**Ruleset `protect-main`.** Requires `check` from GitHub Actions, and forbids force pushes and deletion. Repository admins can bypass it. Renaming the job `check` breaks the updates until the ruleset and the `flake-update` workflow are changed too.

**Auto-merge.** "Allow auto-merge" is enabled in the repository settings.

**Secrets.** None are needed. The `flake-update` workflow uses the token which GitHub provides to it.
