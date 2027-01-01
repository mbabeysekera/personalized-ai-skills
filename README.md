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

After changes are merged into `main`:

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

Neither manifest sets a `version`, so every new commit counts as an update.
