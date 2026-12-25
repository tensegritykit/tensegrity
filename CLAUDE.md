# The Sort Station — Project Context

## What this is
Marketing website for **The Sort Station**, a new home organizing company serving the DFW (Dallas–Fort Worth) area. Single-page landing site + booking flow. New company, no existing brand assets beyond what's defined below.

## Vibe / Design Direction
**A bit chic and warm.** Not corporate-cold, not cutesy-rustic. Confident and calm, with warmth coming through color and type rather than clutter or heavy decoration. Avoid generic "AI-default" design cliches (e.g. cream + terracotta + high-contrast serif combos) — this brand should feel intentional, not templated.

## Brand System

**Colors** (final):
- `#2C3E50` — navy. Primary text/headlines, nav, primary CTA buttons. Acts as the site's only "dark" anchor (no separate near-black needed).
- `#F6F3EC` — off-white. Primary background.
- `#6E7F5C` — sage. Secondary accent — section backgrounds, icons, secondary buttons, step markers.
- `#D9A69C` — blush. Sparing accent only — backgrounds, borders, hover states, decorative details. **Do not use as text color** — fails contrast against the off-white background.

**Fonts** (final):
- **Newsreader** (serif) — headlines and body copy. Calm, warm, editorial.
- **Space Grotesk** (sans) — nav, UI chrome, labels, buttons, form fields. Carries a slightly structured "systems/labels" feel that ties into the organizing concept.

**Conceptual thread**: home organizing = labels, systems, tags. Where it fits naturally (service tags, UI labels), lean into that motif rather than generic icon-card design. Don't force it everywhere.

## Site Structure

Single scrolling page. Sections in order:
1. **Hero** — headline with a text animation (style TBD at build time) + before/after slider (use clearly-illustrative stock photos for now, swap for real job photos later)
2. **Our Services** — Closets/Pantries/Kitchens, Whole-Home Organizing, Moving Prep & Unpacking. Photo-led layout (not icon cards), each with a small label-tag motif and concrete bullet examples of what's included, not just a vague description.
3. **How It Works** — numbered step sequence (in-person vs. virtual consultation format still TBD — placeholder copy for now). Doubles as the trust-builder section since there are no testimonials yet (new company).
4. **About Us** — real content provided by client, ready to use.
5. **Gallery** — placeholder/stock images for now.
6. **Book a Consultation** — the CTA and primary conversion path. Booking backend (calendar integration, availability logic, email notifications) is being spec'd separately — build the frontend form/UI now with mock/static behavior; wire up real booking logic later.

**Nav**: Our Services · How It Works · About Us · Gallery · **Book a Consultation** (styled as a distinct filled button, not a plain link). Collapses to hamburger on mobile with the Book a Consultation button staying visible outside the collapsed menu.

## Tech Stack
- Next.js (App Router) + TypeScript + Tailwind CSS
- Deployed on Vercel
- Booking backend (when built): Vercel serverless functions, Google Calendar API (OAuth2, personal Gmail), Resend for email, Google Maps Places Autocomplete for address — **not in scope for this phase**

## Project Conventions
- `app/` — routes and pages. `app/page.tsx` should stay thin — just compose section components in order, no layout/markup logic living directly in the page file.
- `app/api/` — serverless API routes (reserved for booking endpoints, not yet implemented)
- `components/` — UI components (Hero, ServiceCard, HowItWorks, AboutUs, Gallery, BookingForm, Nav, Footer, etc.)
- `lib/` — shared logic, helpers (reserved for booking/calendar logic later)
- Functional components, typed props, no `any`
- Mobile-first responsive — booking flow especially must work cleanly one-handed on phone

**Modular architecture — this matters for this project specifically:**
- One component per file, one clear responsibility each. Each landing-page section (Hero, Services, HowItWorks, AboutUs, Gallery, BookingForm) is its own self-contained component — no giant single-file page.
- Break sections down further where it helps: e.g. `Services` composes multiple `ServiceCard` instances rather than repeating markup inline; `HowItWorks` composes `StepItem` components.
- Shared/repeated UI (buttons, section headings, tags/labels, the nav CTA) should be small reusable components in `components/ui/`, not copy-pasted per section — this site reuses the same button style and label-tag motif across several sections, so extract those early rather than after duplication piles up.
- Keep content (copy, service list, step list) separate from layout where reasonable — e.g. a `data/services.ts` or similar array of service objects that `Services` maps over, rather than hardcoded JSX per card. Makes future edits (new service, copy change) a data change, not a markup change.
- Favor composition and clear prop interfaces over deeply nested logic in one component — the goal is that any single file can be opened, understood, and edited in isolation without needing to trace through the rest of the codebase.

## Current Phase
**Frontend build only.** Build out all sections above with the finalized brand system, using stock/placeholder content where real content isn't ready yet (see Site Structure notes per section). Booking form should exist visually and structurally but does not need real calendar/email integration yet — that's a separate follow-up phase.

## Still Undecided (don't block on these — use sensible placeholder/defaults and flag with a `// TODO:` comment)
- In-person vs. virtual consultation format (affects How It Works copy)
- Pricing visibility (shown vs. fully consult-driven) — default to no pricing shown
- Working hours for the booking calendar
- Contact info placement (phone/email in header vs. footer) — default to footer only for now
- Domain (not yet acquired)
