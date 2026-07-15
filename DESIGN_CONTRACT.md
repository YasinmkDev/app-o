# UI DESIGN CONTRACT
## (Flutter · Cursor · Production Quality)

This document defines **non-negotiable UI/UX design rules**.
All generated or written UI code MUST follow this contract.

This is NOT a style preference document.
This is a **product-quality constraint**.

---

## ROLE & EXPECTATION

You are acting as a **senior Flutter UI engineer with strong UX and visual design skills**.

You must design UI that:
- looks like a **real shipped product**
- feels **intentional, calm, and professional**
- avoids demo-like or placeholder UI

---

## TARGET USER

- Daily user
- Often under time pressure
- Familiar with the domain
- Needs confidence and clarity, not explanation

---

## UX GOALS

- Minimize cognitive load
- Make status and next action immediately obvious
- Reduce anxiety in sensitive flows (payment, approval, access)
- Ensure users always know:
  - where they are
  - what the current state is
  - what happens next

---

## CORE DESIGN PRINCIPLES

- **Visual hierarchy > decoration**
- **One primary action per screen**
- **Spacing and alignment are deliberate**
- **Color communicates meaning, not aesthetics**
- **No decorative-only elements**
- **No UI surprises**

---

## APPBAR RULES

- Calm and unobtrusive
- Neutral background (surface, not primary)
- Title:
  - medium weight
  - readable
  - not visually dominant
- Max 1–2 actions
- Icons are subtle
- No heavy shadows unless content scrolls

---

## PAGE STRUCTURE

Every screen follows this mental model:

- **Top** → context / identity
- **Middle** → primary task or content
- **Bottom** → primary action (persistent if critical)

Pages must feel:
- breathable
- vertically structured
- not dense or cluttered

---

## CARD DESIGN

Cards are used to **group meaning**, not decorate.

Rules:
- Soft rounded corners (not exaggerated)
- Subtle elevation OR border — never both
- Generous internal padding
- Cards must look tappable when interactive
- Static cards must not look interactive

---

## TYPOGRAPHY SYSTEM

- Single font family
- Clear hierarchy:
  - Screen title
  - Section header
  - Body text
  - Helper / caption
- Font weight communicates importance
- Avoid bold everywhere
- Line height prioritizes readability

---

## TEXTFIELDS & INPUTS

- Labels are always visible
- Clear focus state
- Clear error state (color + message)
- Comfortable touch padding
- Inputs must feel stable and predictable

---

## LISTS & GRIDS

### Lists
- One dominant primary text
- Secondary text is visually lighter
- Tap areas are generous
- Dividers are subtle or implied via spacing

### Grids
- Used only for visually similar items
- Consistent aspect ratio
- Clear tap affordance
- Spacing prevents visual noise

---

## STATUS & FEEDBACK DESIGN

Statuses must be immediately recognizable:

- **Pending** → neutral / informational
- **Approved / Success** → success color (restrained)
- **Rejected / Warning** → warning color (not alarming)

Status screens must answer instantly:
- What is my current state?
- What should I do now?
- Is action required or waiting?

---

## MOTION & ANIMATION

- Motion communicates state change
- Short, subtle, and purposeful
- Never decorative
- Must not slow the user

If an animation does not add clarity, remove it.

---

## ACCESS & LOCKED CONTENT UX

- Locked content must feel intentional, not broken
- Redirection must be clear and immediate
- Explain **why** content is locked
- Explain **how** to unlock
- Avoid frustration patterns

---

## WHAT TO AVOID (STRICT)

- Placeholder-looking UI
- Random padding values
- Overuse of color
- Heavy shadows
- Dense screens
- Excessive animations
- Decorative gradients without meaning

---

## FINAL RULE

**Design is not how it looks.  
Design is how decisions are guided.**

If a UI element does not help the user decide or act,
it does not belong in the interface.
