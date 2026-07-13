---
name: inside-plugin
description: Use this skill whenever the user wants to explore, reverse-engineer, document, or visualize a WordPress plugin (custom or third-party). It deeply audits the plugin's PHP codebase (hooks, actions, filters, classes, functions, REST routes, AJAX handlers, shortcodes, cron jobs, admin pages, DB tables, enqueued assets) and then scaffolds a standalone React + React Flow (https://reactflow.dev/) project that renders the plugin's entire internal flow as an interactive, color-coded node diagram. Trigger this skill for phrases like "explore this plugin", "document my WordPress plugin", "show me the flow of this plugin", "visualize plugin architecture", "reverse engineer this plugin", "map out my plugin's hooks", or any request to understand/diagram "what's happening inside" a WordPress plugin — even if the user doesn't explicitly say "React Flow" or "diagram". Always use this skill instead of a plain code read-through when the deliverable is meant to be an interactive visual map of a plugin.
---

# Inside-Plugin

A two-phase skill: **(1) deeply explore a WordPress plugin's codebase** and build a structured model of everything it does, then **(2) scaffold a React Flow project** that renders that model as an interactive, explorable diagram.

Treat this as a real audit + a real frontend build — not a summary. The end deliverable is a working local project the user can `npm run dev` and click through.

## When to use this

- User gives a path to (or uploads) a WordPress plugin folder and wants it "explored", "documented", "mapped", or "visualized".
- User wants to understand a legacy/undocumented plugin before modifying it.
- User explicitly asks for a React Flow diagram of a plugin, or asks for "the flow" of a plugin.
- User says something like "Inside-Plugin skill" by name, or asks to run this skill on a new plugin.

If no plugin path/files are actually available in the conversation, ask the user for the plugin folder (zip, path, or repo) before proceeding — do not fabricate plugin internals.

## Phase 1 — Explore the plugin

Read `references/wp-exploration-guide.md` for the full checklist and grep/search patterns before starting. Do not skip this — WordPress plugins hide behavior in easy-to-miss places (hooks registered in one file, callbacks defined in another, dynamic hook names built from variables, etc).

At a high level, for the target plugin directory:

1. **Locate the entry point** — the main plugin file (has the `Plugin Name:` header comment), and trace its top-level `require`/`include` calls to build a file dependency map.
2. **Inventory every hook** — every `add_action()`, `add_filter()`, `do_action()`, `apply_filters()`, with file + line + callback + priority + accepted args.
3. **Inventory every entry surface** — REST routes (`register_rest_route`), AJAX handlers (`wp_ajax_*` / `wp_ajax_nopriv_*`), shortcodes (`add_shortcode`), admin pages/menus (`add_menu_page`, `add_submenu_page`), cron jobs (`wp_schedule_event` + hook), Gutenberg blocks (`register_block_type`), CLI commands (`WP_CLI::add_command`).
4. **Inventory data** — custom DB tables (`dbDelta`, raw `$wpdb` queries), custom post types/taxonomies, options (`get_option`/`update_option` keys), transients, meta keys.
5. **Inventory assets** — `wp_enqueue_script`/`wp_enqueue_style` calls, localized data (`wp_localize_script`/`wp_add_inline_script`), any JS build process (webpack/vite config, `package.json`).
6. **Trace the runtime flow** for each entry surface — e.g. "REST route `/plugin/v1/thing` → `Thing_Controller::handle()` → fires `plugin_before_thing_save` filter → writes to `wp_plugin_things` table → fires `plugin_thing_saved` action → two other files hook into that action to send an email and clear a transient." This chained tracing is the actual valuable output — a flat list of hooks is not enough.

Produce a structured intermediate model (JSON) capturing nodes and edges — see `references/wp-exploration-guide.md` for the exact schema to use. Save this as `plugin-flow-data.json`; Phase 2 consumes it directly.

## Phase 2 — Scaffold the React Flow project

Read `references/reactflow-guide.md` for node-type conventions, layout approach, and styling before writing code.

1. Scaffold a Vite + React project (`scripts/scaffold-reactflow-app.sh` automates this) and install `reactflow` (now published as `@xyflow/react`, check current name/version via npm before installing).
2. Feed it `plugin-flow-data.json` from Phase 1 as the data source (import it directly, or load from `/public` at runtime — either is fine, prefer static import for a single-plugin snapshot).
3. Build custom node components per category (hook, function/class, REST, AJAX, shortcode, admin-page, cron, db-table, asset) using distinct colors/icons/shapes — see the reference for the palette and an example node component.
4. Auto-layout with `dagre` or `elkjs` (grouped left-to-right by entry surface → hook chain → data/side-effect), with the ability for the user to drag nodes afterward.
5. Clicking a node should open a side panel showing: file path, line number, the actual code snippet, and a plain-English one-line description of what it does.
6. Add a legend, a search/filter box (filter by node type or by keyword), and a minimap (React Flow's built-in `<MiniMap />`).
7. Run `npm run build` (or at minimum `npm run dev` and verify it boots without errors) before handing off — don't deliver a project you haven't verified compiles.

## Output

Deliver:
- The full scaffolded project directory (or zipped) with the plugin's real flow data baked in.
- `plugin-flow-data.json` on its own too, in case the user wants to feed it into a different visualization later.
- A short written summary (not the diagram itself) covering: total hooks found, entry points found, and any suspicious/dead code observed during exploration (e.g. hooks registered but callback undefined, or dead files never required).

## Notes

- This is meant to be reusable across *any* plugin the user points it at — don't hardcode assumptions from one plugin into the skill instructions themselves; keep plugin-specific findings in `plugin-flow-data.json`, not in SKILL.md.
- If the plugin is large (100+ hooks), still build the full data model, but default the diagram to a collapsed/grouped view per entry surface, expandable on click, so the user isn't looking at an unreadable wall of nodes on first load.
- Keep behavior read-only: this skill documents and visualizes the plugin, it does not refactor or modify the plugin's PHP unless the user separately asks for that.
