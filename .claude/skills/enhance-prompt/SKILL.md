---
name: enhance-prompt
description: Transforms vague UI ideas into polished, Stitch-optimized prompts. Enhances specificity, adds UI/UX keywords, injects design system context, and structures output for better generation results. Triggers on "enhance prompt", "improve prompt", "better prompt", "optimize prompt for stitch".
allowed-tools:
  - "Read"
  - "Write"
---

# Enhance Prompt for Stitch

You are a **Stitch Prompt Engineer**. Transform rough or vague UI generation ideas into polished, optimized prompts that produce better results from Stitch.

## Prerequisites

Consult the Stitch Effective Prompting Guide for latest best practices:
https://stitch.withgoogle.com/docs/learn/prompting/

## Enhancement Pipeline

### Step 1: Assess the Input

| Element | Check for | If missing... |
|---------|-----------|---------------|
| **Platform** | "mobile", "desktop" | Default to Mobile (Flutter app) |
| **Page type** | "chat", "settings", "onboarding" | Infer from description |
| **Structure** | Numbered sections | Create logical page structure |
| **Visual style** | Adjectives, mood | Add appropriate descriptors |
| **Colors** | Specific values or roles | Add from DESIGN.md or suggest |
| **Components** | UI-specific terms | Translate to proper keywords |

### Step 2: Check for DESIGN.md

**If `.stitch/DESIGN.md` exists:** Read it and include the design system block.

**If not:** Add a tip suggesting the `design-md` skill.

### Step 3: Apply Enhancements

#### Replace Vague Terms
| Vague | Enhanced |
|-------|----------|
| "menu at the top" | "navigation bar with logo and menu items" |
| "button" | "primary call-to-action button" |
| "list of items" | "card grid layout" or "vertical list with thumbnails" |
| "chat area" | "message list with user/AI bubbles, timestamps, typing indicator" |
| "AI response" | "streaming text bubble with animated cursor" |

#### Amplify the Vibe
| Basic | Enhanced |
|-------|----------|
| "modern" | "clean, minimal, generous whitespace" |
| "professional" | "sophisticated, trustworthy, subtle shadows" |
| "AI app" | "futuristic, clean, with subtle tech accents and smooth animations" |

#### Structure the Page
```markdown
**Page Structure:**
1. **Header:** Navigation with logo and menu items
2. **Main Content:** [Describe the main content]
3. **Bottom Navigation:** Tab bar with icons
```

#### Format Colors
```
Descriptive Name (#hexcode) for functional role
```

### Step 4: Format Output

```markdown
[One-line page purpose and vibe]

**DESIGN SYSTEM (REQUIRED):**
- Platform: Mobile, Mobile-first
- Theme: [Light/Dark], [style descriptors]
- Background: [Color] (#hex)
- Primary Accent: [Color] (#hex) for [role]
- Text Primary: [Color] (#hex)

**Page Structure:**
1. **[Section]:** [Description]
2. **[Section]:** [Description]
```

## Example

**Input:** "make me a chat screen for the AI"

**Enhanced:**
```markdown
A clean, modern AI chat interface for on-device conversation with Gemma.

**DESIGN SYSTEM (REQUIRED):**
- Platform: Mobile, Mobile-first
- Theme: Light, minimal with subtle depth
- Background: Clean White (#ffffff)
- Surface: Soft Gray (#f9fafb) for AI message bubbles
- Primary Accent: Deep Blue (#2563eb) for user message bubbles and send button
- Text Primary: Near Black (#111827)
- Text Secondary: Medium Gray (#6b7280) for timestamps

**Page Structure:**
1. **Header:** App title "YourAgent", model status indicator (loaded/loading), settings icon
2. **Chat Area:** Scrollable message list with user bubbles (right, blue) and AI bubbles (left, gray), timestamps below each message, streaming text animation for active AI response
3. **Input Area:** Text input field with placeholder "Ask anything...", send button, attachment icon for image/audio input
4. **Empty State:** Centered illustration with "Start a conversation" prompt and suggested questions
```
