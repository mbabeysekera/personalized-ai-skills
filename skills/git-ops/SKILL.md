---
name: git-ops
description: Git housekeeping for personal projects - starting a feature branch, committing, pushing, opening a pull or merge request, cleaning up after a merge, setting up a new repository, and reporting the state of many repositories at once. Use this skill whenever the user asks to commit, branch, push, raise a PR/MR, tidy branches, "save my work", start a new project, or asks what is unfinished, unpushed or stale across their projects, even if they never say "git". Not for GitOps deployment tooling such as Argo CD or Flux.
---

# Git ops for personal projects

These are solo projects spread over several repositories, hosts and machines
(Windows and Linux). The two things that go wrong are work that gets forgotten
(uncommitted or never pushed) and mistakes that are hard to take back (wrong
author, a leaked secret, a lost branch). The workflow below is aimed at both.

## Look before acting

Start each task with `git status`, the current branch, `git remote -v` and
`git log --oneline -10`. This shows what is really there, including changes the
user did not mention.

Commit messages always follow Conventional Commits (below). It is the user's
preference, so use it even where older history does not. The exception is a
repository shared with others whose `CONTRIBUTING.md` or commit checks require
another style: say so and follow theirs.

The other conventions here are defaults. If a repository clearly does something
else, such as its own branch names, follow the repository.

## How far to go

Do the step the user asked for. "Commit this" does not include pushing, and
"push this" does not include opening or merging a pull request. Finish by saying
what state things are in and what the next step would be.

Merging into the default branch is the user's decision. Leave it to them unless
they ask for it.

## Branches

Work on a branch, not directly on the default branch. A repository's first
commit is the exception.

Name branches `<type>/<short-kebab-description>`, for example
`feat/geofence-alerts` or `docs/setup-notes`. Use the commit types below.

Branch from an up-to-date default branch:

```bash
git switch main && git pull --ff-only
git switch -c feat/<description>
```

Some repositories integrate through `dev` or `development`. If one of those has
work that `main` lacks, ask which branch to start from.

If there are uncommitted changes, they travel with `git switch -c`. Say so, and
check that they belong on the new branch.

## Commits

### Check the author first

Several identities are in use across these projects, so the global setting is
not always the right one for a given repository. Compare:

```bash
git config user.name; git config user.email
git log --no-merges -5 --format='%an <%ae>'
```

If they differ, ask which to use before committing. Once the user has chosen,
set it for this repository only (`git config user.email ...`), never with
`--global`.

### Check what is going in

Read the diff, then stage the files by name. `git add -A` is how stray files get
in. Keep out:

- secrets: `.env`, keys, tokens, Wi-Fi passwords, service account files
- build output and dependencies: `node_modules`, `target`, `build`, `.pio`
- real personal data used as example values (coordinates, phone numbers, email
  addresses). Use placeholders.

If a secret is already committed and pushed, removing the file is not enough.
Tell the user the secret needs to be rotated.

### Write the message

Use Conventional Commits:

```
<type>(<optional scope>): <summary>

<optional body>

<optional footers>
```

| Type | Use for |
|---|---|
| `feat` | a new feature |
| `fix` | a bug fix |
| `docs` | documentation only |
| `style` | formatting, no change in behaviour |
| `refactor` | restructuring that neither fixes nor adds |
| `perf` | a speed or memory improvement |
| `test` | adding or correcting tests |
| `build` | build system or dependencies |
| `ci` | pipeline configuration |
| `chore` | other upkeep |
| `revert` | undoing an earlier commit |

Write the summary in the imperative, under about 70 characters, with no full
stop, and say what changed:

- `fix(display): keep log lines within the screen width`
- not `chore: wip` or `chore: update`, which say nothing a month later

Mark a breaking change with `!` before the colon and a `BREAKING CHANGE:` footer
that says what has to change.

Add a body when the reason is not obvious from the diff. Split unrelated changes
into separate commits.

## Push and pull request

```bash
git push -u origin <branch>
```

If the push is rejected, fetch and look at what is on the remote. Do not force.

Open the request with `gh pr create` (GitHub) or `glab mr create` (GitLab) if
the tool is installed and signed in. Otherwise give the user the link:

- GitHub: `https://github.com/<owner>/<repo>/compare/<base>...<branch>?expand=1`
- GitLab: `https://gitlab.com/<group>/<repo>/-/merge_requests/new?merge_request%5Bsource_branch%5D=<branch>`

Supply a title in the Conventional Commits format and a short description covering what changed, why, and how it
was tested. If it was not tested, say that.

## After a merge

```bash
git switch main && git pull --ff-only
git fetch --prune
git branch -d <branch>
```

`-d` refuses to delete a branch that git cannot see as merged, which happens
after a squash or rebase merge. Confirm the changes are in the default branch
before suggesting `-D`.

## Releases

A repository with `release-please-config.json` gets its versions from commit
messages. Do not bump version numbers, edit `CHANGELOG.md` or create version
tags by hand there.

- Choose the commit type carefully, because it sets the version: `fix` is a
  patch release, `feat` a minor one, and `!` a major one.
- `docs` and `chore` commits do not start a release on their own.
- Read the release workflow to see when a release is published. If it merges
  the release pull request itself, merging into the default branch releases the
  change, so say that before the user merges. Otherwise, merging the release
  pull request is the user's decision, like any merge.

## New project

```bash
git init -b main
```

Add a `README.md` and a `.gitignore` suited to the language before the first
commit, and check the author as above. Ask whether the repository should be
public or private before creating a remote.

## Status across projects

When the user asks what is pending, unpushed or stale, run the bundled script
on the folder that holds their projects:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/repo_status.sh" <projects-folder>
```

Use `$PROJECTS_ROOT` if it is set, and ask for the folder if you do not know it.
The script only reads. It lists the repositories that need attention; `--all`
lists every one.

Ahead and behind counts reflect the last fetch. `--fetch` updates them first,
which needs the network.

Report the result in order of risk: work that exists only on this machine
(no remote, unpushed commits, stashes, uncommitted changes), then branches to
pull or clean up. Suggest actions and let the user pick. Do not commit or push
across several repositories on your own.

## Ask before anything destructive

Before `reset --hard`, `clean -fd`, `checkout -- <path>`, `restore`,
`branch -D`, `stash drop`, force push, or rewriting commits already pushed,
show what would be lost and get a yes. If a force push is agreed, use
`--force-with-lease`.
