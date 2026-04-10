---
name: planning
description: Plan and break down Flutter + Gemma feature implementation into phased, actionable steps. Use when building features that span multiple files, require architectural decisions, or need coordination between UI and AI layers. Triggers on "plan", "break down", "phases", "roadmap", "how should I build", "architecture planning".
---

# Planning

Lightweight planning workflow for Flutter + Gemma features.

## Phase 1: Understand

1. Read the feature request
2. Identify scope:
   - **S** (small): Single file, bug fix, copy change — no plan needed
   - **M** (medium): 2-5 files, single module — quick plan
   - **L** (large): Cross-module, new service + UI + state — full plan
3. If S scope: skip planning, go straight to implementation

## Phase 2: Explore Existing Code

1. Search for similar existing features
2. Identify reusable components, providers, services
3. Note patterns to follow

## Phase 3: Clarify

Ask questions for anything underspecified:

| Category | Questions |
|----------|-----------|
| Scope | Which screens? What's in vs out? |
| AI integration | Cloud or on-device? Which model size? |
| Data flow | New models needed? Provider structure? |
| Edge cases | Empty states? Error states? Offline? |
| Platform | iOS + Android? Web too? |

Don't skip this. Present questions as a numbered list. Wait for answers.

## Phase 4: Design Phases

Break the feature into phases. Each phase should be:
- **1-2 hours** of work maximum
- **Independently verifiable** (can test after completing)
- **Ordered by dependency**: models -> services -> providers -> UI

### Typical patterns

**Feature with Gemma integration:**
1. Data models (Freezed classes)
2. Gemma service (inference, streaming)
3. Riverpod providers (state management)
4. UI screens and widgets
5. Polish (loading states, error handling, animations)

**UI-only feature:**
1. Widget components
2. Screen composition + providers
3. Polish

**New Gemma capability (function calling, RAG, etc.):**
1. Service layer implementation
2. Provider integration
3. UI to exercise the capability
4. Error handling and edge cases

## Phase 5: Output

Create a plan summary:

```markdown
# Feature: {Name}

## Goal
{One sentence}

## Phases
| # | Name | Files | Description |
|---|------|-------|-------------|
| 1 | {name} | {count} | {what it does} |
| 2 | {name} | {count} | {what it does} |

## Key Decisions
- {Decision with reasoning}

## Risks
- {Risk and mitigation}
```

## Rules

- Each phase: 1-2 hours max
- Deliverable at end of each phase
- Place risky work early (Gemma integration before UI polish)
- Don't over-plan S/M scope work
- Models -> Services -> Providers -> UI (always this order)
