# personalized-ai-skills
AI skills used for personal projects

## Skills

| Skill | What it does |
|---|---|
| [git-ops](skills/git-ops/SKILL.md) | Branch, commit, push, pull request, cleanup, and a status report across all projects |

Each skill lives in `skills/<name>/` with a `SKILL.md` and any scripts it needs.

This repository is a Claude Code plugin named `personal`, and also the
marketplace it is installed from.

## Install

Once on each machine:

```bash
claude plugin marketplace add mbabeysekera/personalized-ai-skills
claude plugin install personal@personalized-ai-skills
```

Skills are then available in new sessions, as `/personal:<skill>` or by asking in
plain words. Do not also copy them into `~/.claude/skills`, or each skill will be
there twice.

Set the `PROJECTS_ROOT` environment variable to your projects folder so
`git-ops` knows where to look for the status report.

## Update

After a new version is [released](#releases):

```bash
claude plugin marketplace update personalized-ai-skills
claude plugin update personal@personalized-ai-skills
```

To update automatically, run `/plugin` in Claude Code, open **Marketplaces** and
turn on auto-update for `personalized-ai-skills`.

## Change or add a skill

1. Edit or add `skills/<name>/` on a branch.
2. Try it before merging, from the repository folder:
   ```bash
   claude --plugin-dir .
   ```
3. Check the manifests with `claude plugin validate .`
4. Open a pull request and merge it.

## Releases

Versions follow [semantic versioning](https://semver.org/) and are managed by
[release-please](https://github.com/googleapis/release-please). Installed copies
update only when the `version` in `.claude-plugin/plugin.json` changes.

Releases are automatic. Merge work into `main` with Conventional Commits
messages and the workflow does the rest:

1. release-please opens a release pull request that bumps the version and
   updates `CHANGELOG.md`.
2. The workflow squash-merges it.
3. release-please tags the commit (`vX.Y.Z`) and publishes a GitHub release.

Merging into `main` is therefore the decision to release. Pull `main` before
starting new work, as each release adds a commit to it.

| Commit | Release |
|---|---|
| `fix:` | patch |
| `feat:` | minor |
| `feat!:` or a `BREAKING CHANGE:` footer | major |

Skills are Markdown, but a change to how a skill behaves is a `feat` or a `fix`.
Use `docs` only for text such as this README, as it does not start a release.

Do not edit the version, the changelog or the tags by hand, and do not add a
`version` to `marketplace.json`.

The workflow needs **Settings → Actions → General → Allow GitHub Actions to
create and approve pull requests** turned on.
