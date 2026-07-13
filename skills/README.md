# Skills directory

This folder holds one subfolder per skill. Each skill is a self-contained package an AI agent can load and apply.

## Convention

```
skills/<skill-name>/
├── SKILL.md          # Required — YAML frontmatter (name, description) + agent instructions
├── README.md         # Required — human-readable overview
├── references/       # Optional — supplementary documentation
├── scripts/          # Optional — helper scripts
└── assets/           # Optional — images, templates, static files
```

- **Folder name**: kebab-case (e.g. `inside-plugin`, `commit-message-style`)
- **SKILL.md `name`**: must match the folder name
- **SKILL.md `description`**: concise summary used for automatic skill discovery

No skill folders have been added yet. See [CONTRIBUTING.md](../CONTRIBUTING.md) to add the first one.
