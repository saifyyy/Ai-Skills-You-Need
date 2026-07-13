# Contributing

Thank you for helping grow **AI-Skill-You-Need**. This guide explains how to add a new skill to the collection.

## Adding a new skill

Each skill lives in its own folder under `skills/`:

```
skills/<skill-name>/
├── SKILL.md          # Required
├── README.md         # Required
├── references/       # Optional
├── scripts/          # Optional
└── assets/           # Optional
```

### Folder naming

- Use **kebab-case** for the folder name (e.g. `skills/inside-plugin/`, `skills/code-review/`).
- The folder name should match the `name` field in `SKILL.md` frontmatter.

### SKILL.md (required)

Every skill must include a `SKILL.md` with valid YAML frontmatter:

```yaml
---
name: your-skill-name
description: >-
  One or two sentences explaining what this skill does and when an agent
  should use it. Be specific — this text drives automatic skill discovery.
---
```

The body of `SKILL.md` should contain clear, actionable instructions for the agent. Keep it focused on one workflow or domain.

Optional frontmatter fields (tool-dependent) may include `disable-model-invocation`, `license`, or `metadata`.

### README.md (required)

Each skill folder needs its own `README.md` aimed at humans. Include:

- What the skill does
- When to use it
- Any prerequisites or setup steps
- A brief usage example, if helpful

### Optional folders

| Folder | Purpose |
|--------|---------|
| `references/` | Long-form docs, API notes, style guides the agent can read on demand |
| `scripts/` | Executable helpers (Python, shell, etc.) the agent can run |
| `assets/` | Images, templates, sample files, or other static resources |

## Pull request checklist

Before submitting your PR, confirm:

- [ ] Skill folder is at `skills/<skill-name>/` in kebab-case
- [ ] `SKILL.md` exists with valid `name` and `description` frontmatter
- [ ] `README.md` exists in the skill folder
- [ ] Instructions are clear, accurate, and scoped to a single purpose
- [ ] No secrets, API keys, or credentials in any file
- [ ] Scripts (if any) are documented and safe to run
- [ ] You have the right to contribute the content (original work or appropriately licensed)

## Requesting a skill

Don't have a skill to contribute but want to suggest one? Open an issue using the [skill request template](.github/ISO_TEMPLATES/skill-request.md).

## Code of conduct

Be respectful and constructive in issues and pull requests. We are building a shared resource — quality and clarity matter more than volume.
