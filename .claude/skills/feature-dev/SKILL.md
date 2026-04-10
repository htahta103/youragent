---
name: feature-dev
description: Systematic feature development workflow for Flutter + Gemma apps. Use when implementing new features, building screens, adding functionality, wiring up Gemma integration, or any development requiring multiple files. Triggers on "build feature", "implement", "add functionality", "develop", "create feature", "build this", "add screen", "create component", "wire up".
---

# Feature Development

Systematic 4-phase workflow for implementing features in this Flutter + Gemma project.

## Phase 1: Discover

**Goal**: Understand what needs to be built.

1. Read the feature request or ticket
2. Identify which layers are affected: UI, services, providers, models
3. List acceptance criteria
4. If unclear, ask the user — don't guess

## Phase 2: Explore

**Goal**: Understand existing code and patterns.

1. **Pattern scout**: Before creating any new file, find the closest existing sibling
   - New screen? Find an existing screen, mirror its structure
   - New provider? Find an existing provider, copy the pattern
   - New service? Follow the existing service conventions
2. **Reuse audit**: Search `lib/` for existing utilities, widgets, and helpers
   - Don't create a new widget if one already exists
   - Don't duplicate business logic across services
3. Read key files identified during exploration

## Phase 3: Implement

**Goal**: Build the feature.

### Step 0: Plan before coding

1. List files to create/modify
2. Determine build order: models -> services -> providers -> UI
3. Flag risks (breaking existing behavior, memory impact for Gemma features)

### Implementation rules

1. **Models first**: Create/update Freezed data classes
2. **Services second**: Business logic, Gemma integration
3. **Providers third**: Riverpod state management
4. **UI last**: Screens and widgets that consume providers

### Code quality

- Follow existing patterns — mirror the closest sibling file
- Use `const` constructors where possible
- No `print()` — use `debugPrint()` or proper logging
- No hardcoded strings in UI
- Handle all `AsyncValue` states: loading, error, data

### Build verification (mandatory)

After implementation, run:
```bash
flutter analyze
dart format lib/ test/
flutter test
```

**3-attempt cap**: If build fails 3 times on the same issue, stop and ask for help.

## Phase 4: Verify

**Goal**: Confirm the feature works correctly.

1. **Requirements check**: Review acceptance criteria — every item must have code
2. **Cross-file consistency**: Imports, naming, provider registration all aligned
3. **Pattern adherence**: New files mirror existing siblings
4. **No leftover artifacts**: No `TODO`, no commented-out code, no unused imports

## Self-Correction Rules

| Rule | If Violated |
|------|------------|
| Scout for siblings before new files | Stop, find existing pattern, mirror it |
| Check for existing utilities first | Stop, search lib/ for what you need |
| Check requirements before claiming done | Revisit criteria checklist |
| Green build before claiming done | Run flutter analyze, fix failures |
| Read a file before editing it | Read first, then edit |
