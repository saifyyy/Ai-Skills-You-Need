# AI-Skill-You-Need

**A growing library of reusable AI Skills for Claude and compatible agent tools.**

---

## What is a Skill?

A **Skill** is a self-contained folder that teaches an AI agent how to perform a specific task or workflow. At its core is a `SKILL.md` file: a Markdown document with YAML frontmatter (`name`, `description`) followed by instructions, conventions, and optional references. Skills can also bundle helper scripts, assets, and supplementary docs so agents have everything they need in one place.

## How to use these skills

Pick the skill folder you want (e.g. `skills/my-skill/`) and install it into the skills directory for your tool:

| Tool | Installation |
|------|--------------|
| **Claude Code** | Copy the skill folder into your project's `.claude/skills/` directory, or into `~/.claude/skills/` for global access. |
| **Claude.ai** | Package the skill folder as a `.skill` archive and upload it via **Settings → Capabilities → Skills**, or copy the folder into your local skills path if you manage skills on disk. |
| **Cowork** | Copy the skill folder into the Cowork skills directory configured for your workspace (see Cowork docs for the exact path on your platform). |
| **Cursor** | Copy the skill folder into `~/.cursor/skills/` (personal) or `.cursor/skills/` (project-scoped). |

After installation, the agent discovers skills automatically from their `description` field and applies them when a matching task comes up.

## Skills index

<!-- SKILLS_TABLE_START -->
| Skill Name | Description | Tags |
|------------|-------------|------|
| [inside-plugin](skills/inside-plugin/README.md) | Audit a WordPress plugin's codebase and scaffold an interactive React Flow diagram of its internal flow | WordPress, Visualization, React Flow |
<!-- SKILLS_TABLE_END -->

## Repo structure

```
AI-Skill-You-Need/
├── README.md                 # This file
├── LICENSE                   # MIT license
├── CONTRIBUTING.md           # How to add a skill
├── .gitignore
├── skills/                   # One subfolder per skill
│   ├── README.md             # Skill folder conventions
│   └── <skill-name>/         # e.g. skills/inside-plugin/
│       ├── SKILL.md          # Required — YAML frontmatter + instructions
│       ├── README.md         # Required — human-readable overview
│       ├── references/       # Optional — supplementary docs
│       ├── scripts/          # Optional — helper scripts
│       └── assets/           # Optional — images, templates, etc.
└── .github/
    └── ISO_TEMPLATES/
        └── skill-request.md  # Optional issue template
```

## Contributing

We welcome new skills. Read [CONTRIBUTING.md](CONTRIBUTING.md) for the folder layout, `SKILL.md` requirements, and PR checklist before opening a pull request.

## License

This project is licensed under the [MIT License](LICENSE).
