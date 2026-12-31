<<<<<<< HEAD
# AGENTS.md

## Commit workflow — required for every commit

Every commit in this repository **must** use the
[`commit-progression-changelog-builder`](../.agents/skills/commit-progression-changelog-builder/SKILL.md)
skill:

> `.agents/skills/commit-progression-changelog-builder/SKILL.md`

For each commit:

1. **Ask me for the commit message** before committing anything.
2. Commit the files already staged (do not stage files on your own).
3. **Prepend the progression entry to `CHANGELOG.md`** (3–4 line Progression Summary plus
   3–4 line Keylogger Report).
4. Commit `CHANGELOG.md` **separately** as `docs(changelog): record progression for <hash>`.
5. **Push both commits to `origin`.**

The agent lives at the repository root in `.agents/` (and the keylogger lives in `setup/keylogger/`). The single
root `opencode.json` wires it up: `skills` points at `./.agents/skills`, `instructions`
loads this file, and `commands.commit` defines `/commit` from `setup/COMMIT_COMMAND.md`.

Keylogger sessions live in `setup/keylogger/Windows/logs/`; the newest `.log` supplies the
Keylogger Report. The bundled helper is
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`
(`--from-git --summary "..." --keylog-comparison "..." --auto-commit --auto-push`, with
`--keylog-dir setup/keylogger/Windows/logs` if needed).

Never force-push. Never commit secrets or `android/local.properties`.
=======
# Repository workflow

## Commit workflow

Use the single GitHub Copilot Agent Skill at
[`.github/skills/commit/SKILL.md`](../.github/skills/commit/SKILL.md) for `/commit`.
The skill is also wired to OpenCode through the root `opencode.json` and
`setup/COMMIT_COMMAND.md`.

The audit is read-only: it lists paths and Git state without displaying file contents, diffs,
remote URLs, or keylogger log contents. It must present the complete audit and ask
“Commit these files?” before any write operation. Without an explicit affirmative response,
make no changes and do not stage, commit, or push.

After confirmation, the existing workflow commits only already-staged changes, updates
`CHANGELOG.md` with the progression entry, creates the separate
`docs(changelog): record progression for <hash>` commit, and pushes both commits to `origin`.
Never force-push or expose secrets. Never stage the user's files.

The changelog helper remains at
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
Keylogger log contents must not be accessed; report only whether a log exists and explicitly
state that its contents were not read.
>>>>>>> c3486bc ( add)
