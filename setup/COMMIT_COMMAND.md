<<<<<<< HEAD
Use the `commit-progression-changelog-builder` skill (`.agents/skills/commit-progression-changelog-builder/SKILL.md`) for this commit.

Follow it exactly:

1. Ask me for the commit message and wait for my reply.
2. Commit the files that are already staged (do not stage files on your own).
3. Prepend the progression entry, including a 2-3 line Progression Summary and a 2-3 line Keylogger Report, to `CHANGELOG.md`.
4. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <hash>`.
5. Push both commits to `origin`.
=======
Follow the single repository commit skill in `.github/skills/commit/SKILL.md` exactly.
Perform its read-only audit first, present the complete report, and ask exactly
“Commit these files?”. Do not modify, stage, commit, or push anything without the user's
explicit affirmative confirmation. After confirmation, preserve the existing staged-change,
separate changelog commit, and push workflow described in the skill.
>>>>>>> c3486bc ( add)
