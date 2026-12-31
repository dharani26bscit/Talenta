<<<<<<< HEAD
# Project Template

Reusable Flutter project template with four top-level folders, an agent commit-progression
skill, a Windows keylogger, a changelog, and a ready-to-paste build prompt.
=======
# Project Template Setup

Reusable Flutter project template setup with a Copilot commit skill, a Windows keylogger,
a changelog helper, and a ready-to-paste build prompt.
>>>>>>> c3486bc ( add)

## Folder contract

| Folder | Purpose |
|---|---|
| `assets/` | Screenshots in `assets/screenshots/` for README, changelog and store listings. |
<<<<<<< HEAD
| `.agents/` | The commit agent skill (`commit-progression-changelog-builder`). |
| `setup/` | Template scaffolding: `keylogger/`, `AGENTS.md`, `COMMIT_COMMAND.md`, this README. |
=======
| `.github/skills/commit/` | The single active GitHub Copilot Agent Skill, invoked as `/commit`. |
| `setup/` | Commit instructions, the preserved changelog helper, keylogger source and logs. |
>>>>>>> c3486bc ( add)
| `apk/` | Release APKs copied here after `flutter build apk --release`. Generated, never hand-edited. |
| `Source-Code/` | The Flutter application. All `flutter` commands run from inside this folder. |

## Quick start (for a new project)

1. Copy the four folders into the new repository.
2. Open your AI chat, add/select an agent or model, then paste the block in `PROMPT.md`,
   filling in **app name**, **statement** and **outcome**.
3. The agent scaffolds the Flutter app in `Source-Code/`, verifies analyze/test/build, copies the APK
<<<<<<< HEAD
   into `apk/`, activates the commit agent, and reports the keylogger status.

## The commit agent

`.agents/skills/commit-progression-changelog-builder/` contains `SKILL.md` and
`scripts/update_changelog.py`. Workflow per commit:

1. You stage files and the agent asks for a commit message.
2. Primary commit with your message.
3. A progression entry (2-3 line Progression Summary + 2-3 line Keylogger Report) is prepended
   to `CHANGELOG.md` and committed separately as `docs(changelog): record progression for <hash>`.
4. Both commits are pushed to `origin`.

There is exactly **one** copy of the agent (in root `.agents/`) and keylogger (in `setup/keylogger/`).
OpenCode auto-discovers `.agents/` at the root, wired up with a single `opencode.json` at the project root:
=======
   into `apk/`, uses `/commit` for checkpoints, and reports the keylogger status.

## The `/commit` skill

The single active skill is `.github/skills/commit/SKILL.md`, in GitHub Copilot's Agent Skills
format. Type `/commit` in GitHub Copilot Chat to invoke it. It runs a read-only audit first,
prints the requested files and Git/tool state, and asks **“Commit these files?”** before any
write. Without an explicit affirmative answer it does not modify, stage, commit, or push.

After confirmation, it preserves the existing staged-file commit, separate `CHANGELOG.md`
progression commit, and push to `origin`. It never displays secrets or keylogger log contents.
The existing helper remains at
`.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.

The root `opencode.json` points OpenCode to the same skill and defines its `/commit` command:
>>>>>>> c3486bc ( add)

```json
{
  "$schema": "https://opencode.ai/config.json",
<<<<<<< HEAD
  "skills": ["./.agents/skills"],
=======
  "skills": ["./.github/skills"],
>>>>>>> c3486bc ( add)
  "instructions": ["setup/AGENTS.md"],
  "commands": {
    "commit": {
      "description": "Commit staged files with the progression CHANGELOG workflow and push to origin",
      "template": "{file:setup/COMMIT_COMMAND.md}"
    }
  }
}
```

<<<<<<< HEAD
`/commit` is defined by that config and reads its prompt text from `setup/COMMIT_COMMAND.md`
(skills alone never appear in the `/` menu).
=======
OpenCode's command delegates through `setup/COMMIT_COMMAND.md`; both chat surfaces use the
same skill instructions.
>>>>>>> c3486bc ( add)

Helper script (run from the repository root):

```powershell
python .agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
  --changelog CHANGELOG.md --from-git `
  --keylog-dir setup/keylogger/Windows/logs `
  --summary "<3-4 line summary>" `
  --keylog-comparison "<3-4 line keylogger report>" `
  --auto-commit --auto-push
```

## The keylogger

`setup/keylogger/Windows/klog_main.cpp` is a low-level Windows keyboard hook. It is **source only** —
there is no compiled binary in this template.

```powershell
cd setup\keylogger\Windows
.\build.ps1     # compiles klog.exe (needs Visual Studio Build Tools, C++ workload)
.\run.ps1       # starts it in the background, working directory set correctly
.\check.ps1     # reports BUILT / RUNNING / LOGGING
```

<<<<<<< HEAD
It writes `logs\YYYY-MM-DD__HH-MM-SS.log`, which the commit agent reads for the Keylogger
Report. If `cl.exe` is unavailable the build script says so plainly; the commit agent then
records "No keylogger log recorded for this session" instead of inventing content.
=======
It writes `logs\YYYY-MM-DD__HH-MM-SS.log`. The commit workflow reports only whether a log exists
and never reads or displays its contents. If `cl.exe` is unavailable the build script says so
plainly.
>>>>>>> c3486bc ( add)

## Root `.gitignore`

`*.log` is ignored, so session logs stay local; `setup/keylogger/Windows/logs/.gitkeep` keeps
the directory in the repository. `android/local.properties` is machine-specific and ignored.
