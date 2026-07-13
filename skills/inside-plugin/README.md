# inside-plugin

Deeply audits a WordPress plugin's PHP codebase — hooks, entry surfaces, data stores, and assets — then scaffolds a standalone React + React Flow project that renders the plugin's internal flow as an interactive, color-coded node diagram you can explore locally.

## When to use

- You provide a path to (or upload) a WordPress plugin folder and want it explored, documented, mapped, or visualized.
- You need to understand a legacy or undocumented plugin before modifying it.
- You explicitly ask for a React Flow diagram of a plugin, or ask for "the flow" of a plugin.
- You mention the "Inside-Plugin" skill by name, or ask to run this skill on a new plugin.
- You use phrases like "explore this plugin", "document my WordPress plugin", "show me the flow of this plugin", "visualize plugin architecture", "reverse engineer this plugin", or "map out my plugin's hooks".

## How it works

1. **Phase 1 — Explore the plugin** — Read `references/wp-exploration-guide.md`, then audit the target plugin: locate the entry point and file dependency map; inventory hooks, REST routes, AJAX handlers, shortcodes, admin pages, cron jobs, blocks, and CLI commands; inventory custom DB tables, post types, options, transients, and meta keys; inventory enqueued assets and JS build tooling; trace runtime flows from each entry surface through hook chains to data and side effects. Produce `plugin-flow-data.json` using the schema in the exploration guide.
2. **Phase 2 — Scaffold the React Flow project** — Read `references/reactflow-guide.md`, scaffold a Vite + React app (via `scripts/scaffold-reactflow-app.sh`), install React Flow (`@xyflow/react` or `reactflow`) and a layout library (`dagre` or `elkjs`), build custom node components per category with auto-layout, a detail side panel, legend, search/filter, and minimap, then verify the project compiles with `npm run build` or `npm run dev`.
3. **Deliver** — Hand off the scaffolded project (or zip), standalone `plugin-flow-data.json`, and a short written summary of hooks found, entry points found, and any suspicious or dead code observed.

## Folder contents

| Path | Purpose |
|------|---------|
| `SKILL.md` | Agent instructions: two-phase audit + React Flow scaffold workflow |
| `inside-plugin.skill` | Pre-packaged skill archive for upload to Claude.ai or compatible tools |
| `references/wp-exploration-guide.md` | Grep patterns, audit checklist, and `plugin-flow-data.json` schema for Phase 1 |
| `references/reactflow-guide.md` | Node-type conventions, layout approach, styling palette, and example components for Phase 2 |
| `scripts/scaffold-reactflow-app.sh` | Bash script that scaffolds a Vite + React app, installs React Flow and dagre, and copies flow data into `src/data/` |

## Installation

**Option A — Copy the folder**

Copy `skills/inside-plugin/` into your agent's skills directory:

| Tool | Path |
|------|------|
| Claude Code | `.claude/skills/inside-plugin/` or `~/.claude/skills/inside-plugin/` |
| Claude.ai | Upload via **Settings → Capabilities → Skills** (see Option B) |
| Cursor | `.cursor/skills/inside-plugin/` or `~/.cursor/skills/inside-plugin/` |

**Option B — Use the packaged `.skill` file**

Upload `inside-plugin.skill` via **Settings → Capabilities → Skills** on Claude.ai, or place it in your tool's skills import path if supported.

## Prerequisites

- **Phase 1**: Access to the target WordPress plugin source (folder, zip, or repo). Bash and `grep` for codebase search.
- **Phase 2**: Node.js and npm. Packages installed by the scaffold script: Vite, React, `@xyflow/react` (or legacy `reactflow`), and `dagre` for auto-layout. `elkjs` is mentioned as an alternative layout option in the skill docs.
- **Output project**: The generated React Flow viewer is run with `npm run dev` or `npm run build` after scaffolding.
