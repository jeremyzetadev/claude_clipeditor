---
name: milestone-commit
description: Commit and push the claude_shotcut_clipeditor project to GitHub when a milestone or big update is finished. Use it right after you add, rename or rework an agent, command or skill; change CLAUDE.md rules, the pipeline order or docs/shotcut-notes.md; add or replace reference media or templates; finish a successful /create-clips run (new clip .mp4 + .mlt); fix a confirmed Shotcut/MLT discrepancy; or when the user says "commit", "save progress" or "milestone". Not for small typo fixes in the middle of a task: batch those into the next milestone.
---

# Milestone commit

The user wants the GitHub remote (`origin` = https://github.com/jeremyzetadev/claude_shotcut_clipeditor, branch `main`)
to always be a full copy of this project, media included, **except `originalvideo/` and `work/`** (listed in `.gitignore`: originals,
rendered clips and working files change every run). Never force-add anything from `originalvideo/` or `work/`.
At each milestone: commit **and** push.

## When it's a milestone
- Agents/commands/skills: added, removed, renamed, or their workflow or rules changed
- CLAUDE.md: rules, pipeline order, quality rules or paths changed
- `reference/`, `docs/shotcut-notes.md` or the templates changed
- A clip was rendered successfully (commit any agent/profile/notes updates; `work/` and the clip `.mp4` + `.mlt` in `originalvideo/` are ignored)
- A bug or discrepancy was fixed and verified
- The user asks for it
Wait until the work is finished and checked (e.g. a render verified), so you don't commit something half-done.

## Steps
1. `git status --short` and `git diff --stat`. If nothing changed, say so and stop.
2. Review what's being committed:
   - No secrets: scan the changed text files for tokens, passwords, API keys or `.env` content. If you find any, stop and ask.
   - Large files: GitHub rejects files over 100 MB and warns over 50 MB. Find them with
     `find . -path ./.git -prune -o -type f -size +50M -print`. If any are over 100 MB, stop and suggest Git LFS before committing.
3. `git add -A` (everything except what `.gitignore` excludes: `originalvideo/` and `work/`).
4. Commit with a clear milestone message:
   - First line: the milestone, ≤ 72 chars, imperative ("Add clip-memer agent", "Render samplevideo clip").
   - Body: 1–4 lines on what changed and why, and for a clip: its name, length and the agents run.
   - End with the attribution line from the session's git instructions (e.g. `Co-Authored-By: ...`), if there is one.
5. `git fetch origin`. If `origin/main` has commits that aren't here, `git pull --rebase origin main` first.
   If there's a conflict, stop and ask; don't force anything.
6. `git push origin main`. Never `--force`.
7. Tell the user in one or two lines: the commit hash, the message, the number of files and that it was pushed.

## Rules
- Never rewrite history (no amend of pushed commits, no reset, no force-push).
- Never commit if a render or check is failing; report the failure instead.
- One milestone = one commit. Don't bundle unrelated milestones.
