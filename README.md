# AI Animation Skills

This repository is a fork of [Claude Animation Skills](https://github.com/artemnovitckii/claude-animation-skills), adapted to support Codex alongside Claude Code. The original project and its author are credited below.

The animation skills and renderer are shared; a small adapter installs the skills where Codex can discover them.

Type `/ps2 grandma outruns the cops` in Claude Code and get a finished vertical animation. No footage, no editing app, and everything renders on your own computer.

![All the styles, looping: ps2, sims, roblox, anthropic, vox, low-poly, minecraft, zach-3d-films, kurzgesagt, dan-koe, stick-figure, map-route, breakdown, graph, minimalistic-graphics](docs/all-styles.gif)

## The styles

| Skill | What it makes | Try it with |
|---|---|---|
| `/ps2` **new** | A PlayStation-2-era game scene with a radar, wanted stars and MISSION PASSED | `grandma outruns the cops` |
| `/sims` **new** | A 2004 life-sim: cut-away house, floating crystal, need bars | `my Sim tries to make toast` |
| `/roblox` **new** | A blocky game-world story with one-word captions | `the floor is lava, at school` |
| `/anthropic` **new** | A quiet launch film: one locked horizon, whole worlds cutting around it | `every horizon humans have crossed` |
| `/vox` **new** | A paper-collage explainer: pop-up map, red yarn, highlighter | `why planes avoid Tibet` |
| `/low-poly` | PS1-era 3D with chunky pixels and wobbly edges | `the dog who waited at the station for 10 years` |
| `/minecraft` | A voxel build that puts itself together block by block | `build a tiny cottage block by block` |
| `/zach-3d-films` | A 3D cartoon "what if" explainer, timed to your voiceover (also `/zach-d-films`) | `could ancient armour stop an arrow?` |
| `/kurzgesagt` | Flat-vector space with glowing planets and label tags | `do all the planets fit between Earth and the Moon?` |
| `/dan-koe` | Black-and-white line art: one dot grows into a tree | `one choice, then the next` |
| `/stick-figure` | A stick-figure explainer with music and sound effects | `why did pirates wear eye patches?` |
| `/map-route` | A 3D city map with a route that draws itself | `home to the gym, 2.8 km` |
| `/breakdown` | A phone that comes apart, every part labelled | `my phone, every part labelled` |
| `/graph` | One line and one big number that counts up | `0 to 100K followers in 9 months` |
| `/minimalistic-graphics` | Hairline steps and one white dot | `every step feels small until you look back` |

## Install

You need macOS or Linux with **ffmpeg**, **Node.js 22+** and **Python 3.9+**. The `.nvmrc` selects Node 22; with nvm, run `nvm install && nvm use` from the repo root.

```bash
brew install ffmpeg node        # if you don't have them
git clone https://github.com/artemnovitckii/claude-animation-skills.git ~/claude-animation-skills
cd ~/claude-animation-skills && ./install.sh
```

Then open Claude Code anywhere and type a skill's name with your idea.

- **Update:** `git pull && ./install.sh`
- **Voice:** `/stick-figure` and `/zach-3d-films` need a free voice and word timings. They run on your computer with no API key. Run `./install.sh --voice` once (about 1 GB). It needs Python 3.10 to 3.13; macOS's own `python3` is 3.9, so run `brew install python@3.12` if you have nothing newer, and the setup finds it.
- **Windows:** `/zach-d-films` has its own PowerShell setup (`kit\setup.ps1`, see the "On Windows" section of its `SKILL.md`), and the older quick skills have been run from Git Bash. The rest is only tested on macOS and Linux.
- **Slow downloads:** if IPv6 stalls on your network, the setup switches to IPv4 by itself. `ANIM_IPV4=1 ./install.sh` forces it.
- **As a plugin:** run `/plugin marketplace add artemnovitckii/claude-animation-skills`, then `/plugin install animation-skills@claude-animation-skills`. The names get a prefix (`/animation-skills:graph`). The git clone above is the route tested end to end.

### Codex

Codex support links the skills in this clone into Codex's skill directory. It keeps the original skill files and uses the same local renderer and setup as Claude Code.

```bash
git clone https://github.com/artemnovitckii/claude-animation-skills.git ~/claude-animation-skills
cd ~/claude-animation-skills
nvm install && nvm use
./install-codex.sh
```

Start a new Codex session after installation. Ask Codex for an animation and name the style, for example, “Create a `/vox` animation explaining why planes avoid Tibet.” Codex selects the installed skill, follows its `SKILL.md`, creates the input spec or project, runs the documented build command, and returns the rendered MP4 and contact sheet. You can also ask to use a skill by its name, such as “Use the `graph` skill to animate this data.”

- **Install location:** by default, skills are linked into `~/.codex/skills/`. Set `CODEX_HOME` to use another Codex home, or set `CODEX_SKILLS_DIR` to choose the skills directory directly.
- **Update:** run `git pull && ./install-codex.sh` from the clone, then start a new Codex session to pick up changed skill instructions.
- **Voice:** add `--voice` on the first install when you plan to use `/stick-figure` or `/zach-3d-films`: `./install-codex.sh --voice`. This downloads the local voice and timing models (about 1 GB).
- **Shared prerequisites:** Codex uses the same macOS/Linux requirements listed above: ffmpeg, Node.js 22+ and Python 3.9+. Voice setup needs Python 3.10 to 3.13.
- **Details:** see [the Codex adapter notes](docs/agents/codex.md) and [the skill interface](docs/skill-interface.md).

## Changelog

### Codex support

- Added `install-codex.sh`, which links each repository skill into Codex's skill directory and runs the shared kit setup. Existing non-link skill directories are left in place.
- Documented the shared skill package contract so other agents can discover and run the same skills without changing their creative instructions or renderer.
- Added Codex adapter notes for skill paths, setup options, and invocation. Use the `CODEX_HOME` or `CODEX_SKILLS_DIR` environment variables to customize installation.
- Added this README guide with installation, update, voice setup, and usage instructions.

## What to expect

- **Most skills are quick.** You get an mp4 (1080x1920, 30 fps, no sound) and a contact sheet with Instagram's safe area marked. The 2D ones render in about 10 seconds, the 3D ones in about 1.5 to 2.5 minutes.
- **The new five come with a kit of parts:** people, cars, rooms, worlds and paper, listed in each `SKILL.md`. Changing the words is quick. For your own story, Claude keeps the kit and writes a new scene, so plan on a few rounds.
- **`/stick-figure` and `/zach-3d-films` are full explainer reels** with a script, a voiceover and timed captions. Plan on a working session, not one command.

<details>
<summary>How it's built, and how to add your own</summary>

```
skills/<name>/SKILL.md          what Claude follows: steps, the spec, taste rules
skills/<name>/build.py          spec.json -> template.html -> HyperFrames -> mp4   (all the quick skills)
skills/<name>/template.html     the animation (GSAP, or three.js for the 3D ones)
skills/stick-figure/engine/     canvas engine, voice + timing tools, make.sh, and the pirate reel as the template
skills/zach-d-films/engine/     three.js engine (people, props, effects, renderer) and the armour short as the example
kit/anim.py                     shared: fill a template, render, snapshots, contact sheet
kit/words.py                    word timings for a voiceover (Parakeet, on your computer)
kit/setup.sh                    one-time setup
```

`install.sh` links every skill into `~/.claude/skills/`; `install-codex.sh` links them into Codex's skills directory. Both run the one-time shared setup. To add a quick skill, copy a folder like `skills/graph`, change `template.html` (read the spec from `const SPEC = __SPEC__`) and its `DEFAULTS` in `build.py`, then rerun the installer for the agent you use.

</details>

## Community add-ons

- [castfig](https://github.com/BarakBurger/castfig) by BarakBurger gives `/stick-figure` more than one body: builds, outfits, hairstyles, beards, glasses, animals and pets, on top of the same rig. It loads after `chars.js` and changes nothing else. A 3D version for `/zach-d-films` comes with it.

## For agent integrations

The repository-level contract for skill packages, build inputs, outputs, and shared kit paths is documented in [docs/skill-interface.md](docs/skill-interface.md). Agent integrations should adapt discovery and invocation while keeping each skill's creative instructions and renderer intact.

For Codex, run `./install-codex.sh` from the clone. See [the Codex adapter notes](docs/agents/codex.md) for path configuration and setup details.

## Credits

- Original project by [Artem Novitckii](https://novitckii.com): [Claude Animation Skills](https://github.com/artemnovitckii/claude-animation-skills).
- [HyperFrames](https://github.com/heygen-com/hyperframes) by HeyGen renders the quick skills. [three.js](https://threejs.org) draws the 3D, [GSAP](https://gsap.com) drives the 2D animation and [Playwright](https://playwright.dev) runs the engines' headless Chrome. They are installed at setup, not included here.
- The free voice is [Kokoro](https://github.com/thewh1teagle/kokoro-onnx) and the word timings come from NVIDIA's Parakeet through [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx), both downloaded at setup.
- The fonts are Inter, Inter Tight, Poppins, JetBrains Mono, Montserrat, Pixelify Sans, Newsreader, Archivo Black and Lora, all under the SIL Open Font License 1.1 (see the `OFL-*.txt` files in `kit/fonts`).
- The map in `/vox` uses coastlines from [Natural Earth](https://www.naturalearthdata.com) and relief from NOAA's ETOPO1, both public domain.
- The skills are named after the looks they make. They aren't affiliated with or endorsed by Sony, Electronic Arts, Roblox Corporation, Anthropic, Vox Media, Mojang, Kurzgesagt, Dan Koe or Zack D. Films, and they include no game files, logos or footage from them.

Fork maintained by [jesusquev3311](https://github.com/jesusquev3311). MIT licensed.
