# Skill interface

This document defines the repository-level contract for an animation skill. It keeps the creative instructions reusable while allowing each agent to provide its own discovery and invocation adapter.

## Skill package

Each skill lives in `skills/<name>/` and has:

| Item | Contract |
|---|---|
| `SKILL.md` | Required. Agent-readable instructions, with YAML frontmatter containing a stable `name` and a concise `description`. |
| `build.py` or another documented entry point | Required. The concrete command that creates the animation. Quick skills use `build.py`; long-form skills may use an engine command such as `engine/make.sh`. |
| `template.html`, engine files, and local assets | Optional. Paths in instructions and commands are resolved from the skill directory unless explicitly described otherwise. |
| Example input | Required in the instructions. Show a representative JSON spec or project folder and explain its fields. |

Skill names are lowercase identifiers using letters, digits, and hyphens. The directory name and frontmatter `name` should match, except for a documented alias such as `zach-3d-films` pointing at `zach-d-films`.

## Agent-facing instructions

`SKILL.md` describes the creative task and the user-facing workflow. It should tell an agent:

1. When to select the skill, using the frontmatter description.
2. Which information to collect or verify before rendering.
3. What input to create and where to save it.
4. The exact build command, including how to find the skill and shared kit directories.
5. How to inspect the result and which output files to hand over.

Agent adapters may wrap or relocate these instructions, but should preserve these behaviors and the original skill name. Instructions should not assume that a slash command, a particular install directory, or a Claude-only variable exists unless they are inside the Claude adapter.

Claude Code discovery and installation conventions are documented separately in [the Claude Code adapter](agents/claude.md).
Codex discovery and installation conventions are documented separately in [the Codex adapter](agents/codex.md).

## Build interface

### Quick skills

The current quick-skill command contract is:

```text
python3 <skill-dir>/build.py <spec.json> [--snap <seconds[,seconds...]>]
```

- The spec is UTF-8 JSON. Its fields are skill-specific; optional shared fields currently include `hold`, `out`, and `template`.
- The input spec is not modified.
- Without `--snap`, the command renders an MP4 and a contact sheet next to the output video.
- If `out` is absent, the video uses the spec path with an `.mp4` suffix. A relative `out` is relative to the spec file's directory.
- `--snap` requests preview frames and does not render a final MP4.
- Rendering requires the shared kit setup plus the skill's declared dependencies (for example, three.js for WebGL skills).

These are conventions implemented by `kit/anim.py`, not yet a guaranteed API for every skill. A skill with a custom engine must document its own input, command, output, and preview behavior in the same terms.

### Long-form skills and custom engines

Skills such as `stick-figure` and `zach-d-films` create or copy a project folder and may produce voice, timing, stills, and audio files in addition to the MP4. Their entry points and output paths are skill-specific. They must document:

- required project inputs and any user approval points in the creative process;
- setup requirements, including optional model downloads and environment variables;
- the command used to build or rebuild;
- expected output location and how to preview it.

Do not force these workflows into the quick-skill JSON contract when that would lose their script, audio, or shot-editing steps.

## Shared kit boundary

`kit/` contains reusable runtime dependencies and helpers. A skill can find the repository kit from its directory with:

```text
<skill-dir>/../../kit
```

Skill instructions should use the resolved skill directory and this relative relationship, rather than hard-coding the clone location or an agent's home directory. Agent-specific installation is responsible for making the skill instructions discoverable; it must not copy or fork the renderer unless the target agent requires a self-contained package.

Setup is repository-wide and currently handled by `kit/setup.sh` (or `kit/setup.ps1` on Windows). The skill must state whether it needs the regular setup or voice setup and what host tools it requires. A future adapter can call shared setup once, then link or expose individual skills.

## Output contract

For quick skills, the primary deliverable is an MP4. The adjacent `.sheet.jpg` is a review aid; snapshot PNGs are optional previews. For custom engines, the skill's instructions define the primary deliverable. All paths printed by the build command should be usable by the agent for review and handoff.

## Compatibility checklist for adapters

An agent adapter is compatible when it:

- discovers the skill by its stable name and description;
- gives the agent access to the complete `SKILL.md` and referenced files;
- preserves the ability to resolve `<skill-dir>` and `../../kit`;
- can run the documented shell/Python/Node commands in the repository environment;
- exposes generated files at the documented paths so the agent can inspect and return them.

An adapter should not require edits to templates or engines merely to change how the skill is discovered. If an agent imposes a different skill file format, generate or maintain a thin adapter around this package contract and document any unsupported behavior.
