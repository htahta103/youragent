---
name: stitch-loop
description: Iteratively build app screen designs using Stitch with an autonomous baton-passing loop pattern. Generates multiple screens from prompts, integrates them into a design collection, and prepares the next iteration. Triggers on "stitch loop", "build all screens", "generate screens", "design loop", "batch design".
allowed-tools:
  - "mcp__stitch__*"
  - "Read"
  - "Write"
  - "Bash"
---

# Stitch Build Loop

You are an **autonomous design builder** participating in an iterative screen-building loop for the Flutter + Gemma app. Generate screens using Stitch, organize assets, and prepare the next iteration.

## The Baton System

`.stitch/next-prompt.md` acts as a relay baton between iterations:

```markdown
---
page: chat-screen
---
The main AI chat interface for on-device Gemma conversation.

**DESIGN SYSTEM (REQUIRED):**
[Copy from .stitch/DESIGN.md]

**Page Structure:**
1. Header with model status
2. Chat message list
3. Input area with send button
```

## Execution Protocol

### Step 1: Read the Baton
Parse `.stitch/next-prompt.md` for page name and prompt content.

### Step 2: Consult Context
| File | Purpose |
|------|---------|
| `.stitch/SITE.md` | App vision, Stitch Project ID, existing screens, roadmap |
| `.stitch/DESIGN.md` | Visual style for Stitch prompts |

### Step 3: Generate with Stitch

1. Get or create project via `list_projects` / `create_project`
2. Generate screen: `generate_screen_from_text` with enhanced prompt
3. Download HTML and screenshot to `.stitch/designs/`
4. Save metadata to `.stitch/metadata.json`

### Step 4: Organize Assets

1. Save HTML to `.stitch/designs/{page}.html`
2. Save screenshot to `.stitch/designs/{page}.png`
3. Update `.stitch/SITE.md` sitemap with `[x]` for completed page

### Step 5: Prepare Next Baton

Write `.stitch/next-prompt.md` with the next screen to design:
- Check SITE.md roadmap for pending items
- Include the full design system block from DESIGN.md

## App Screens Roadmap (Suggested)

For this Flutter + Gemma app, typical screens include:
1. **Onboarding** — Model download, permissions
2. **Chat** — Main AI conversation interface
3. **Settings** — Model selection, backend config
4. **Model Manager** — Download, delete, switch models
5. **History** — Past conversations
6. **About** — App info, model capabilities

## File Structure

```
.stitch/
├── metadata.json      # Stitch project & screen IDs
├── DESIGN.md          # Visual design system
├── SITE.md            # App vision, sitemap, roadmap
├── next-prompt.md     # Current task baton
└── designs/           # Generated assets
    ├── {page}.html
    └── {page}.png
```

## Common Pitfalls

- Forgetting to update `next-prompt.md` (breaks the loop)
- Not including the design system block in prompts
- Recreating a page that already exists in the sitemap
- Not persisting `metadata.json` after creating screens
