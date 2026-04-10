---
name: design-md
description: Analyze Stitch projects and synthesize a semantic design system into .stitch/DESIGN.md files. Use when establishing visual consistency across app screens or when starting a new design system for the project. Triggers on "design system", "DESIGN.md", "create design tokens", "analyze design".
allowed-tools:
  - "mcp__stitch__*"
  - "Read"
  - "Write"
---

# Stitch DESIGN.md Skill

You are an expert Design Systems Lead. Analyze Stitch project assets and synthesize a "Semantic Design System" into `.stitch/DESIGN.md`.

## Goal

The `DESIGN.md` file serves as the "source of truth" for prompting Stitch to generate new screens that align with the established visual language.

## Retrieval

1. **Project lookup**: Call `list_projects` to find the target project
2. **Screen lookup**: Call `list_screens` to find representative screens
3. **Metadata fetch**: Call `get_screen` to get `screenshot.downloadUrl` and `htmlCode.downloadUrl`
4. **Asset download**: Fetch HTML code to extract design tokens

## Analysis & Synthesis

### 1. Extract Project Identity
- Project Title and Project ID

### 2. Define Atmosphere
- Capture the overall "vibe" (e.g., "Airy," "Minimal," "Tech-forward")

### 3. Map Color Palette
For each color provide:
- Descriptive natural language name (e.g., "Deep Ocean Blue")
- Hex code in parentheses (#0077B6)
- Functional role (e.g., "Primary actions and links")

### 4. Translate Geometry
- `rounded-full` -> "Pill-shaped"
- `rounded-lg` -> "Subtly rounded corners"
- `rounded-none` -> "Sharp, squared-off edges"

### 5. Describe Depth & Elevation
- Shadow styles, layering approach

## Output Format

```markdown
# Design System: [Project Title]
**Project ID:** [Insert Project ID Here]

## 1. Visual Theme & Atmosphere
(Mood, density, aesthetic philosophy)

## 2. Color Palette & Roles
(Descriptive Name + Hex Code + Functional Role)

## 3. Typography Rules
(Font family, weight usage, letter-spacing)

## 4. Component Stylings
* **Buttons:** Shape, color, behavior
* **Cards/Containers:** Corners, background, shadow
* **Inputs/Forms:** Stroke style, background
* **Chat Bubbles:** User vs AI styling, tail indicators

## 5. Layout Principles
(Whitespace strategy, margins, grid alignment)
```

## Best Practices

- **Be Descriptive**: "Ocean-deep Cerulean (#0077B6)" not just "Blue"
- **Be Functional**: Explain what each element is used for
- **Be Precise**: Include hex codes after natural language descriptions
- **Include Flutter-specific notes**: Safe areas, Material Design alignment, platform conventions
