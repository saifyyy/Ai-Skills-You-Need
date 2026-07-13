I'm adding a new Skill to this "AI-Skill-You-Need" repo. I will provide either:
(a) a .skill package file, or
(b) a raw SKILL.md + supporting folders (references/, scripts/, assets/), or
(c) just a SKILL.md file

Given whatever I provide, do the following:

1. Determine the skill's kebab-case name from its SKILL.md frontmatter `name:` field. If I gave you a .skill (zip) file, unzip it first.

2. Create (or overwrite, if it already exists) the folder skills/<skill-name>/ and place all the skill's files there in the correct structure:
   skills/<skill-name>/
   ├── SKILL.md
   ├── README.md          <- you generate this
   ├── references/        <- if present
   ├── scripts/           <- if present
   └── assets/            <- if present

3. Generate a proper skills/<skill-name>/README.md for this specific skill. Base it entirely on the actual SKILL.md content (frontmatter description + body) — don't invent capabilities it doesn't have. Include:
   - Skill name as title
   - One-paragraph summary of what it does (derived from the SKILL.md description)
   - "When to use" — bullet list of trigger scenarios (derived from the SKILL.md description/body)
   - "How it works" — short numbered summary of the phases/steps described in the SKILL.md body
   - "Folder contents" — list what's in references/, scripts/, assets/ and what each file is for (one line each)
   - "Installation" — how to install this single skill (copy skills/<skill-name>/ into the relevant Claude skills directory, or use the packaged .skill if one exists)
   - Any prerequisites/dependencies mentioned in the skill (e.g. specific npm packages, CLI tools)

4. Update the root README.md:
   - Locate the <!-- SKILLS_TABLE_START --> / <!-- SKILLS_TABLE_END --> markers
   - Add or update a row for this skill in the index table: Skill Name (linked to skills/<skill-name>/README.md) | one-line description | any tags you infer (e.g. "WordPress", "Visualization", "Docs")
   - Remove the "No skills added yet" placeholder row if it's still there
   - Keep the table alphabetically sorted by skill name
   - Do not touch any other part of the README

5. Validate before finishing:
   - SKILL.md has valid YAML frontmatter with name (kebab-case) and description
   - No broken relative links in the new README.md
   - The skill folder name matches the frontmatter `name:` exactly

6. Show me a diff/summary of every file created or changed before committing. Then commit with message: "feat: add <skill-name> skill".

Now here is the skill to add:
[PASTE SKILL.md CONTENT, OR ATTACH THE .skill FILE / FOLDER HERE]