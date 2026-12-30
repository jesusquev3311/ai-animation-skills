# Codex adapter

Codex reads skills from `$CODEX_HOME/skills/`, defaulting to `~/.codex/skills/`. This repository's adapter links every `skills/<name>/` directory there, so Codex can load each original `SKILL.md` and the renderer can continue using its files in the repository.

## Install

From a repository clone, run:

```bash
./install-codex.sh
```

The script uses `$CODEX_HOME` when set and otherwise `~/.codex`. To choose a different skills directory directly, set `CODEX_SKILLS_DIR`. It also runs the shared kit setup; pass `--voice` when setting up the voice models required by `stick-figure` or `zach-d-films`.

The installer creates symlinks. Existing real directories with the same skill name are left alone and reported as skipped. Re-run the installer after pulling changes to refresh the links and run setup again.

## Skill paths

When a skill is loaded, resolve `SKILL_DIR` to the directory containing its `SKILL.md`. With this adapter, the visible path is usually `$CODEX_HOME/skills/<name>`; resolving the symlink gives the repository's `skills/<name>` path. Use that resolved skill directory when following instructions that locate the shared kit at `../../kit`.

## Invocation

Codex can select skills from their frontmatter descriptions or load one explicitly by its skill name. The adapter does not depend on Claude Code's slash-command syntax. Skills are available after installation and a new Codex session.
