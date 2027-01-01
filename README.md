# personalized-ai-skills
AI skills used for personal projects

## Skills

| Skill | What it does |
|---|---|
| [git-ops](skills/git-ops/SKILL.md) | Branch, commit, push, pull request, cleanup, and a status report across all projects |

Each skill lives in `skills/<name>/` with a `SKILL.md` and any scripts it needs.

## Install

Copy a skill into your personal Claude Code skills folder, then start a new session.

Linux or Git Bash:

```bash
mkdir -p ~/.claude/skills
cp -r skills/git-ops ~/.claude/skills/
```

PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\.claude\skills" | Out-Null
Copy-Item -Recurse -Force skills\git-ops "$HOME\.claude\skills\"
```

Copy again after changing a skill. Set `PROJECTS_ROOT` to your projects folder
so `git-ops` knows where to look for the status report.
