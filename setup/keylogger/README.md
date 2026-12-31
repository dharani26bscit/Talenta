# Keylogger Logs Directory

Store session `.log` files inside `setup/keylogger/Windows/logs/` (for example, `2026-12-10__14-05-33.log`).

<<<<<<< HEAD
The commit agent (`.agents/skills/commit-progression-changelog-builder/`) scans this folder for
the most recently modified `.log` file and writes a 3–4 line comparison into `CHANGELOG.md`.
=======
The `/commit` skill (`.github/skills/commit/SKILL.md`) checks whether a `.log` file exists and
may note its filename in the changelog report. It never reads or displays log contents, which may
contain sensitive keystrokes.
>>>>>>> c3486bc ( add)

## Scripts (in `Windows/`)

| Script | What it does |
|---|---|
| `build.ps1` | Compiles `klog_main.cpp` → `klog.exe` with MSVC (`cl.exe`). Reports clearly if no C++ toolchain is installed. |
| `run.ps1` | Starts `klog.exe` with the correct working directory (`logs/` is relative). `-Hidden` hides the console. |
| `check.ps1` | Read-only status report: `BUILT`, `RUNNING`, `LOGGING`, plus the newest log file. `-Start` launches it if stopped. |

`klog_main.cpp` is source only. Without Visual Studio Build Tools ("Desktop development with
C++" workload) there is no `klog.exe`, so the Keylogger Report will say no log was recorded.
