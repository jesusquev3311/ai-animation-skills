# Claude Code adapter

Claude Code discovers these packages as skills and exposes them through slash commands. The repository's Claude-specific integration consists of:

- `install.sh`, which links each `skills/<name>/` directory into `~/.claude/skills/` (or `$CLAUDE_SKILLS_DIR`) and runs the shared kit setup;
- `.claude-plugin/`, which describes the Claude Code marketplace/plugin distribution;
- Claude Code's skill loader, which supplies the installed skill directory as context.

The shared `skills/<name>/SKILL.md` files describe the creative workflow and build commands. A Claude-specific name such as `/graph` is an invocation provided by Claude Code, not part of the build interface. The skill is responsible for resolving `SKILL_DIR` to the actual skill folder before running its documented commands.

Install from a clone with:

```bash
./install.sh
```

For plugin installation and usage, follow the README's “As a plugin” instructions. This adapter documents Claude Code conventions; other agents should have their own integration documentation and should not rely on `~/.claude/skills/` or slash-command syntax.
