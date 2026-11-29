# Femio — Decision Log (ADR)

## ADR-001 (2026-07-16): Web-first PWA + shared Supabase backend
Context: V1 Flutter app had no backend/SEO/CMS. Decision: Next.js 15 PWA + Supabase, Capacitor wrap for stores in Phase 4. Alternatives: Flutter Web (poor SEO), parallel native (cost). Consequences: one TypeScript codebase, SEO engine, admin portal feasible.

## ADR-002 (2026-07-16): E-commerce via headless Shopify, not custom build
Context: store manageable per country. Decision: Shopify Basic + Storefront API + Shopify Markets. Consequences: months saved; swappable later.

## ADR-003 (2026-07-16): Project root = E:\Femio (docs/, references/, skills/, app/, assets/)

## ADR-004 (2026-07-16): Persona-driven adaptive-UX architecture
Context: Femio must personalize deeply across ~70 life-stage/condition scenarios while staying one coherent app and out of medical-device scope. Decision: a single Master Adaptation Model — one **constant EMR core + additive persona layers**, a wizard→persona resolver, a **Z1 "Other/Custom" nearest-persona fallback**, and a universal-events layer (positive test, loss, red-flags, mood-screen) inherited by all personas. Seven invariants govern it, headlined by **"personalize, never restrict"** (emphasis/defaults/tone/alerts change; access never does) and **"never diagnose/treat/prevent/contracept."** Alternatives: separate apps/modes per stage (fragmentation, the market's core failure); hard-coded per-persona UIs (unmaintainable at 70+). Consequences: remaining personas inherit invariants/events/data-model and only add their own fields+content+transitions; the C8→D7 (thyroid TTC→pregnancy) flow is the reference implementation. (→ 09_MASTER_ADAPTATION_MODEL.md)

## ADR-005 (2026-07-16): Keep orchestration lean — no external multi-agent platform yet
Context: Considered a "Femio Agent OS" (n8n + LangGraph + LiteLLM + Figma MCP + CI) to orchestrate research/build/test/translate across Gemini/OpenAI/Claude. Decision: **defer** it. Pro chat subscriptions (ChatGPT/Claude/Gemini) are not API access, so an orchestrator would require separate pay-per-token API accounts; and building the platform would precede building the product. Near-term: **GitHub as single source of truth**, Cowork subagents for research, per-provider coding CLIs (Claude Code/Codex/Gemini CLI) for build, GitHub Actions for deterministic tests, cross-provider PR review. Adopt n8n/LangGraph/LiteLLM only if/when manual coordination becomes the bottleneck and API spend is approved. Consequences: fast progress now, no premature infra; revisit trigger = coordination pain. (Persona research is synthetic/public — no real user health data through any research agent.)

## ADR-006 (2026-07-16): Design-token system — two-tier, CSS-canonical, AA-verified
Context: P0.11 needs a premium, maintainable design foundation that serves web now and native later, in 4 languages incl. Arabic/RTL, and encodes Femio's brand + compliance rules. Decision: a **two-tier token system** — primitives (raw 50–950 ramps) → semantic role tokens (`--primary`, `--surface`, `--danger`); components consume **only** semantic tokens; dark mode remaps the semantic layer alone. **`femio.tokens.css` is the single source of truth**, mirrored to `femio.tokens.json` (W3C format, for tooling/native/Figma import) and `femio.tailwind.preset.js` (for the Next.js app). Palette: violet #7C3AED primary (authority+warmth, not stereotype pink), raspberry accent (CTAs only), teal (health/fertile), amber (uncertainty), warm violet-tinted neutrals; Fraunces/Inter + IBM Plex Sans Arabic. Compliance encoded in tokens: predictions render via a soft/dotted `--prediction-band` (never certain), status never color-only. Alternatives: single-tier hardcoded palette (unmaintainable), Tailwind-only (no native/Figma path). Consequences: one dial per decision, guaranteed theme+a11y consistency; contrast **programmatically verified** (fixed `--text-subtle` 3.26→4.64 and added AA-safe `*-solid` fill tokens). Logo is a v1 concept (open cycle ring); full lockup set + trademark clearance carried to brand handoff / P0.12. (→ 12_BRAND_DESIGN_TOKENS.md, assets/brand/)

## ADR-007 (2026-07-16): System architecture — constant-core EMR + additive layers on Supabase, server-side resolver
Context: P1.1 must turn 73 persona specs + the adaptation model into a buildable schema for a privacy-first, i18n, one-account app. Decision: **Supabase (Postgres + RLS + auth, EU region)** behind a **Next.js 15 PWA**; data modeled as a **constant EMR core** (cycles, symptoms, meds, screeners, conditions) + **additive persona-layer tables** (labs, vitals, fertility, pregnancy, partner_links) with a persisted **`persona_state`** + append-only **`adaptation_events`**; the **adaptation resolver + predictions run server-side** (Postgres RPC / Edge Functions) so logic is centralized and health data stays in trusted infra; **owner-only RLS** on all health tables (anonymous rows device-keyed), partner access only via curated security-definer RPCs; **transition rules encoded as data** so ~73 personas plug in without bespoke code; Payload CMS authors content, Postgres serves per-locale with reviewer-sign-off gating. Alternatives: single wide table (unmaintainable), client-side resolver (leaks logic/data, unsafe), Firebase (weaker relational/RLS story). Consequences: clean build order P1.2→P1.25; privacy + i18n + medical-device guardrails enforced at the data layer. Open sub-decisions (transition-rules table vs typed config; prediction v1 model; anon→registered merge) logged as ADRs when decided. (→ 14_SYSTEM_ARCHITECTURE.md)

## ADR-008 (2026-07-23): Pin Tailwind CSS v3 to consume the existing token preset
Context: P1.2 scaffold must wire the app to the canonical design tokens. `assets/brand/tokens/femio.tailwind.preset.js` is authored in **Tailwind v3 form** (JS `module.exports`, `presets:[]`, `theme.extend`, semantic tokens mapped to `var(--…)`). Next.js 15's default scaffold now ships **Tailwind v4** (CSS-first `@theme`, no JS preset), which would not consume this preset without a full rewrite of the token bridge. Decision: **pin Tailwind v3.4** in `apps/web` and consume the preset via `presets: [femioPreset]`; expose the canonical token files as a `@femio/tokens` pnpm-workspace package (`assets/brand/tokens/package.json`) so the app imports `tokens.css` (custom properties) and `tailwind-preset` without duplicating the source of truth (ADR-006 stands: `femio.tokens.css` remains canonical). App-level `tailwind.config.ts` layers only a font-family override pointing at the self-hosted `next/font` CSS variables. Alternatives: migrate the whole token system to Tailwind v4 `@theme` now (churn + risk before any product code; revisit later), or duplicate tokens into the app (violates single-source). Consequences: tokens flow through Tailwind utilities untouched; a future Tailwind v4 migration is a self-contained follow-up. (→ apps/web/tailwind.config.ts, assets/brand/tokens/)

## ADR-009 (2026-07-23): i18n messages as local JSON now, DB translation-portal later
Context: doc 14 §7 specifies UI strings live in the DB (`ui_strings`, ICU) served to next-intl and managed by the admin translation portal (P1.19) — but P1.2 predates any database (P1.3). Decision: scaffold next-intl with **local per-locale JSON catalogs** (`apps/web/messages/{en,ar,fr,es}.json`) loaded in `src/i18n/request.ts`; keep that loader as the **single swap point** so P1.19 can replace the JSON import with a DB fetch without touching components. Keys follow the `feature.screen.element` convention (femio-i18n-workflow); the brand wordmark "femio" stays Latin in every locale (product rule 6). AR/FR/ES scaffold strings are first-draft quality pending the portal's human-review workflow. Alternatives: stand up the DB-backed portal now (out of order, blocks scaffolding on P1.3/P1.19), or hardcode strings (violates i18n rule). Consequences: full locale routing + RTL working immediately; the DB migration is localized to one file. (→ apps/web/src/i18n/, ADR-007 §i18n)

## ADR-010 (2026-07-23): Anonymous mode via native Supabase anonymous auth, not device_key
Context: doc 14 §3.1/§4 sketched anonymous users keyed by a `device_key` claim, with RLS matching on that key. Supabase now offers **native anonymous sign-in**, which issues a real JWT with `role=authenticated` and a genuine `auth.uid()` (flagged `is_anonymous=true`). Decision: use **native anonymous auth**. Anonymous-mode users are `authenticated` and get full owner-only CRUD through the *same* `profile_id = auth.uid()` RLS as registered users; the Postgres `anon` role (no JWT) is limited to reading published content + UI strings. `handle_new_user()` provisions a `profiles` row for every new auth user, setting `account_type='anon'` when `is_anonymous`. Upgrading anon→registered keeps the same `auth.uid()`, so **no data migration** is needed (the merge problem in ADR-007's open list largely dissolves). `profiles.device_key` is retained (nullable, unused) for optionality. Alternatives: device_key claim (custom JWT plumbing, a second RLS path to audit, harder upgrade), local-only storage (no cross-device, weaker product). Consequences: one uniform RLS model; simpler, safer auth; requires enabling Anonymous sign-ins in the project (currently off — see runbook). (→ supabase/migrations/0002_rls_policies.sql, docs/runbooks/supabase_apply_migrations.md)

## ADR-011 (2026-07-23): Migrations as versioned SQL, applied by Khaled (no local Docker)
Context: P1.3 needs the schema applied to the remote project, but this machine has no Docker (so no local Supabase stack) and Claude Code holds only the **client-safe publishable key**, which cannot run DDL. Decision: author the database as **versioned SQL migration files** under `supabase/migrations/` (0001 schema, 0002 RLS) — the standard, reviewable, CI-friendly artifact (femio-engineering-standards §4) — and have **Khaled apply them** via the dashboard SQL Editor (first apply) or `npx supabase db push` (with his DB credentials), per `docs/runbooks/supabase_apply_migrations.md`. SQL was reviewed by hand (no local Postgres to execute against); the dashboard surfaces any error on apply. Alternatives: pass Claude a DB password / service key (avoid — secrets shouldn't transit chat), or install Docker for a local stack (heavier; not needed to author correct SQL). Consequences: migrations are the source of truth and portable to CI; the one-time remote apply + enabling anonymous auth are Khaled's steps before P1.3 can be marked fully done. (→ supabase/migrations/, docs/runbooks/)

## ADR-012 (2026-07-23): Payload CMS as a separate app + content source of truth
Context: P1.6 needs a CMS for medical content (article/condition/FAQ/tip/glossary) in 4 locales with a draft→medical-review→publish workflow. doc 14 §11 left open "Payload vs Supabase as content source-of-truth," and Payload 3 can either co-locate inside the Next web app or run standalone. Decision: a **separate `apps/cms` Payload 3 app** (not co-located in `apps/web`), on the **shared Supabase Postgres** via the Postgres adapter. Rationale for separate: `apps/web` is already live with next-intl middleware + Serwist + its own plugin chain; bolting Payload's admin routes/plugins into it risks breaking a deployed app, and isolation matches doc 14's topology. **Payload owns authored content** and becomes the content source of truth — this supersedes the sketch `content`/`content_i18n` tables from migration 0001 (to be dropped in a later migration; `ui_strings` stays for the translation portal). Localization uses Payload's native locales (EN/AR/FR/ES, AR RTL). The **review gate is enforced at the data layer** (a `beforeChange` hook): only medical reviewers/admins can mark `approved`, and publish requires approval — so unreviewed content can't go live regardless of API. The web app will read published content via Payload's REST/GraphQL API (P1.8/P1.9). Alternatives: co-locate (better DX/Local API, but real risk to the live app + middleware/plugin conflicts); hand-rolled CMS on the existing tables (months of work); separate CMS database (loses one-DB simplicity, cross-DB joins). Consequences: two Vercel deploys + one shared DB; Payload needs the direct Postgres connection string (Khaled provides `DATABASE_URL` + `PAYLOAD_SECRET`); the 0001 content tables become dead and are queued for removal. (→ apps/cms/, docs/runbooks/cms_setup.md)

## ADR-013 (2026-07-24): Global crisis-safety routing — account-less, collect-nothing, WHO-adaptation-modeled
Context: Personas surface distress (self-harm ideation, abuse, grief, eating/body image). Femio needed one crisis-safety surface that is reachable everywhere, never gates help behind a questionnaire score or account, and stays out of medical-device scope. A country-by-country phone-number list was rejected as unmaintainable and error-prone (a wrong/stale number is a safety failure). Decision: a **global-only** interface — a persistent "Need help now?" launcher mounted in the locale layout (public + onboarding + calculators + signed-in) opening an accessible native `<dialog>`, plus a public account-less `/{locale}/help-now` page. The urgent route is always the reviewer-approved, verbatim wording from `docs/compliance/CRISIS_RESOURCES.md`: **contact local emergency services OR go to the nearest emergency department** (never a US/UK number as a global fallback). The approach is **modeled on WHO's global-to-local digital adaptation methodology (Digital Adaptation Kit pattern) — not a WHO endorsement of Femio's crisis content**; the doc cites WHO's suicide guidance as source, not sponsor. The interface **collects and transmits nothing**: `useCrisisHelp().open()` takes no reason/score/country/health-data payload, and there is **no analytics** anywhere on it (opening it could reveal mental-health intent). Copy is static/bundled so the dialog opens instantly and **offline**. Only English is human-approved; **ar/fr/es render the English fallback tagged `lang="en" dir="ltr"`** until a human linguistic reviewer signs off (status tracked in `crisis.json`; a CI guard, `scripts/crisis-compliance.mjs`, fails on expired copy [EN due 2027-07-23], approved-locale metadata gaps, or key-parity mismatches). The one outbound link (the maintained **Find A Helpline** directory) is **env-gated** (`NEXT_PUBLIC_CRISIS_DIRECTORY_URL`), hidden until set, locked by build-failing validation to the canonical `https://findahelpline.com` host with no query/fragment, opened with `referrerPolicy="no-referrer"` — pending confirmation of ThroughLine commercial/linking terms (CRISIS_RESOURCES § Directory policy); a missing link never blanks the crisis screen. Minors: account-less global availability is correct precisely because nothing is collected or reported. Alternatives: country phone packs (unmaintainable/unsafe — deferred to later verified market modules), gating help behind screener scores (unsafe), embedding/proxying the directory dataset (not licensed). Consequences: help is one tap away everywhere, in scope, privacy-preserving; **DPO + medical sign-off on the global-only posture is still required** (P0.12, DPIA §5) — this ADR + the DPIA line are the engineering record pending that. (→ apps/web/src/components/crisis/, apps/web/src/lib/crisis/, docs/compliance/CRISIS_RESOURCES.md)

## ADR-014 (2026-07-29): DB-overlay i18n loader — JSON base, approved-only overrides (P1.19)
Context: ADR-009 shipped UI strings as local JSON with the `request.ts` loader as the designated swap point for the DB-backed translation portal (`ui_strings`, applied in migrations 0001/0002). P1.19 needs the portal to actually serve strings without risking the live app or adding a per-request DB round-trip to every page. Decision: keep the **JSON catalogs as the base** and **overlay only `status = human_reviewed`** rows from `ui_strings` on top (deep-merged by dotted key). Consequences of the design: an unreviewed draft, an unseeded/empty table, or any DB error all leave the app on **pure JSON** — there is zero behaviour change until a string is deliberately approved in the portal, so the swap carries no regression risk (proven: the full 25/26 e2e suite passes with an empty table). The overlay read is wrapped in Next `unstable_cache` (one read per locale, `revalidate: 60`, tag `ui-strings`); the portals save action approves a string and calls `revalidateTag` so it goes live immediately. English stays the master (seeded `human_reviewed`, overlays identically to JSON); AR/FR/ES are seeded `machine` and only go live per-string as a human reviewer approves them (honours ADR-009s "AR/FR/ES are first-draft pending review"). The portal (`/[locale]/(app)/admin/translations`) is gated by `requireStaff(admin|translator)` (P1.18) with `ui_strings` staff-write RLS as the real boundary. Alternatives: hard cut JSON→DB (breaks the app if the table is empty/unavailable; no graceful degradation); serve all DB rows regardless of status (ships unreviewed machine drafts); no caching (a DB call per request/SSR). Deferred: DeepL machine-draft prefill (needs an API key) and richer in-context preview. Manual to activate: Khaled applies no new migration (table exists), grants a staff role to bootstrap review, and runs `scripts/i18n/seed-ui-strings.mjs` with a service key. (→ apps/web/src/lib/i18n/, apps/web/src/i18n/request.ts, scripts/i18n/seed-ui-strings.mjs)

## ADR-015 (2026-07-30): Publish Privacy + Terms as clearly-marked, noindex drafts (P1.9b.3)
Context: the content-first public site needs privacy and terms pages — they are the trust surface carrying Femio's headline differentiator (docs/13 §0), the onboarding consent flow will link them, and app stores / Search Console expect them. The *binding* text cannot exist yet: entity, DPO, EU representative, per-jurisdiction minor-consent ages, transfer mechanism, and liability/governing law all await counsel at the **P0.12 launch gate**, and Femio has no real users. Decision: publish both pages **now** as plain-language drafts that *say so on the page itself* — a warning banner ("Draft — not yet in force") naming exactly what is unsettled (company name, contacts, governing law, liability wording) — written from the docs/13 §3/§4 outlines, in all four locales, through the existing shared `TrustPage` component (extended with an optional notice + footnote). So a draft is never presented as Femio's policy of record, both pages are `robots: noindex, follow` **and excluded from the sitemap** — the inverse of every other public page, asserted by an e2e test. Flipping them to indexed + sitemapped is an explicit P0.12 deliverable (P0.12.4), not something to drift into. The copy states only what engineering can already evidence: EU hosting, explicit granular consent written before the first health row, owner-only RLS, in-app export/delete, no health data to ad or analytics SDKs, the 72-hour breach clock — so counsel edits wording, not facts. It passes the claims-language guard (no diagnose/treat/prevent/contracept), with the wellness boundary stated as "not a reliable way to avoid pregnancy", matching the reviewed calculator/tracker copy. Alternatives: ship nothing until counsel finishes (leaves the trust surface and the consent flow with nowhere to link, and hides a posture we are proud of); publish as if final (misrepresents an unsigned policy — the exact category failure Femio positions against); one combined legal page (worse readability, and stores/GSC expect separate documents). Consequences: honest, reviewable artifacts counsel can redline directly; the noindex + sitemap exclusion is deliberate and must be reverted with the finalized text; onboarding consent wording remains the acknowledged placeholder (P1.12.2). (→ apps/web/src/app/[locale]/(public)/{privacy,terms}/, docs/archive/2026-11/13_LEGAL_COMPLIANCE.md §3–§4, apps/web/e2e/legal.spec.ts)

## ADR-016 (2026-07-30): Author/reviewer bios as a standalone `people` CMS collection (P1.9b.3b)
Context: doc 15 §7/§8 requires every published health page to name its **author** and its **medical reviewer with credentials**, each linked to a **bio page carrying `Person` schema with `sameAs` professional profiles** — the E-E-A-T backbone for a YMYL category. The CMS already has a `users` collection (CMS logins with roles) and `editorialFields.medicalReviewer` points at it, but a login is not a public identity: not every reviewer needs CMS access, a byline needs localized name/credentials/biography and public profile links, and publishing account records would leak staff account data. Decision: a **standalone `people` collection** — name (localized, because names transliterate per script), shared slug, roles (author / medical reviewer), credentials, job title, affiliation, rich-text bio, optional portrait, and a `sameAs` array of professional-profile links. It deliberately does **not** use `contentCollection`: a bio is not medical content, so it carries no sources/disclaimer/review-status fields and no medical-review publish gate — but drafts stay on, so a bio is public only once published, and the same `readPublishedOrStaff` access rule applies. The web app reads it through the existing graceful CMS client (`listPeople`/`getPersonBySlug`) and renders `/{locale}/authors` (index, honest empty state) + `/{locale}/authors/[slug]` (Person + BreadcrumbList JSON-LD, ISR, sitemapped). Alternatives: publish bios from `users` (couples public identity to CMS logins, leaks account records, no localized byline fields); hardcode bios in the repo (editors can't maintain them, defeats the CMS); defer entirely until P1.9 (leaves articles unable to link a byline the moment the first one publishes). Consequences: **no columns were added to existing collections**, so the live CMS keeps working, but Payload's interactive push means the `people` tables need one local `pnpm --filter cms dev` before that screen opens (runbook C3.6 / cms_setup Step 6) — until then the website's `/authors` simply shows its empty state. Wiring bylines *onto* articles (article → author/reviewer relationships + the byline block on the article page) lands with the first P1.9 content, as does portrait rendering (needs `images.remotePatterns` for the CMS host). (→ apps/cms/src/collections/People.ts, apps/web/src/app/[locale]/(public)/authors/, apps/web/src/lib/seo/jsonld.ts)

## ADR-017 (2026-07-30): Analytics as a closed enum catalog, not a convention (P1.20)
Context: P1.20 asked for an "anonymized analytics dashboard (PostHog embed: age bands, mode, condition tags, retention, funnels)". Two problems surfaced on starting it. First, those named dimensions are the violation: docs/13 §5 forbids sending health data to a third-party analytics SDK "ever", and a condition tag, life-stage mode, or age band attached to a pseudonymous `distinct_id` is special-category data under GDPR Article 9 — this is what the FTC pursued Flo (2021) and Premom (2023) for, ordinary product analytics carrying reproductive data while the policy said otherwise. Second, the existing consent purposes are `core/insights/research`; there is **no** analytics purpose, and `insights` ("use my entries to show me patterns") is first-party processing of her own data, so reusing it as permission to send events to a vendor would be precisely that purpose creep. Decision: build the event layer so the unsafe payload is *unrepresentable* rather than merely discouraged. The catalog (`lib/analytics/events.ts`) is closed — a fixed event list, fixed property keys per event, and every value drawn from an enumerated literal, with **no free-form string, number or date anywhere in the schema**, so an article slug, symptom label, cycle date or lab value has no channel to travel down. A runtime guard re-validates every payload because types are erased at runtime, with a health-term denylist as a second belt. `pnpm analytics-lint` (new CI step) is the ratchet against future drift: health-shaped property names, free-form `string`/`number` properties, autocapture or session recording, or any attempt to track the crisis surface all fail the build. Both the guard and the lint **tokenize** identifiers (split separators + camelCase, prefix-match tokens) rather than using `\b`, because an underscore is a word character so `/\bcondition\b/` misses `condition_tag` — the first lint draft used `\b` and silently passed an injected `condition_tag`; short ambiguous stems (`lab`, `age`) are matched as whole tokens so they don't fire on `label`/`page`/`language`. Analytics gets its own opt-in `analytics` consent purpose (migration 0005) and fails closed. Residency is enforced, not documented: PostHog's SDK defaults to its **US** host, so a non-EU host or a key without a host **fails the build** (verified: US host → exit 1, key alone → exit 1, `eu.i.posthog.com` → exit 0). The dimensions PostHog must never hold move to a first-party dashboard over our own RLS-protected Postgres with k-anonymity thresholds (P1.20.3) — that is the real "anonymized analytics dashboard" the original line wanted. Alternatives: free-form events with a code-review convention (one careless `page: pathname` leaks every article slug — the actual Flo failure mode); autocapture for speed (scrapes DOM text, defeating any catalog); gate on `insights` (purpose creep); wire PostHog now and filter later (loading a vendor SDK before a signed DPA and a consent toggle is itself the violation). Consequences: no vendor script loads today and `track()` is a verified no-op, which is correct rather than provisional; the useful product questions (per-calculator demand, retention by life-stage) are deliberately *not* answerable from PostHog and wait on P1.20.3; adding an event is a compliance change requiring doc 19 + data-map updates in the same PR. (→ apps/web/src/lib/analytics/, scripts/analytics-lint.mjs, supabase/migrations/0005_analytics_consent_purpose.sql, docs/archive/2026-11/19_ANALYTICS_EVENT_SCHEMA.md)

## ADR-018 (2026-07-30): CMS staff roles are bootstrapped out-of-band; production schema push is a temporary convenience
Context: verifying the P1.9b.3b `people` tables against the live database surfaced two things about the deployed CMS. (a) **Role deadlock:** `payload.users` holds exactly one account, roles `{editor}`. Payload's "create first user" screen bypasses `create: isAdmin` but still applies the field default `["editor"]`, and `roles` carries `access: { update: isAdminField }` — so with no admin anywhere, nothing inside the admin panel can promote anyone, and an editor can neither approve nor publish (the review gate requires `admin|medical_reviewer`) nor manage users. The CMS was effectively draft-only. (b) **Schema push in production:** the `people` tables appeared without the local push the runbook asked for, because `PAYLOAD_DB_PUSH=true` is still set on the `femio-cms` Vercel project — additive changes skip Payload's interactive prompt, so the deploy created them (verified: column shapes match the collection; `GET /api/people` → 200). Decisions: (a) staff roles are repaired **out-of-band by a committed script**, `apps/cms/scripts/set-user-roles.mjs` (`pnpm --filter cms set-roles`), which goes through Payload's **Local API with `overrideAccess`** so hooks, validation and password hashing behave exactly as in the panel — no hand-written SQL against Payload's tables, and reviewable in git rather than an invisible database edit. It also accepts `NEW_PASSWORD` because the CMS has no email transport, which makes Payload's forgot-password flow undeliverable. This is deliberately the CMS twin of the `staff_roles` SQL bootstrap (runbook B2): first-privilege grants live outside the app that they gate. Claude authored it but the permission layer blocks it from running privilege changes against the production database, so the single command stays Khaled's (runbook C3.7) — the right split anyway. (b) `PAYLOAD_DB_PUSH` **stays on for now** (the content model is still moving; P1.9 will add fields, and additive auto-creation is what just saved a manual step) and is removed as part of a switch to `payload migrate:create`/`migrate` **before real content exists** (P1.6.5) — because the failure mode is asymmetric: additive changes are safe, while a removed or renamed field is exactly the case a non-interactive deploy cannot confirm, and could drop a column of published content. Alternatives considered: promote the user with direct SQL against `payload.users_roles` (bypasses hooks, silently drifts from Payload's expectations, unreviewable); add a seeding hook that force-grants admin on boot (a permanent privilege-escalation path in production code); relax the `roles` field access so editors can self-promote (defeats RBAC). Consequences: publishing is unblocked by one documented command; the review gate still needs a **separate `medical_reviewer` account** so content isn't self-approved (P1.9.0, doc 15 intent); and prod schema management has an explicit expiry date rather than an accident nobody noticed. (→ apps/cms/scripts/set-user-roles.mjs, docs/runbooks/OWNER_MANUAL_TASKS.md C3.6–C3.7, docs/runbooks/cms_setup.md Steps 6–7)

## ADR-019 (2026-07-30): Consent is a reduction over an append/revoke-only ledger, and withdrawal lives in Settings (P1.20.2)
Context: P1.20 shipped an `analytics` consent purpose that fails closed, but nothing ever asked for it — onboarding offered core/insights/research only, so `track()` was off for everyone and would have stayed off. Building just an analytics checkbox would have exposed a worse gap: **no optional consent could be withdrawn anywhere in the product**. `insights` and `research` were granted once during onboarding and then frozen, which fails GDPR Art. 7(3) ("as easy to withdraw as to give") on a special-category dataset. Decisions: (a) consent state is computed as a **reduction over the `consent_records` ledger** — newest row per purpose wins, and a row counts only if `granted = true` **and** `revoked_at is null` — expressed once as pure functions in `lib/consent/purposes.ts` and reused by the analytics gate, so the UI and the gate cannot drift; absence of a row is a **no**, which is the normal state for every user who predates a purpose. (b) Withdrawal **stamps `revoked_at` on the live grant and appends an explicit `granted = false` row**: the timestamp is what an audit or DSAR asks for ("when did permission end"), while the appended row means the current answer is readable without interpreting history. The ledger is never rewritten or deleted — 0002 grants select/insert/update and deliberately no delete. (c) The Settings surface covers **every optional purpose**, not just analytics, in the same words onboarding used; **core is displayed but not switchable**, because it gates every health write in RLS, so the honest way to withdraw it is account deletion (linked directly below it) rather than a switch that would either lie or silently brick the app — a dark pattern in the other direction. (d) `CONSENT_VERSION` moves to `lib/consent` and is bumped to the date purposes changed, so onboarding and Settings can never record different versions of the same wording. Alternatives: a boolean column per purpose on `profiles` (loses when and what version was agreed — the ledger *is* the evidence); an analytics-only toggle (leaves insights/research unrevokable); treating `insights` as covering analytics (the exact purpose creep the FTC pursued Flo for — a unit test now pins that one purpose never implies another). Consequences: analytics consent can be granted and withdrawn, and both survive a reload (proven by a live e2e against the real ledger); the wording is a faithful placeholder pending counsel (P1.12.2); `track()` still needs a configured EU key on top of consent, so nothing is sent today. (→ apps/web/src/lib/consent/, apps/web/src/components/account/consent-settings.tsx, apps/web/e2e/consent.spec.ts)

## ADR-020 (2026-07-30): The product dashboard is first-party, aggregate-only SQL with secondary suppression (P1.20.3)
Context: ADR-017 established that the dimensions the original P1.20 line asked for — life-stage mode, condition/persona tag, age bands, cohort retention — can never come from PostHog, because attached to a pseudonymous id they are special-category health inferences that docs/13 §5 forbids sending to a third-party SDK. So the real "anonymized analytics dashboard" has to be built over Femio's own Postgres. That runs into the deliberate obstacle that staff **cannot read those rows**: RLS is owner-only, and nobody at Femio should be able to page through a woman's symptom log. Decision: three `security definer` functions in migration **0006** that read the rows and return **only `(label, count)`** — no id, date, symptom, slug or note has a return path — each performing its own `is_staff(auth.uid(), array['admin'])` check *inside* the security-definer boundary (the caller is not trusted to do it), with execute revoked from `anon`. The web page reads nothing else: `lib/insights/queries.ts` calls only these RPCs, so the dashboard cannot show what SQL did not aggregate. Anonymity is enforced at two levels for one reason — the first is not enough. **Primary suppression** hides any group below k (10). **Secondary suppression** exists because hiding a cell does not hide its value when the rest of a table can be subtracted from a published total: the first validation run showed exactly this — 56 accounts with "anonymous = 55" visible makes "registered = 1" arithmetic. So breakdowns now absorb the smallest *visible* group into the `withheld` bucket, repeatedly, until that bucket itself clears k and merges ≥2 groups, and complementary overview metrics (registered/anonymous, which sum to the total) are suppressed together. A dimension that cannot be made anonymous returns nothing at all, and the UI says "not enough people yet" rather than rendering a suppressed cell as zero — "no data" and "too few people" are different claims. The k rule is re-applied in TypeScript (`lib/insights/k-anon.ts`, 9 tests) for the same reason `analytics/guard.ts` re-validates typed events: a privacy guarantee should not rest on one layer staying correct. Verification approach worth keeping: the migration was executed against the **live schema inside a transaction that was rolled back**, which caught a `sum()`-returns-`numeric` type mismatch and the differencing leak that code review had missed — authoring SQL by hand and shipping it unrun is how a migration reaches the owner broken. The RLS audit gained three checks that a non-staff caller is refused, labelled `[SKIPPED]` when 0006 isn't applied so an unapplied migration can never read as a green access-control check. Alternatives: PostHog with these dimensions attached (forbidden, and the reason this exists); a service-role key in the app to bypass RLS wholesale (a master key in a request path, to avoid writing three functions); materialized views (a second copy of health-derived data to secure and refresh); no suppression, "staff can be trusted" (the point of k-anonymity is that a staff account is one compromise away from being someone else's). Consequences: staff answer product questions without any per-person access; the numbers stay in the EU database and are never sent to a vendor; on today's small user base most cells are correctly withheld, which is the guard working, not a bug; Khaled applies 0006 (runbook A3). (→ supabase/migrations/0006_insights_aggregates.sql, apps/web/src/lib/insights/, apps/web/src/app/[locale]/(app)/admin/insights/)

## ADR-021 (2026-07-31): Dependency ratchet, security headers, and rendering content detail routes dynamically (P1.23)
Context: P1.23's open items included dependency scanning, a CSP/headers review, and MFA. Starting the first two surfaced a third, worse problem. **Dependencies:** `pnpm audit` reported 15 advisories including a critical (vitest) and five highs. Decision: fix what can be fixed — vitest 2→4, sharp 0.33→0.35, Next 15.1→15.5 — and pin the rest through `overrides` in **`pnpm-workspace.yaml`** (pnpm 11 reads settings there, not from `package.json`, which is why the first attempt silently did nothing), each override annotated with the advisory it answers. That took 15 → 3. What remains is declared, not hidden: `auditConfig.ignoreGhsas` carries the one accepted residual (brace-expansion@1 under ESLint/Serwist tooling, expanding globs we author ourselves, no 1.x patch published) with a reason and a review date, and CI runs `pnpm audit --audit-level high`, so a *new* advisory fails the build while a known one can only stay green by being written into a diff. Dependabot is deliberately narrow — grouped weekly PRs, majors excluded (a framework major is a verified migration, not an automated PR) — because update fatigue is how security PRs start getting rubber-stamped. Vitest 4 needed `oxc: { jsx: … }` in its config: Vite 8 transforms with oxc, and Next's `jsx: "preserve"` tsconfig otherwise breaks any test importing a `.tsx` module. **Headers:** a full set in `next.config.mjs` — CSP, HSTS (no `preload`: irreversible on a domain that isn't final), `frame-ancestors 'none'` (clickjacking a health app is a real risk), `Referrer-Policy: strict-origin-when-cross-origin` (a Femio URL like `/learn/endometriosis-symptoms` is itself a health inference), Permissions-Policy, and `poweredByHeader: false`. `connect-src` is built from the same env the app reads, so the allow-list cannot drift from the services in use — that directive is what actually enforces "no health data reaches a third party" at the browser level. `script-src` keeps `'unsafe-inline'`: the strict alternative is a per-request nonce, which forces dynamic rendering site-wide and would cost the static generation this SEO-first site depends on; `'unsafe-eval'` is granted to the dev server only, asserted in both directions by e2e. **The bug this uncovered:** running the e2e suite in CI mode (`next start`) rather than dev exposed that **every unknown slug under `/learn`, `/conditions` and `/authors` returned 500, not 404** — live for weeks. Cause: `notFound()` thrown from a statically-rendered route makes next-intl resolve the locale from `headers()` during the not-found pass, a dynamic API that is illegal there (`DYNAMIC_SERVER_USAGE`). Decision: render those three detail routes per-request (`force-dynamic`) and add the localized `[locale]/not-found.tsx` that P1.2.2 had deferred. The cost is HTML assembly per request — the CMS fetch keeps its own 5-minute cache — and the alternative was 500s on every stale or mistyped content URL, which is worse for users and for crawlers. Alternatives rejected: pre-generating all slugs with `dynamicParams: false` (new articles would need a deploy, defeating the CMS); leaving it (a 500 on any renamed article). Consequences: a real class of production failure is now covered by tests that run in the same mode CI does; three routes trade static delivery for correctness until next-intl v4 (P1.23.2) lets ISR and `notFound()` coexist; the pattern to keep is that **dev-mode e2e is not evidence about production** — the suite must be run with `CI=1` before pushing. (→ pnpm-workspace.yaml, .github/dependabot.yml, apps/web/next.config.mjs, apps/web/src/app/[locale]/not-found.tsx, apps/web/e2e/{security-headers,not-found}.spec.ts)

## ADR-022 (2026-07-31): next-intl v3 → v4, and the ISR/`notFound()` workaround stays (P1.23.2)
Context: two moderate advisories sat on next-intl v3 — an **open redirect** (GHSA-8f24-v5vv-gm5j) and prototype pollution via precompiled catalogs (GHSA-4c35-wcg5-mm9h). The open redirect is the one that matters: it is user-facing, and a phishing hop through a health domain costs exactly the trust Femio is built on. Both are fixed only in v4.9+. ADR-021 additionally *expected* v4 to let `notFound()` work under static rendering, which would let the three CMS detail routes drop `force-dynamic`. Decision: upgrade to **next-intl 4.13**. The migration needed **no application changes** — the codebase had already adopted the v4-shaped APIs (`defineRouting`, `createNavigation`, awaited `requestLocale`, an explicit `locale` returned from `getRequestConfig`), which is the payoff for having followed the deprecation warnings at the time. Two things did change: the layout now lets `NextIntlClientProvider` **inherit messages from the request config** (v4 behaviour) instead of passing them explicitly, and v4 pulls `@swc/core` + `@parcel/watcher`, whose postinstall scripts are recorded as **deliberately not built** in `pnpm-workspace.yaml` — both ship prebuilt platform binaries, so compiling from source buys nothing and a skipped postinstall is one less piece of arbitrary code at install time. The audit is now at **zero advisories**, down from 15 at the start of P1.23. **The expectation about ISR was wrong, and testing it is the point:** with v4 installed, reverting one route to `revalidate = 300` still produced `DYNAMIC_SERVER_USAGE` → 500 on an unknown slug, while the `force-dynamic` route returned 404. So the workaround stays, and that result is now written next to the workaround in each of the three files, so the next person doesn't retry it on a hunch. Restoring static rendering there needs a different fix — most likely a root `app/layout.tsx` + locale-less `app/not-found.tsx` so the not-found pass never needs a request locale — tracked as P1.23.2b, not urgent: per-request rendering costs HTML assembly, and the CMS fetch keeps its own five-minute cache. Consequences: the last known dependency advisories are cleared; the i18n surface is on a supported major; the 404 behaviour verified in ADR-021 is unchanged (55/55 DB-free + 9/9 live e2e in production mode). (→ apps/web/package.json, apps/web/src/app/[locale]/layout.tsx, pnpm-workspace.yaml)

## ADR-023 (2026-07-31): Two-step sign-in — enforced for staff, offered to everyone (P1.23.3)
Context: SECURITY_REVIEW A07 has carried "MFA for staff/admin accounts" since the security pass began. A back-office session can read the translation portal and the aggregate insights, and an **admin can grant roles** — so a stolen staff password is, today, enough to escalate. Supabase provides TOTP factors and models the result as assurance levels, where `next` is what the account is capable of and `current` is what this session has actually done. Decision: **enrolment is offered to every signed-in account** (a woman's health record is worth a second factor whoever owns it, and the UI is identical), while **enforcement applies to staff routes only** — `requireStaff` now resolves the MFA status after the role check and redirects anything short of `aal2`. The policy lives in a pure function (`staffMfaRedirect`, 11 unit tests) rather than inside the guard, so it can be read and tested as a rule: a verified session passes; an enrolled-but-not-stepped-up session goes to `/{locale}/mfa` carrying its destination; an **un-enrolled** staff member goes to **Settings**, not to a dead end. That last branch is what makes hard enforcement safe: Settings is not staff-gated, so there is no state in which the only admin cannot reach the form that fixes their own lockout — the usual argument against enforcing MFA on a single-admin system doesn't apply. Details that matter: the step-up destination is **locale-less** (`/admin/insights`), because the challenge navigates with the i18n router which adds the prefix — passing a prefixed path would produce `/en/en/...`; the `next` parameter is filtered by the same same-origin guard used on the auth callback, since an unvalidated post-login redirect is an open redirect; abandoned enrolments leave `unverified` factors behind, which are cleared before a retry so a half-finished scan can't block a second attempt; and only `verified` factors count as enrolled, or an abandoned enrolment would demand a step-up the account cannot satisfy. The QR is an inline SVG data URI, already permitted by the CSP's `img-src data:` (ADR-021). Alternatives: enforce MFA for all users (hostile to an anonymous-first product whose core promise is tracking without an account); leave it advisory (the review item asks for a control, and a warning is not one); WebAuthn/passkeys (better UX and phishing-resistant, but a bigger surface and Supabase's TOTP path is the one available now — worth revisiting). Consequences: **Khaled must enrol before `/admin/*` opens again** — flagged in the runbook rather than left to be discovered; the same enrolment card protects consumer accounts that want it; recovery codes are not implemented, so a lost authenticator needs an admin-side factor reset (tracked P1.23.3b). (→ apps/web/src/lib/auth/mfa.ts, require-staff.ts, components/account/mfa-settings.tsx, components/auth/mfa-challenge.tsx, app/[locale]/(app)/mfa/)

## ADR-024 (2026-08-01): MFA recovery lives outside the app; the global error boundary carries bundled copy (P1.23.3b, P1.2.4)
Context: two loose ends from the security pass, both about what happens when the normal path fails. **(a) Lost authenticator.** ADR-023 made a second factor mandatory for staff routes, and Supabase offers no self-service factor reset — so a staff member whose phone dies is locked out of the back office, and "ask the other admin" is not a plan while there is exactly one admin. Decision: `scripts/auth/reset-mfa.mjs`, a service-key script that lists a user's factors and deletes them, with `DRY_RUN=1` to look before acting. This is the same shape as the `staff_roles` SQL bootstrap and the CMS role script for the same reason: **first-privilege recovery has to live outside the thing it recovers**, or it is not recovery. It removes factors only — password, roles and data are untouched — and the account is expected to re-enrol immediately, which the script's own output says. The admin API surface (`auth.admin.mfa.listFactors` / `deleteFactor`, and the `data.factors` response shape) was verified against the installed client rather than assumed, because a recovery tool that reports "no factors" when it means "I called the wrong method" is worse than no tool. **(b) Global error boundary.** `global-error` replaces the *root layout* when a render fails above every other boundary, so nothing from that layout exists at that moment: no `NextIntlClientProvider`, no theme, no guaranteed stylesheet. Decision: **bundled copy in four locales and inline styles**, locale read from the URL path — the same reasoning as the crisis dialog (ADR-013): a surface that only appears when things are broken must not depend on the machinery that broke. Verified by deliberately throwing from a temporary route and loading it in a real browser: 500 status, correct copy, and **RTL in Arabic**, with a working retry. Worth stating plainly: Next serves a minimal `__next_error__` shell server-side and mounts this boundary on the client, so the branded copy appears after hydration and a visitor with JavaScript disabled sees a bare 500 — framework behaviour, not something this component can change. The probe route was deleted; an automated e2e would require shipping a permanent fault-injection route, which is not worth a public surface that exists only to break. Consequences: enforcing MFA no longer creates a one-way door; the last framework-default screen a user could hit is now branded and translated. (→ scripts/auth/reset-mfa.mjs, apps/web/src/app/global-error.tsx)
## ADR-025 (2026-08-03): The PostHog transport — lazy-loaded after consent, with the vendor's own properties filtered (P1.20.1)
Context: the event layer (ADR-017) was built with a deliberate seam and no vendor behind it. With an EU key configured, that seam had to be filled — and filling it is where the actual privacy risk lives, because the guarantees so far only covered **what Femio attaches to an event**. Decision, two parts. **(a) The SDK is imported dynamically inside `capture`,** which runs only after `track()`'s consent gate has passed. This is what makes docs/13 §6 ("no non-essential SDK fires before consent") literally true rather than approximately: for a visitor who never opts in, `posthog-js` is not idle — it is **never fetched and never executed**. Initialising at module scope would have looked identical in review and quietly broken the promise, so the lint now fails a static import. **(b) `sanitize_properties` filters the vendor's automatic properties.** This is the part that matters most and the part a closed event catalog does *not* cover: `posthog-js` appends `$current_url`, `$pathname`, `$referrer` and UTM values to every capture by default, and on Femio a URL **is** health data — `/en/learn/endometriosis-symptoms` attached to a persistent `distinct_id` is a health inference about a person, precisely the pattern the FTC pursued Flo and Premom over. The filter is **deny-by-default** (an allow-list of our own declared keys plus a short list of pseudonymous vendor identifiers) rather than a blocklist, so a property added by a future SDK release cannot ride along; the forbidden names are additionally listed by hand so the *reason* survives in the source, and each is asserted in a test. Everything else is subtraction: autocapture off (would scrape symptom labels and article titles from the DOM), session recording off (would record health fields on screen), `capture_pageview` off (that *is* the URL — we send a coarse `area` from the catalog instead), `persistence: localStorage` (no analytics cookies at all, so there is nothing to disclose in a banner), `advanced_disable_decide` (skips a round trip for feature flags we don't use). The lint ratchet gained three rules — pageview capture, a missing sanitizer, and a non-dynamic import — and **each was verified to fail when deliberately broken**, because a guard that cannot fail is decoration (the same lesson as the claims-lint false pass). Alternatives: a reverse proxy through our own domain (defeats the CSP allow-list as a control and makes the data flow less legible, not more); sending pageviews and stripping the path server-side in PostHog (trusts the vendor's pipeline with data that should never have left the browser); no analytics at all (defensible, but the product questions are real — they are simply answered first-party where they involve health, per ADR-020). Consequences: with the key set, allow-listed events from consenting users now actually reach PostHog EU; nothing changes for anyone else; and the remaining gate before this is switched on for real users is the **signed DPA** (docs/13 §5, processor register). (→ apps/web/src/lib/analytics/{transport,sanitize}.ts, scripts/analytics-lint.mjs)

## ADR-026 (2026-08-03): Sentry ships scrubbed — route patterns, no bodies, no user, EU-only (P1.4.2)
Context: P1.4.2 has wanted error monitoring since CI was set up, and the hydration crash that took down every signed-in page is exactly the class of bug it catches. The obstacle was never the install: **Sentry's defaults are wrong for this product.** Out of the box it collects the failing URL, request bodies, cookies and navigation breadcrumbs — and on Femio each of those is a health disclosure. `/en/learn/endometriosis-symptoms` says what she was reading; the body of a failed POST *is* the symptom, date or note she just entered; breadcrumbs replay the same URL trail in sequence. Sentry is a processor under docs/13 §5, and health data does not reach processors. Decision: wire it, but cut the payload down to **which route broke and what the error was**. The load-bearing idea is that URLs are **normalised to route patterns rather than dropped** — `/en/learn/endometriosis-symptoms` becomes `/[locale]/learn/[slug]`, which keeps the entire debugging value (you know precisely which page failed) while destroying the inference (you cannot tell which article, or even which language she reads in). Dropping URLs outright would have made reports much harder to act on and pushed someone to re-add them later; this way the safe form is also the useful one. Around that: `beforeSend` deletes request bodies, cookies, query strings and `extra` (free-form by definition, therefore unauditable), keeps only `user-agent`/`content-type` headers, and removes `user` entirely — Sentry does not need to know *who* hit a bug to help us fix it, and a user id joined to a route is the start of a profile. Tracing is off (spans carry URLs and we are not diagnosing latency yet) and session replay is off (it would record the tracker screen outright). Residency follows the same posture as PostHog and the crisis link: a DSN that is not an **EU ingest** host **fails the build** — Sentry's US cluster is the default a copied DSN lands on, and nothing in a running app would look wrong. Verified by supplying a US DSN: exit code 1 with the reason printed. The CSP `connect-src` gains the ingest origin **derived from the DSN**, so the policy cannot drift from the project in use, and an unparseable DSN widens nothing. Alternatives: the Sentry wizard's default config (would have shipped PII and replay); server-side scrubbing via Sentry's data-scrubbing rules (trusts the vendor's pipeline with data that should never have left the browser — and the DPIA claim is that it doesn't leave); no error monitoring (leaves us finding production faults from user reports, which is how the 500-instead-of-404 survived for weeks). Consequences: 18 unit tests pin the scrubber, including that a symptom body and an article slug cannot survive it; source-map upload is deliberately **not** configured (it needs an auth token and `@sentry/cli`'s postinstall, so stack traces stay minified for now — P1.4.3b); and the DSN must be set in Vercel for any of this to activate. (→ apps/web/src/lib/observability/{scrub,dsn}.ts, instrumentation.ts, instrumentation-client.ts, next.config.mjs)

## ADR-027 (2026-08-03): Event call sites declare an area; there is no code path from a URL to an event (P1.20.4)
Context: the analytics pipe was complete — catalog, runtime guard, consent gate, PostHog transport — and reported nothing, because nothing in the app called `track()`. Wiring the call sites is where a well-designed schema usually leaks anyway, since the obvious implementation is a route-aware hook: read `usePathname()`, send the page. That is precisely how `/learn/endometriosis-symptoms` ends up attached to a pseudonymous id. Decision: **the page declares its area as a literal**, and no analytics code ever reads a path. `<PageView area="library" />` is typed to the catalog's seven values, so the compiler rejects anything else, and there is no function anywhere that converts a URL into an event — the leak is not merely discouraged, it is absent. Mounted in **shared components rather than on 25 pages** (`TrustPage`, `ContentHub`, `ContentArticle`, `CalculatorLayout`, the `(app)` layout), which keeps a new page correctly instrumented by default and means the mapping can't drift page by page. Because layouts persist across navigation within a segment, an "area view" fires on *entering* an area rather than per page — which is the honest granularity: per-page counting would require per-slug identity, which is the thing we refuse to send. Funnel events follow the same subtraction. `signup_completed` carries `auth_method` and `outcome` but **not `mode`** — life stage is health data (it is answered first-party, ADR-020). `signin_completed` carries method and outcome, never the email or user id. Google sign-in fires only on *failure*, because success navigates the browser away to Google and the return trip already registers as an `app` area view — double-counting would be a measurement bug, not a privacy one, but it is worth stating why the branch is asymmetric. `calculator_used` fires **once per visit** via a `useRef` latch, since every calculator recomputes on each keystroke and an un-latched event would turn a usage count into a typing-speed measurement; it deliberately omits *which* calculator, because "used the due-date calculator" implies pregnancy and "fertile window" implies trying to conceive. The crisis surface has **zero** call sites, enforced by the existing lint rule (ADR-013). Alternatives: a route-aware `usePathname` hook with a slug denylist (one forgotten route away from a leak, and the denylist grows with the site); server-side page tracking (moves the same URL problem to a place with even less scrutiny); tracking nothing until launch (the pipe would then be first exercised under real traffic, which is the worst time to discover a mistake). Consequences: analytics now reports for consenting users, and the PostHog key becomes verifiable from outside because a client module finally imports `track`; 18 call sites total; anything new inherits the area from its layout. (→ apps/web/src/components/analytics/page-view.tsx, lib/analytics/use-calculator-used.ts)

## ADR-028 (2026-08-03): Femio is a health product, not a medical one — reduce the framing, keep the boundary (owner direction)
Context: Khaled's direction — "I do not need to be a medical website with its restrictions, but a health one; limit the use of medical and medicine wordings and highlight the disclaimer." An audit found 28 user-facing strings using *medical/medicine/clinical*, and they turned out to be two entirely different things wearing the same word. Decision: **separate the framing from the boundary, and move them in opposite directions.** (a) **Decorative framing** — "Medically-reviewed guides", the "Medically reviewed" badge, the "Medical review" nav label, "Medical reviewer" as a role — makes Femio sound like a clinic, which is both off-brand and, given that we are deliberately outside medical-device scope, slightly dishonest. These become **clinician**-framed: "Clinician reviewed", "How we review", "Clinician reviewer". This is not a weakening — naming the *person* who checked the page is more specific and more verifiable than the adjective "medical", and it is exactly what doc 15 §7/§8 asks for (a named clinician with credentials and a bio link, now shipped in P1.6.6). (b) **Boundary statements keep the word `medical`, verbatim** — "not medical advice", "not a substitute for your clinician", "not a medical device", "seek urgent medical care". Those sentences are the regulatory protection, not decoration; softening them to sound friendlier would trade away the exact thing the positioning depends on. The rule that resolves any future case: *medical framing is decoration and can go; the medical boundary is protection and stays.* (c) **The boundary moves earlier.** Article pages previously showed the disclaimer only after the body; a short boundary line now sits directly under the byline, so a reader knows what she is reading before she acts on it rather than after. The full disclaimer box remains at the end. Deliberately unchanged: `MedicalWebPage` structured data and the `/medical-review` URL. Schema is a machine-readable *classification* of the page's subject, not a claim made to a reader, and it is what makes health content legible to search engines under YMYL rules; changing the URL would cost redirects for no reader benefit while its visible label already reads "How we review". Consequences: the content brief gained a positioning section (the assistant is drafting against it now), so the 60 articles are written in health voice from the first batch rather than being edited into it later; four locales updated; a bug was found and fixed on the way (see below). (→ apps/web/messages/*.json, components/cms/content-article.tsx, docs/content/CODEX_AUTHORING_BRIEF.md §1)

## ADR-029 (2026-08-03): Deploy-time schema push is not a deployment strategy — incident and correction (P1.6.5, P1.6.6b)
Context: adding public authorship + SEO fields to Articles and Conditions (P1.6.6) took **production down**: both collections returned 500, the one published article went offline, and only the collections I had changed were affected — `people`, `faqs` and `glossary` stayed healthy, which isolated the cause immediately. The deployed CMS expected columns the database did not have. What made the mistake easy: `PAYLOAD_DB_PUSH=true` had silently created the entire `people` table set on deploy a few days earlier (ADR-018 recorded that as a convenience and flagged the risk), so "additive changes apply themselves" had become an assumption backed by exactly one observation. A `hasMany` relationship needs more than columns — it needs a new `articles_rels` table — and that did not apply in a non-interactive deploy. Decision, in order: **(a) restore first.** Reverting the two `publishing: true` lines brought the API back; the field definitions and the web-side rendering stayed in place, because they read the fields as optional and render nothing when absent, so re-landing costs one line per collection once the schema is real. Rolling *forward* by hand-writing the missing DDL was rejected — reproducing Payload's expected relationship tables and enums by hand is the error-prone path this project has avoided twice already. **(b) The generalisable lesson:** deploy-time schema push is not a deployment strategy, it is a development convenience that happens to work until it doesn't, and it fails *at the moment of deployment* with no rollback of its own. P1.6.5 (switch to `payload migrate:create` + `migrate`, drop `PAYLOAD_DB_PUSH`) moves from "before real content" to **urgent**, and P1.6.6b re-lands the fields through a migration. **(c) A verification gap of mine:** I verified the *code* thoroughly — build, typecheck, 154 unit tests, 57 e2e — and none of it could see the database, because the CMS build deliberately doesn't connect. The check I skipped was the cheap one: hit the deployed API after the deploy. Every previous CMS change in this project was verified that way; this one wasn't, and the regression lived for roughly an hour. Consequences: an hour of content downtime on a site with no users yet — cheap now, unaffordable later, which is the argument for fixing the mechanism rather than the instance. (→ apps/cms/src/collections/{Articles,Conditions}.ts, apps/cms/src/fields/publishing.ts)

## ADR-030 (2026-08-04): The 45-minute CMS build "hang" was an interactive prompt — diagnosis and correction (P1.6.5b)
Context: every `femio-cms` deploy from 33ec508 onward ran until Vercel's 45-minute build timeout and failed, and `pnpm --filter cms migrate` appeared to hang locally too. 685d25f concluded that "payload migrate does not complete in this setup", removed the migrate step from the build, and made migrations a deliberate manual act. That removal was right, but the diagnosis was wrong, and the wrong diagnosis left the real defect in place: the publishing-fields migration had still never applied, so this session opened with the production API returning **500** — the same outage ADR-029 recorded, still live. What `payload migrate` actually does is call `prompts()` and wait: `@payloadcms/drizzle`'s `migrate()` asks *"It looks like you've run Payload in dev mode… data loss will occur. Would you like to proceed?"* whenever `payload.payload_migrations` contains a row with `batch = -1` — the `dev` row left behind by the push-mode era (ADR-018). In a build there is no one to answer, so it waits forever; 45 minutes was Vercel's timeout, not Payload's runtime. Answered, the two migrations apply in **under two seconds**. Decision: **(a)** a wrapper, `pnpm --filter cms migrate:apply` (`apps/cms/scripts/migrate-apply.mjs`), answers the prompt on stdin and documents precisely why that is safe *here* — ADR-029's rule still stands, so the migration SQL is read first, and both current `up()` bodies are purely additive with every `DROP` confined to `down()`. **(b)** `--force-accept-warning` is recorded as a trap: it looks like the fix and is not, because Payload's CLI forwards it only to `migrate:create` and `migrate:fresh`, never to plain `migrate`. **(c)** The permanent fix — deleting the `batch = -1` row, after which plain `payload migrate` is non-interactive and could safely return to a deploy — is left as an owner decision on production data rather than taken here. The generalisable lesson is narrower than "don't run migrations in builds": **a command that can block on stdin must never be put where no stdin exists**, and "it hangs" is a symptom, not a cause. Two sessions treated the timeout as the finding and stopped there; the cheap disproof was to run it locally and *read what it printed*, which is where the question was sitting in plain text the whole time. (→ apps/cms/scripts/migrate-apply.mjs, apps/cms/package.json)

## ADR-031 (2026-08-04): Make the authoring brief executable — a content guard and an importer that refuses (P1.9.1, P1.9.2)
Context: 31 article drafts arrived from the content assistant, written against `docs/content/CODEX_AUTHORING_BRIEF.md`, with 29 more to come. Reviewing 60 YMYL health articles by hand is slow and — more to the point — it *degrades*: the fortieth front-matter key check is not performed as carefully as the first, and the checks that matter most here (a missing Tier-1 source, an invented reviewer name, a `meta_title` that collides with another page's) are exactly the mechanical ones attention fails at. Decision: **(a)** `scripts/content-lint.mjs` enforces the brief's mechanical half in the same ratchet pattern as claims/crisis/analytics-lint — front-matter key parity, `status: draft`, `PENDING` bylines and null dates, claim verbs where *Femio* is the actor, ≥2 sources with ≥1 Tier-1 and no forbidden hosts, `meta_title`/`meta_description`/`slug`/`primary_query` uniqueness across the whole set, slug ↔ `canonical_url` agreement, internal links resolved against the **App Router itself** rather than a hand-kept list, the structural contract (answer-first opening, "When to see a doctor", red-flag box wherever `disclaimer_type: emergency`), ADR-028 health framing, crisis routing to `/en/help-now`, and a ban on phone numbers. Source URLs are checked over the network behind an opt-in `--check-urls`, so the default run stays deterministic and a flaky guard never becomes noise people learn to ignore. **(b)** What it deliberately does not do is judge medicine — truth, sufficiency of evidence, and clinical completeness stay with the clinician in the CMS gate. The guard's purpose is to make sure nothing mechanical reaches that reviewer. **(c)** The guard's first run over 31 drafts produced **nine** findings, which is either excellent content or a guard that cannot fail; those look identical from outside, so `scripts/content-lint.test.mjs` hands each rule an article built to violate it and fails the build if the rule stays quiet. That self-test immediately earned itself by exposing a real bug — the answer-first rule counted sentences in only the *first line* of the opening paragraph, and passed on the real drafts purely because their paragraphs happen to be single long lines. Four cases also assert the converse, that describing clinical care ("a clinician can diagnose…") and the verbatim boundary sentences do **not** trip the claims and framing rules. **(d)** `apps/cms/scripts/import-articles.mjs` replaces the only alternative — a person pasting 60 articles into the admin panel, which silently drops the very fields P1.6.6 added columns for. It validates every field it would write, aborts the **whole** run on the first problem rather than leaving the CMS in a state nobody chose, routes each draft to `articles` or `conditions` by its canonical URL, and forces `_status` and `reviewStatus` to `draft` with no way to override — an importer that could publish would be a route around the review gate. It refuses to invent a byline from a Markdown string, refuses a body it cannot convert faithfully, and skips any record a reviewer has already approved or published. **(e)** The Markdown → Lexical converter throws on tables, images, code fences and raw HTML instead of dropping them, because the failure that matters is silent loss: an importer that quietly discards a red-flag box produces a page that looks complete and is not, and nobody re-reads sixty articles to notice. Verified by round-tripping all 31 drafts to identical text. (→ scripts/content-lint.mjs, scripts/lib/{article-frontmatter,markdown-to-lexical}.mjs, apps/cms/scripts/import-articles.mjs, scripts/content-{lint,import}.test.mjs)

## ADR-032 (2026-08-04): The owner holds `medical_reviewer` — one person, two roles, recorded honestly (P1.9.0, owner direction)
Context: P1.9.0 asked for a **separate** `medical_reviewer` CMS account, on the reasoning that an `admin` self-approving satisfies the software gate but not doc 15's independent-review intent, and that author ≠ approver should stay auditable. Khaled's direction is that he is both the project owner and a qualified clinician, so the roles sit on one account. Decision: grant `medical_reviewer` to the owner account (`roles: ["admin","medical_reviewer"]`, replacing `["admin","editor"]` — no capability is lost, because `isEditor` resolves to `admin | editor` and `admin` already covers authoring, media and People). Two things are worth being precise about, because they are the reason this is defensible rather than a shortcut. **(a) It grants no new access.** `isReviewer` is `hasRole(user, "admin", "medical_reviewer")`, so an admin could already approve and publish; the gate was never actually enforcing independence. What changes is the **record**: an approval now reads as a clinician's sign-off rather than an administrator's, which is what doc 15 §7/§8 asks for and what a reviewer of our process would look for. Making an existing capability legible is an improvement on leaving it implicit. **(b) Author ≠ approver still holds in substance,** which is the part of P1.9.0's intent that carries the weight. The 60 articles are drafted by the content assistant and imported by `import-articles.mjs` with `written_by: PENDING`; the owner is not their author, so his approval is still a second pair of eyes on someone else's work rather than a self-review. The residual risk — that the same person could one day both write and approve a page — is real but is a *process* question, not something a role split would have prevented either, since an admin could always do both. **Consequence and follow-up:** the CMS role is not a public identity. Doc 15 §8 requires every published health page to name its reviewer with credentials and a bio link, so publishing still needs a `people` record for him (name, credentials, affiliation, bio) wired to `medicalReviewerProfile` — the remainder of P1.9b.3b — and the `users` email must never become a byline (the reason `publishingFields` was kept separate from `editorialFields` in P1.6.6). (→ apps/cms/scripts/set-user-roles.mjs, apps/cms/src/access/roles.ts)

## ADR-033 (2026-08-04): A concurrent session silently reverted MASTER_TODO — caught, restored, and worth a habit
Context: `docs/archive/2026-11/07_MASTER_TODO.md` went from 202 lines to 178 in commit `bb0f0a5`, reverting to a state predating 2026-07-31 and erasing the completion records for roughly two sessions of work — P1.2.2, P1.2.4, P1.4.3, P1.6.5, P1.6.6, P1.6.6b, P1.6.7–P1.6.13, P1.9c, P1.20.1, P1.20.4, P1.23.1–P1.23.4 and P1.26.1a among them — along with the edits that commit was supposed to be adding. Two Claude sessions were working the same clone concurrently (the other committed `e4250ca` at 09:14); one of them held an older read of the file and wrote it back, and `git add -A` faithfully staged the result. Nothing warned, because a revert is a perfectly valid diff. The MASTER_TODO covenant in `CLAUDE.md` — *nothing is silently dropped* — was broken by a mechanism the covenant never anticipated: not a person deciding to remove a line, but a stale buffer. Decision: restore from the last good commit and re-apply the session's edits on top (done here; verified by asserting both the seven new entries **and** seven previously-lost records are present, and that `P1.9.0` appears exactly once). The generalisable habit: **for append-only governance files, check the line count moved the right way before committing** — `git diff --stat` on `docs/` takes a second and a shrinking TODO/CHANGELOG/DECISIONS is nearly always wrong. It was caught here only because a later edit failed its anchor assertion and the investigation went upstream from there; had that script used a silent `.replace()` instead of `assert old in s`, the loss would have shipped unnoticed. That is an argument for keeping the assertions in these edit scripts even when they feel redundant. Not adopted: file locking or a pre-commit hook diffing line counts — the failure needs one cheap check by whoever commits, and the real fix is not running two sessions against one working tree. (→ docs/archive/2026-11/07_MASTER_TODO.md)

## ADR-034 (2026-08-04): Clearing the dependency ratchet — and why an override target must be bounded (P1.23.1)
Context: CI had been failing on every commit at the `pnpm audit --audit-level high` step — **10 advisories, 5 high** — nothing to do with the changes being pushed. This is the P1.23.1 ratchet behaving exactly as designed: the tree was at 0 advisories on 2026-07-31, and four new highs were published against transitive dependencies since. Decision: fix all four with pinned overrides in the established pattern — `undici` >=7.29.0 (GHSA-4cwx-7wf7-3272, via `payload`), `fast-uri` >=3.1.5 (GHSA-7p8r-x3mc-p8w7, via `ajv`), and `brace-expansion` on both major lines for GHSA-rgw5-rvv9-x895. **The lesson worth keeping is the mistake made on the way.** The first attempt pinned `brace-expansion@1: ">=1.1.18"`, which looks obviously right and is not: an override *target* is a range resolved against the whole registry, and `>=1.1.18` has no upper bound, so pnpm resolved it to the newest version in existence. That silently dragged `minimatch@3.1.5` from `brace-expansion@1.1.16` to **5.0.8** — simultaneously the four-major jump into a CJS caller that the pre-existing comment scoped `brace-expansion@5` specifically to avoid, *and* still vulnerable, since 5.0.8 is the version the advisory names. It was caught by diffing the lockfile's actual parent→child resolution before and after rather than by trusting the audit summary, which had gone from 10 findings to 2 and looked like progress. Every override target is now bounded to its major (`">=1.1.18 <2"`, `">=5.0.9 <6"`, `">=7.29.0 <8"`, `">=3.1.5 <4"`), and `minimatch@3` and `minimatch@10` each stay on their own line. **Consequence worth noting separately:** `auditConfig.ignoreGhsas` is now **empty**. GHSA-mh99-v99m-4gvg was accepted on 2026-07-31 with the reason "no 1.x patch exists"; 1.1.18 shipped one, so the same override that fixed the new advisory closed the accepted one too. An accepted advisory is a standing debt with a review date, and this one turned out to be payable — re-checking for a patch before renewing an exception is the habit that found it. Verified: web + CMS builds, both typechecks, lint, four guards, 154 unit tests, 57/57 `CI=1` e2e. (→ pnpm-workspace.yaml, pnpm-lock.yaml)

## ADR-035 (2026-08-04): Gate Payload's schema push on the database, not on NODE_ENV (P1.6.5c)
Context: found while removing the legacy `dev` migration row — a local `payload run` printed *"Pulling schema from database…"*, which is the schema-**push** machinery, against production. The rule was `push: process.env.NODE_ENV !== "production"`, written to mean "push is a local-development convenience where a mistake costs nothing" (ADR-029). The reasoning had a hole large enough to repeat the ADR-029 outage: **there is no local database in this project.** `apps/cms/.env.local` holds the production connection string — that is precisely why `migrate-on-deploy.mjs` was gated on `VERCEL_ENV`, and why the handover warns that any local migrate touches live data. So every local `payload run` — `set-user-roles`, the article importer, any one-off script — had `NODE_ENV` unset, push enabled, and a live connection: Payload would silently reconcile production's schema to whatever the working tree's collections happened to say. Nothing had gone wrong yet only because the tree matched. Decision: gate on the connection target instead — `push: isLocalDatabase(process.env.DATABASE_URL)`, true only for `localhost`/`127.0.0.1`/`::1`/`host.docker.internal`. The helper **fails closed**: an unset, malformed or unrecognised URL returns false, so "we could not tell" disables push rather than authorising an unattended schema change on someone's production data. This is strictly better than the env-var approach ADR-029 rejected *and* than `NODE_ENV`, because it keys off the thing that actually determines the blast radius rather than a proxy for it. Consequence: push is now effectively off everywhere until someone runs a genuinely local Postgres, which is the correct posture — schema changes ship as migrations (ADR-029), and the convenience push was preserving had no safe place to happen. The general lesson: **an environment flag describes intent; the connection string describes consequences — guard on consequences.** (→ apps/cms/src/payload.config.ts)

## ADR-036 (2026-08-04): The legacy `dev` migration row is gone; migrations are non-interactive again (P1.6.5b follow-up, owner direction)
Context: ADR-030 established that `payload migrate` blocks on an interactive prompt whenever `payload.payload_migrations` holds a row with `batch = -1`, and left removing that row as an owner decision because it writes to production. Khaled's direction: remove it, and keep migrations a deliberate manual step rather than returning them to the deploy. Decision: done via `apps/cms/scripts/drop-dev-migration-row.mjs`, which reports before it writes, prints the table before and after, and refuses on anything unexpected — more than one `batch = -1` row, a row not named `dev`, or (the one that matters) **no real `batch > 0` rows at all**, since deleting the marker while it is the only evidence anything has been applied would make Payload try to re-run every migration from scratch. Verified afterwards the only way that counts: plain `pnpm --filter cms migrate` now completes in about a second with no prompt and exit 0, where before it blocked past 300s. The two real migration rows are untouched, so migration state is preserved. Deliberately **not** done: re-enabling `migrate-on-deploy.mjs`. It is now technically safe to, and that would close the ADR-029 class of outage by shipping schema and code together — but it puts a database write back in the build path, and that trade is the owner's to make when he wants it, not a side effect of a cleanup. The script stays in the tree as a no-op on a second run. (→ apps/cms/scripts/drop-dev-migration-row.mjs)

## ADR-037 (2026-08-05): Ship only the message namespaces the browser uses (P1.11.2, P1.11.1)
Context: `NextIntlClientProvider` was rendered without a `messages` prop, which hands next-intl the **entire** catalog and serialises it into every page's HTML. Measured on production: `/en/learn` was 62 KB, of which ~32 KB was the English catalog — the privacy policy, the terms, the MFA copy and the insights dashboard, on a page that renders none of them; Arabic carried ~51 KB because non-Latin script costs more bytes. On a product whose growth plan is organic search, and where Core Web Vitals is a ranking signal, that is a product problem rather than a nicety. Decision: send only the namespaces reachable from `useTranslations`, since anything rendered server-side with `getTranslations` is already text by the time the HTML leaves. That is 13 of 30 namespaces; `/en/learn` fell **62 KB → 40 KB (−35%)** and `/ar/learn` to 46 KB. **The risk this buys is the interesting part.** A namespace used by a client component but missing from the list is not a build error, not a typecheck error, and not visible to a server-rendered test — it fails when a real person loads the page and next-intl throws. So `scripts/i18n/client-namespaces-lint.mjs` cross-checks the list against every `useTranslations("…")` in the source and fails CI in **both** directions: used-but-not-listed (a runtime crash waiting) and listed-but-not-used (dead weight on every page, which is the thing just fixed). Both directions were verified by deliberately breaking them. It strips comments before scanning, because its first run flagged its own documentation — and a commented-out hook must not count as a live one. **On the budget (P1.11.1):** a byte budget on the served HTML in the e2e suite, not a Lighthouse run. It is deterministic, adds no dependency or headless-Chrome scoring variance, and measures the exact thing that regressed; ceilings sit ~25% above measured so copy edits pass and a structural regression fails. The pre-change 62 KB would have breached the 50 KB ceiling, so the budget demonstrably bites. A real Lighthouse budget is still worth having for LCP and CLS, which bytes cannot see — that stays open. Not done: splitting the provider per route group, which would drop the remaining client namespaces (onboarding, track, settings) from public content pages. It is a further win and a more invasive change; the 35% was the cheap 90%. (→ apps/web/src/i18n/client-namespaces.ts, apps/web/src/app/[locale]/layout.tsx, scripts/i18n/client-namespaces-lint.mjs, apps/web/e2e/page-weight.spec.ts)

## ADR-038 (2026-08-05): FAQPage structured data, keyed off punctuation rather than a heading (P1.6.x)
Context: reviewing what the 30 imported articles would actually earn in search. I first read the two article routes, saw no JSON-LD, and concluded structured data was missing entirely — wrong: it lives in the shared `ContentArticle` component, which both routes render, and `MedicalWebPage`, `Article` and `BreadcrumbList` were already emitted. The real gap was narrower and worth closing: **every one of the 31 drafts declares `FAQPage` in its front matter and carries a "Frequently asked questions" section, and none of it reached Google.** FAQPage is the type that earns the expandable FAQ result, which is the highest-visibility thing available to a health article in organic search. Decision: extract pairs from the rendered Lexical body — an `h3` whose text ends in a question mark, plus the prose until the next heading — and emit `faqPageJsonLd` only when pairs exist, so a page without an FAQ never claims one. **Why punctuation and not the section heading:** matching "Frequently asked questions" is the obvious approach and fails quietly, because that string is authored copy that differs per locale; it would work in English and emit nothing in Arabic, French and Spanish once translations land, with no error anywhere. A question mark is the same signal in every locale Femio ships, `؟` included, and the tests cover that case specifically. **The tradeoff, stated rather than hidden:** the rule also catches a question-shaped `h3` outside the FAQ block — exactly one exists today, in `endometriosis.md`. That is acceptable rather than sloppy: Google's requirement is that marked-up Q&A be genuinely present and visible on the page, and such a heading is a real question with its answer directly beneath it. What the guidance actually forbids is marking up content a reader cannot see, which this construction cannot do, since every pair is read out of the rendered body. Verified both halves separately: 8 unit tests on the rule (including an unanswered question, an `h2` phrased as a question, and Arabic punctuation), and a run over all 31 authored articles through the real converter — **31 of 31 produce entries, 118 Q&A pairs**. The one currently published article, `meet-femio`, was hand-entered without `h3` headings and correctly emits nothing. (→ apps/web/src/lib/cms/faq.ts, faq.test.ts, components/cms/content-article.tsx)

## ADR-039 (2026-08-05): An untranslated locale must not be an indexable page (P1.6.15)
Context: checking what the 30 imported articles would do in search once published. The sitemap correctly picks up CMS content, but it emitted **all four locales for every document**, and Payload is configured with `fallback: true` — so `/ar/learn/meet-femio`, `/fr/…` and `/es/…` all return **200 with identical English content**, advertised in the sitemap and claiming hreflang alternates. Publishing the 30 articles would have created **120 URLs of which 90 were duplicate English** presented as Arabic, French and Spanish pages. On a YMYL health site, where Google is strictest about thin and duplicated content, that is a self-inflicted quality signal — and the failure is silent, because every page returns 200 and looks fine. Decision: **ask the CMS which locales a document is genuinely written in and treat that as the truth.** `fallback-locale=none` is the honest question — it returns a null title where no translation exists — so `availableLocales(collection, slug)` reports the real set. Three places use it: the sitemap lists only real locales; `localizedAlternates` takes an `available` argument so hreflang stops claiming translations that do not exist; and both content routes mark an untranslated locale `noindex, follow`, so a URL discovered some other way is still not indexed as a separate page. Deliberately **not** a 404: an Arabic reader who follows a link should see the English article rather than an error — the content is genuinely useful to her, it just is not an Arabic page, and `noindex` says exactly that to a crawler while leaving the reader alone. `follow` is kept so link equity still flows. The fallback stays on for the same reason. `x-default` needed care: it now points at the default locale when that exists and otherwise at the first available one, because an `x-default` aimed at a page we do not have is worse than omitting it. Six unit tests cover the alternates logic, including the empty-set case (falls back to all locales rather than emitting a broken cluster) and the self-referencing canonical on an untranslated page. Cost: one CMS request per locale per document in the sitemap, on the same five-minute cache as every other read. (→ apps/web/src/lib/cms/client.ts, lib/seo/metadata.ts, app/sitemap.ts, both content routes)

## ADR-040 (2026-08-05): The connection pool is the CMS's real constraint — and a CMS outage must not 404 a live article (P1.6.16)
Context: publishing the imported batch took the CMS API to **500 twice**, both times `(EMAXCONNSESSION) max clients reached in session mode — max clients are limited to pool_size: 15`. Two contributing causes, one mine. **Mine:** `availableLocales` (ADR-039) asked the CMS per *document*, so the sitemap made ~4 requests per article — around 120 per regeneration once 30 articles existed — each a serverless invocation holding a Postgres connection. A change whose entire purpose was a cleaner sitemap took the API down. Fixed by asking per *locale* instead: `translatedSlugs` answers the same question in four requests regardless of how many articles exist. The lesson is dull and worth writing anyway — *a loop over documents that makes a network call per document is an outage waiting for the collection to grow*, and it looked perfectly reasonable at 1 article. **Structural:** `DATABASE_URL` points at Supabase's **session-mode** pooler (port 5432), which dedicates one Postgres connection per client for that client's whole life and is capped at 15, shared between the CMS's functions, the web app's functions, and any local script. That is the wrong pooling mode for serverless and it will keep biting; the fix is the transaction-mode pooler (port 6543), recorded as an owner task since it is a Vercel env change. **Second decision, from watching the outage:** while the CMS was down, `getContentBySlug` returned null and the article routes called `notFound()` — so every published article answered **404**. That is the one failure mode search engines punish, because a 404 invites deindexing while a 5xx is understood as transient and retried. `query` now distinguishes "the CMS answered and has no such document" from "the CMS is unreachable", and the single-document fetch throws `CmsUnavailableError` on the latter so the route answers 5xx. Graceful degradation is right for a list or a nav; it is wrong for the canonical URL of a published page, where being quietly absent is worse than being loudly broken. (→ apps/web/src/lib/cms/client.ts, app/sitemap.ts)

## ADR-041 (2026-08-05): Pregnancy gets a real dashboard, not cycle tools and an apology (P1.13b, owner direction)
Context: owner direction — "we are doing very much for content and CMS rather than the app... I need to build the app we are making all this for." An audit of the tracker found the foundation genuinely built (onboarding, cycle tracking with honest ranges, irregular-cycle mode, 100+ symptoms, offline sync, export/delete, visit summary, MFA) but the *life-stage* coverage thin in a specific and damaging way: onboarding offers four modes, and **two of them — Pregnancy and Menopause — landed on a "fuller tracking is coming soon" card followed by a cycle-day counter and a next-period prediction.** For someone who is pregnant those are not merely unhelpful: a predicted next period is alarming. Half the onboarding funnel arrived at a placeholder that actively contradicted the state the user had just declared. Decision: build pregnancy first (owner's pick, and the cheapest to do well — the due-date and gestational-age calculators already existed, the `pregnancy` table with RLS already existed so no migration was needed, and four pregnancy articles had just gone live to link into). Three choices worth recording. **(a) Derived from EDD, not LMP.** `lib/calculators` answers a visitor's one-off question from the date she remembers; a pregnancy *record* holds the due date a clinician gave her, and that date gets revised after a dating scan. Deriving from LMP would quietly ignore the revision and show a week count her own notes disagree with. **(b) The red-flag panel is placed high, not at the bottom.** Everywhere else in Femio the boundary line sits under the byline and the disclaimer at the end; in pregnancy, surfacing warning signs late is the harmful direction, so bleeding / severe headache / vision changes / reduced movements sit directly under the progress card with a link to the published article — and, per the global crisis posture, with no phone number. **(c) It interprets nothing.** It counts days against a date she supplied and names the trimester, which is arithmetic; it does not say whether anything is going well, does not compare her to anyone, and states plainly that the dates are estimates a clinician may adjust. The setup form refuses an implausible due date rather than rendering a week counter built on a typo. Fifteen unit tests cover the arithmetic, including the overdue case (most pregnancies are not born on the due date, and the progress bar must not overflow), the exact 40w0d boundary, and pre-conception/far-past-term inputs returning null rather than a nonsense week number. Menopause remains a placeholder and is now the largest single gap in the app. (→ apps/web/src/lib/pregnancy/, components/pregnancy/, app/[locale]/(app)/dashboard/page.tsx)

## ADR-042 (2026-08-05): Menopause mode reports the count and stops short of the conclusion (P1.13c)
Context: the last of the four onboarding modes still landing on a "coming soon" card. The design question is narrower and sharper than pregnancy's: the clinical convention for menopause is twelve consecutive months without a period **with no other cause**, and that final clause is the whole problem. Pregnancy, thyroid disease, some medicines and several other causes also stop periods, and deciding which applies is diagnosis — outside what Femio is (product rule 1) and, on a tracker with no access to bloods or history, frequently wrong. A screen that counted to twelve and announced menopause would be both a regulatory problem and a straightforwardly bad answer. Decision: **report the arithmetic, name the convention as a convention, and route to a conversation.** The panel shows months since the last logged period, states what clinicians usually mean by twelve months, and says plainly that this is a count of dates she entered rather than an assessment — naming the other causes explicitly, because "see your clinician" is much easier to act on when a reader knows *what for*. Three supporting choices: **(a)** months are counted by **calendar**, not days ÷ 30 — "six months" should mean on the screen what it means on her calendar, and the 30-day approximation drifts by days a year (tested against the awkward cases: 31 Jan → 28 Feb has not completed a month). **(b)** Cycle **variability** is surfaced rather than an average, because in perimenopause the variation is the informative part and a confident single predicted date is precisely what this stage cannot support (product rule 3); it reuses `predictNextPeriod`'s `spread > 9` threshold, since two screens disagreeing about whether her cycles are regular is a bug she has no way to resolve. **(c)** The symptom list is filtered to the menopause-associated subset of the **existing** taxonomy — `hotFlashes`, `insomnia`, `brainFog`, `moodSwings`, `jointPain` and the rest were already there, so nothing new needed logging or translating. Fourteen unit tests, weighted toward the calendar-month edges and the "returns null rather than a number derived from nothing" cases. All four onboarding modes now have a real dashboard. (→ apps/web/src/lib/menopause/, components/menopause/, dashboard/page.tsx)

## ADR-043 (2026-08-05): A pregnancy has to be endable, and the default after it must not be a fresh form (P1.13d)
Context: P1.13b shipped a pregnancy dashboard with no way out of it. The schema had anticipated this — `pregnancy.status` accepts `completed`, `loss` and `ended`, and the table holds a row per pregnancy precisely because a life spans several — but nothing in the UI ever set it. Two failure modes followed, and the second is the one that matters: the week counter simply kept running past term; and once the record aged past plausibility, `pregnancyProgress` returned null and the panel fell back to its empty state, which is **"Set up your pregnancy"**. So a person who had just had a loss was shown either a running count of a pregnancy she no longer had, or a cheerful invitation to start another. Neither is a neutral default, and the cost of getting it wrong is entirely hers. Decision: an `EndPregnancy` control with three plainly-named outcomes, and a dashboard that reads the most recent pregnancy **regardless of status** so that "no active row" can never silently mean "start again". The design choices are all about not making a bad day worse. The trigger is a quiet link, not a button competing with the week count. Confirmation is **one** step — being asked twice to confirm a loss is its own small cruelty, and the action is reversible in the sense that nothing is destroyed. The outcomes are named without euphemism ("I lost my pregnancy"), because a euphemism here reads as discomfort with her situation. Nothing is deleted: the row is kept with its status so history stays intact and export/delete continue to work like any other data. And the closing copy differs by outcome — congratulations where that fits, plain acknowledgement and an explicit promise that Femio will stop showing week counts where it does not. Deliberately **not** built: a postpartum mode. `completed` says honestly that those tools do not exist yet rather than pretending; inventing a half-postpartum experience on the way past would be worse than naming the gap. (→ apps/web/src/components/pregnancy/end-pregnancy.tsx, pregnancy-panel.tsx, dashboard/page.tsx)

## ADR-044 (2026-08-05): The connection cap was never the problem — the per-instance pool size was (P1.6.17)
Context: ADR-040 identified `EMAXCONNSESSION` (pool_size 15) as structural and recorded "switch to the transaction-mode pooler (port 6543)" as a two-minute owner task. **That advice was wrong on both halves, and the owner asking for a step-by-step is what surfaced it.** First, `docs/runbooks/OWNER_MANUAL_TASKS.md` already records port 6543 as a *failed* attempt here: Supabase's transaction pooler does not support prepared statements, and Payload fails against it. Recommending it would have cost an outage and a rollback. Second, and the actual cause: the adapter passed `pool: { connectionString, ssl }` with **no `max`**, so node-postgres applied its default of **10 connections per instance**. That default is right for a long-lived server and badly wrong for serverless against a session-mode pooler, where every client holds a dedicated Postgres connection for its whole life. Two warm CMS instances could claim 20 of a 15-slot pool between them — which is precisely how publishing 30 articles took the API down twice, and why it recovered on its own each time as instances went cold. Decision: `max: 1`, plus a 10s idle timeout so a slot is handed back quickly and a 10s connect timeout so an exhausted pool fails fast instead of hanging a function. One is the correct number rather than a cautious guess: a Node serverless function serves a single request at a time, so a second connection per instance can only ever sit idle holding a slot someone else needs. **Fix the demand, not the cap.** This removes the owner task entirely rather than reassigning it, which matters given the standing direction to reduce manual work — and it is the second time today that a change whose stated purpose was tidiness turned out to be the thing that would have broken production, the first being the per-document sitemap query in ADR-040. The general lesson: *a library default is a decision made for a deployment model that may not be yours, and the ones that never surface in development are the expensive kind.* (→ apps/cms/src/payload.config.ts)

## ADR-045 (2026-08-06): Slugs stay English across all four locales (P1.6.9, owner decision)
Context: `docs/16` §5 specified translated slugs; the CMS has always had one shared, non-localized `slug` field (`unique: true`) while `title` and the body are localized. The owner asked directly whether to keep slugs English everywhere, noting he does not want unnecessary complexity. Decision: **keep them English.** The reasoning is not only simplicity. **(a) The benefit is currently zero and later small.** Nothing is translated yet, so a localized slug would capture no in-language traffic today; and once translations exist, hreflang correctness (already shipped, ADR-039), the translated `title`/`meta_description`, and the body itself carry nearly all the ranking weight — the slug is a tiebreaker, not a lever. **(b) Arabic slugs percent-encode.** `تكيس-المبايض` becomes an unreadable `%D8%AA…` string the moment it is copied, shared or pasted into a messaging app, which undoes most of the readability argument that justifies localized slugs in the first place. **(c) The cost is four systems, not one field.** Localizing the slug means per-locale uniqueness, a redirect map, internal-link resolution that varies by locale, and changes to the importer, the content guard and the sitemap. **(d) It is not a one-way door**, which is what makes deferring safe rather than merely cheap: if a specific Arabic or French page later underperforms, an optional per-document localized slug can be added for *that* page without converting the set. The expensive, irreversible-feeling version is committing to all of them up front — which is precisely what the original spec asked for and what is being declined. Consequence: `docs/16` §5 is superseded on this point and should not be read as pending work. The condition that would reopen it: evidence from Search Console that in-language pages are losing to competitors on queries where the URL is visibly part of the snippet — a real signal, not a hypothetical, and available only after translations ship. (→ apps/cms/src/collections/factory.ts — unchanged, this ratifies the existing shape)

## ADR-046 (2026-08-06): `max: 1` deadlocked the CMS, and a sitemap must fail loudly rather than ship empty (P1.6.18)
Context: the owner reported the sitemap "not readable". It was worse than that — it contained **60 URLs, all static pages, and zero of the 31 published articles**, and that file had already been submitted to Google Search Console. Investigating produced two findings and one correction of my own work from an hour earlier. **(a) `max: 1` was wrong and took the CMS down.** ADR-044 set the Postgres pool to one connection per instance on the reasoning that "a Node serverless function serves one request at a time". That is true of *requests* and irrelevant to *connections*: Payload issues several queries within a single request — a find alongside a count, and a transaction that holds its connection while issuing more — so one connection deadlocks until `connectionTimeoutMillis` fires and **every** request 500s. `max: 3` leaves room for intra-request parallelism while still capping fan-out far below the 15-slot session pool. The correction is worth stating plainly because ADR-044 argued its number was "correct rather than cautious"; the confidence was misplaced, and the check that would have caught it was hitting the deployed API afterwards, which ADR-029 already prescribes. **(b) The sitemap silently degraded.** With the CMS 500ing during generation, `listContent` returned `[]`, the route emitted static pages only, and Next cached that **200** for an hour. Nothing failed. But absence from a sitemap is read by a crawler as a signal about the missing pages, so a quietly-truncated sitemap is worse than none — the same shape as the outage-becomes-404 bug fixed in ADR-040, which I fixed for article routes and did not fix here. The sitemap's content queries now use `throwOnFailure`, so a CMS failure yields a 5xx that Google simply retries. **(c) A verification lesson.** My earlier "proof" that `fallback-locale=none` worked used `d.get('docs', [])`, which returned `[]` from an *error* response and told me what I expected rather than what was true. Re-tested properly: the parameter is correct — Arabic returns `title: null`, English returns titles. **The check that would actually have caught this looks at production**, since `NEXT_PUBLIC_CMS_URL` is unset in CI and CI's own sitemap correctly has no articles: `scripts/seo/sitemap-check.mjs` runs in the weekly job and asserts articles present, no untranslated locales, and no excluded pages. It was written against the broken sitemap and observed to fail before being trusted. (→ apps/cms/src/payload.config.ts, apps/web/src/app/sitemap.ts, lib/cms/client.ts, scripts/seo/sitemap-check.mjs, apps/web/e2e/sitemap.spec.ts)

## ADR-047 (2026-08-06): In pregnancy, the symptoms that matter most are not log entries (P1.13d)
Context: `/track` offered the cycle symptom set to everyone, so a pregnant user was asked about period cramps and had nowhere to record vomiting, swelling or reduced movements — and was still shown a next-period prediction and a fertile-window calendar overlay. The vocabulary gap is the obvious problem and the smaller one. The real issue: **the symptoms that matter most in pregnancy are not log entries at all.** Reduced fetal movement, heavy bleeding, a severe headache with vision changes — recording those quietly and returning the user to a list of chips would be the app filing away the exact thing it should be interrupting for. Decision: a pregnancy-specific logger where urgent symptoms are separated from everyday ones and selecting one replaces the quiet save with guidance to contact care. **Two tiers, not one:** an emergency list (emergency services now) and a same-day list (contact your maternity team), because collapsing them means either under-reacting to bleeding or over-reacting to heartburn, and an app that shouts "emergency" at everything teaches people to ignore it. **The tiers mirror `pregnancy-warning-signs.md` item for item** — if the app and the published article disagree about what is an emergency, the reader cannot tell which is right, and she is more likely to be looking at the app. **The entry is still saved**, and the button says so ("Save and get help", "saving does not contact anyone"): someone who logs bleeding and then phones her midwife should find it in her history, and a record she can show is often the useful thing. Refusing to save would also teach her not to log the serious ones. Also removed from pregnancy mode: the next-period prediction and the cycle calendar's predicted-period and fertile-window bands, for the same reason the dashboard drops them (ADR-041) — they are not merely irrelevant but actively misleading. Twelve tests on the tier logic, including that the *highest* urgency wins when both are selected (showing both buries the serious one), that the tiers are disjoint (an overlap would make classification depend on lookup order), that urgent keys never leak into the everyday groups, and that self-harm is classified as an emergency rather than a mood entry. (→ apps/web/src/lib/pregnancy/symptoms.ts, components/pregnancy/log-pregnancy-symptoms.tsx, app/[locale]/(app)/track/page.tsx)

## ADR-048 (2026-08-06): The tracker ships as a package, not a second copy — and the rule is enforced, not written down (P4.0)
Context: the audit (`docs/19` §2) found every tracker screen was a `force-dynamic` server component, so the Phase 4 Capacitor plan could not run, and offered three options of which `output: "export"` was called "effectively a rewrite". The Step 1 spike (`docs/20`) disproved that: the export works. It produced 41 pages across four locales with RTL intact and no server runtime, including a client-rendered `/dashboard` doing a browser-Supabase read and a `/track` carrying the real `LogSymptoms`. Decision, in three parts. **(a) Target shape: two thin Next apps over shared workspace packages** — `packages/core` for the ten genuinely shared modules, `packages/tracker` for the tracker screens with route files reduced to one-line re-exports, `apps/web` server-rendered for SEO, `apps/native` static-exported. The evidence carried this rather than taste: a transitive import trace found 16 app-only modules, 7 public-only, and only 10 shared (~2,300 lines of leaf infrastructure — UI primitives, Supabase clients, consent, crisis, analytics, env). **The split is a move, not a refactor**, because the tracker and the content site were never entangled. Putting the *screens* in a package is what stops a naive two-app split from duplicating product code, which would be worse than either original option. The one-app alternative was rejected on a consequence that has nothing to do with mobile: it forces `learn/[slug]` and `conditions/[slug]` to become build-time static, so publishing an article would stop changing the site without a rebuild — trading away CMS-driven publishing to serve a device build that does not want those routes. Webview-onto-live-URL is rejected outright, not deferred. **(b) The split is deliberately NOT executed now.** There are no users and no store presence, so a Phase 4 packaging change earns nothing today; what matters is only that Phase 2 must not make it more expensive. Once the screens are client-rendered and server-free the move is mechanical; after twenty more server components it is not. **(c) Therefore the deliverable is a constraint made enforceable, not a plan.** `pnpm native-readiness-lint` fails on server-side Supabase reads, `force-dynamic`, Server Actions and `searchParams` props anywhere in the tracker path. It is a **ratchet, not a gate**: the 13 current violations across 6 files are baselined, and it fails both on a new violation *and* on a stale baseline entry, so the list can only shrink and can never quietly over-claim. It was watched failing in both directions before being trusted — and it immediately caught an error in `docs/20`, where I had written that `await searchParams` affected one file. It affects three; the grep behind that claim had been run after I stubbed two of them, so it searched the tree I had already modified rather than the one I was describing. The general lesson, and the reason the guard exists rather than a paragraph asking people to be careful: **the native build fails quietly** — middleware is silently disabled under export, taking locale routing and Supabase session refresh with it — so nothing except a guard pointed at the source would have told us it had rotted. (→ scripts/native-readiness-lint.mjs, scripts/native-readiness-baseline.json, .github/workflows/ci.yml, docs/21_MOBILE_BUILD_TARGET_2026-08-06.md)

## ADR-049 (2026-08-06): The kick counter is a pattern log with no pass mark, because the safe-looking version is the dangerous one (P2.2)
Context: P2.2 names a "kick counter", and the obvious implementation is the one every competitor ships — count to ten, show a progress ring, congratulate her on reaching it. **That version is unsafe, and Femio's own published guidance already says so.** `docs/content/articles/pregnancy-warning-signs.md`, which has been through review, states: *"There is no single normal number for everyone. Your baby's change from usual matters"* and, to "Should reduced movement wait until tomorrow?", answers *"No."* A count-to-ten target contradicts both. The harm runs in the dangerous direction: reaching ten is read as "all is well", so the woman whose baby is moving much less than usual gets **false reassurance from the app and delays calling** — and formal counting protocols did not reduce stillbirth when trialled, which is why RCOG/NHS guidance moved to pattern-awareness. It is also product rule 1: deciding that a pattern is fine is a clinical conclusion, and Femio does not draw them. Decision: a **movement pattern log**. Three properties, each defended in code. **(a) No verdict exists anywhere in the stack.** The migration has no `result`/`normal`/`passed`/`target` column — a schema that can hold a verdict will eventually render one — and a unit test asserts the comparison function exposes no such field. What it computes is minutes-per-movement and how the latest session compares to the **median** of her own previous ones. Median, not mean, specifically so one very long session (she got distracted, she put the phone down) cannot drag the baseline up and make a genuinely slow later session look normal — that would suppress the exact signal this exists to surface. **(b) The maternity-contact route is never gated.** It renders above the counter and is present before, during and after a session, saying not to wait for the count to finish. An app that says "finish counting first" would be actively harmful given the published answer is *no*. The 1.5x "slower than usual" prompt is a display threshold for when to *suggest* calling, never a diagnostic one, and it is deliberately biased to prompt too often — a false prompt costs a phone call. **(c) An unfinished session always saves.** `movement_count` is nullable on purpose: the woman who stops counting because she is worried and is going to phone is the person this feature is for, and her record should show that she stopped. `minutesPerMovement` returns null rather than a number when zero movements were recorded, so nothing can divide a short duration by zero felt movements and produce a small, reassuring-looking figure. Also: the table joins the GDPR export list and cascades on profile delete, and the offline queue accepts it, because a hospital corridor is exactly where signal drops and exactly where someone may be counting. **What a future session must not do:** add a target number, a progress ring, or an "everything looks normal" state. That would look like completing the feature and would be the single most harmful change available in this app. (→ supabase/migrations/0007_fetal_movement_sessions.sql, apps/web/src/lib/pregnancy/movements.ts, components/pregnancy/movement-counter.tsx)

## ADR-050 (2026-08-07): The adaptation model was documented but never wired — Settings can now change mode, and the payload is split so Phase 2 does not tax the SEO pages (P1.27)
Context: the owner asked, directly, whether the wizard→persona→personalized-experience model from `docs/08`/`docs/09` is actually being built, having found he could not reach pregnancy mode to test the movement log. **He was right and the honest answer was no.** `persona_state.track` was written exactly once, by onboarding, and there was no route back: no way to re-enter the wizard, correct a wrong answer, or follow a real life change into or out of a stage. `docs/09` §4 specifies "Re-openable anytime from Settings — *Edit or reset my experience*" and nothing implemented it; worse, a code comment in `lib/onboarding/complete.ts` asserted "Everything stays editable via the wizard later", which was simply false and had been for months. The gap is application-layer only, which is the good news: **the schema was built for the full model** — `persona_state.track` has always permitted `Z` (the Z1 generic fallback), and `adaptation_events` has carried `from_state`/`to_state` since v1 for exactly this. Decision, three parts. **(a) A single `lib/persona/state.ts` owns track↔mode mapping**, replacing three separate copies of `TRACK_TO_MODE` that had drifted into the dashboard, track and summary screens and each silently defaulted an unknown track to "cycle" — meaning someone whose state held track `A` or `E` (real taxonomy tracks with no app mode) was shown cycle predictions rather than a generic view. Unknown now resolves to **general**, and `showsCyclePredictions` makes general *show* predictions rather than hide them, because product rule 2 is "personalize, never restrict": generic means stop assuming her stage, not give her less. **(b) Settings → "Your Femio experience"** lets her switch mode or choose general, writing `persona_state` and appending an `adaptation_events` row with both states, so the transition is reversible rather than merely repeatable. **Nothing is deleted** — switching out of pregnancy leaves the pregnancy row untouched and switching back finds it intact — and the UI says so in as many words, because someone who has recorded a pregnancy will not touch a control she thinks might erase it. The event insert is best-effort: a failure to write history must not undo the change she asked for. **(c) The client i18n payload is now split in two**, and this part was forced by a guard rather than foreseen. Adding `experience` and `pregnancyMovements` to the single `CLIENT_NAMESPACES` list pushed `/en/learn` from 39 KB to **51 KB** and `/ar/learn` to **58 KB**, both over the e2e page-weight budget — the tracker's strings were being serialised into the HTML of the public content pages the entire SEO strategy depends on. Raising the budget was the available shortcut and would have hidden a real regression on the most important public page. Instead the root layout ships `PUBLIC_CLIENT_NAMESPACES` and the `(app)` route-group layout adds `APP_CLIENT_NAMESPACES` via a second `NextIntlClientProvider` (returning the union, since a nested provider replaces context rather than extending it). Public pages ended up **lighter than before** the P4.0 conversion, and Phase 2 — which adds most of the app's screens and therefore most of its strings — can now grow the app payload without touching a content page. The guard was updated to read both lists and to fail loudly if it ever finds only one, since a rename that made it silently check a subset would let a missing namespace reach a browser; it was watched failing on a dropped namespace before being trusted. **What is still not built, and is now tracked rather than implied:** the ~73-persona resolver (the app maps 4 modes to 4 hardcoded personas, `B1/C1/D1/F1`, plus `Z1`), Z1 progressive nearest-persona matching, composable modifier layers, and the automatic transition graph. (→ apps/web/src/lib/persona/state.ts, components/account/experience-settings.tsx, app/[locale]/(app)/layout.tsx, src/i18n/client-namespaces.ts, scripts/i18n/client-namespaces-lint.mjs)

## ADR-051 (2026-08-07): The design gap is a workstream, and it starts with the shell and the hero — plus a token rule that keeps text off the decorative gradients (P1.28)
Context: the owner's first-look verdict on the live app was *"the design is from first look AI generated and user experience sucks"*, and on inspection the diagnosis is specific rather than a matter of taste. `assets/brand/tokens/femio.tokens.css` ships four phase colours, four gradients, a spring easing curve, an elevation scale and a `--shadow-primary-glow`; the signed-in app used **none** of them, rendering flat `bg-surface` cards with `shadow-sm` under a row of three text links. `assets/mockups/femio_personalized_screens.html` (P0.20b) specified the intended screens — a phone with a bottom tab bar, a gradient hero carrying eyebrow → statement → prediction band → uncertainty line — and it was never implemented. So the tokens were fine and the *application* of them was the gap. Decision: **P1.28 is a tracked workstream with subtasks, not a polish pass**, and the first two are the shell and the home screen. **(a) A bottom tab bar.** On a 390px screen the comfortably reachable region is the bottom third, and a header of text links is website chrome; the tab bar with icons is also the clearest possible signal that this is an app rather than a site, which matters because mobile is the destination (ADR-048). Two consequences had to be handled rather than discovered later: content needs `pb-tabbar` clearance or the last card on every screen sits under the bar, and — caught only by screenshotting a phone viewport — **the fixed crisis-help launcher (P1.26) ended up underneath it**. A safety affordance must never be the thing that gets covered, so `globals.css` lifts it with `body:has(.app-tabbar) .crisis-launcher`; `:has()` keeps that declarative, with no effect to leak when the app layout unmounts. Sign-out moved to Settings in the same change: it is an account action, not a destination, and it was sitting one mis-tap from "Track". **(b) The dashboard leads with one answer.** Two flat cards of equal weight made the reader do the ranking herself, so cycle day became the hero's eyebrow, the window became its headline, and the primary action became a full-width button instead of a small one in the hardest corner to reach one-handed. `predictNextPeriod` has returned a `confidence` grade since v1 and **nothing ever rendered it** — it is now the line under the band, which is the uncertainty-honest thing to do with a number you already have (product rule 3). Still no day count anywhere: `windowPassed` says the window has passed and that cycles shift, and never how many days late. **(c) The prediction is drawn as a band, and the band has its own tested module.** A range is what the model actually returns, and a bar whose *width is the uncertainty* is a more honest picture of it than a sentence with two dates in — a wide irregular-mode window looks wide. `lib/cycle/band.ts` is pure and unit-tested because a band that quietly mispositions "today" misinforms without ever throwing; the axis is padded past the window end so the window is never flush against the right edge (which reads as the bar running out), and it extends to today once today is past, so the marker cannot pin silently at 100% and pretend to be inside the window. The band is `aria-hidden`: every fact it draws is already stated in the text above it. **(d) The token rule a future session will otherwise break.** `--gradient-brand` and `--gradient-fertile` run out to the 300/400 tints, where white text is 4.1:1 and 1.7:1 — fine as decoration, unusable under the small copy a hero carries. Rather than put a scrim over them, three **hero** gradients were added whose every stop is AA-safe under white (violet-600 5.70:1, teal-700 5.47:1, rasp-600 4.54:1). **Heroes use `--gradient-hero-*`; the decorative gradients never carry text.** Verified by screenshotting a real onboarded account at 390×844 in EN, Arabic RTL and dark — which is how the launcher collision, a two-line "Your dashboard" masthead, a "Log a period to see your cycle day" fallback under a heading about average length, and a year-stamped date that wrapped the headline to three lines were all found. Judge this workstream on a phone, not in a desktop browser. (→ apps/web/src/components/app-nav.tsx, components/dashboard/hero-card.tsx, lib/cycle/band.ts, app/globals.css, assets/brand/tokens/femio.tokens.css, docs/archive/2026-11/07_MASTER_TODO.md P1.28)

## ADR-052 (2026-08-07): Track gets a day strip and real touch targets — and saving stopped silently showing stale data, a defect P4.0 left behind (P1.28.3)
Context: logging is the interaction the whole app exists for, and it was a long form. Picking a day meant scrolling past the symptom chips to an `<input type="date">` in the middle of the page; the chips themselves were 30px tall with no press response, well under the 44px touch minimum, on the screen used most often and most quickly. Decision, three parts, plus one thing that turned out to be broken rather than merely ugly. **(a) A day strip above every control.** Fourteen days, oldest first, ending at today, each day a 48×64 target with a dot on days that already carry a period. It ends at today rather than centring on it because there is nothing to log in the future and a strip that scrolls both ways invites the attempt. **The date is owned by `TrackScreen`, not by the loggers**: the strip sets it, the period field sets it, and both write against it, so the two controls cannot disagree — and the field stays, because the strip covers a fortnight and a period start can be older than that. Backdated symptoms are stamped with **local noon** on the chosen day (`loggedAtForDate`). Both halves of that were wrong in the first version and a test caught them: a fixed `T12:00:00Z` lands on the *next* day for UTC+13/+14, and local *midnight* does not exist on dates when a zone springs forward at 00:00 (Santiago, Beirut, Havana). The test now round-trips through the runtime zone and was watched failing under `TZ=Pacific/Kiritimati` against the old implementation before being trusted. **(b) 44px chips with a press response**, using the `--ease-spring` and `--dur-fast` tokens that had sat unused since the token system was built, behind `motion-safe:` so a reduced-motion user gets the colour change alone. Severity chips and the remove button got the same treatment; they were 24–28px. **(c) The next-period block was deleted from Track.** It stated the same window the dashboard hero now leads with *and* the calendar on the same screen already draws with a legend — three copies across two screens. Track is for logging and for your own history. **The defect: `router.refresh()` has been a no-op on these screens since P4.0.** Both loggers called it after a successful save, which re-runs server components — and ADR-048 removed every server component from the tracker path, so nothing re-read. In practice: log a symptom, and "Recently logged" still says *"No symptoms logged yet"*, the calendar still lacks the period you just recorded, and only a full page reload fixes it. It was **verified by driving a real browser before touching anything** (empty-state marker still present after save; gone after reload) rather than inferred from the code, and re-verified after (marker gone immediately). The loggers now take an `onSaved` callback wired to `useSupabaseQuery`'s `refresh`, and each shows a success alert — previously a successful save produced no confirmation at all, only the silent disappearance of the selection. **The general lesson for anything still carrying a `router.refresh()`:** on a client-rendered screen it does nothing, and it fails quietly, which is why this survived two sessions of review. (→ apps/web/src/components/cycle/date-strip.tsx, log-symptoms.tsx, log-period.tsx, track-screen.tsx, src/lib/cycle/symptoms.ts)

## ADR-053 (2026-08-07): Pregnancy stops drawing the due date as a finish line, menopause deliberately gets no bar at all — and three namespaces were found never translated (P1.28.4, P1.29)
Context: the pregnancy and menopause dashboards were built for correctness (ADR-041/043) and never for craft, so P1.28.4 was meant to be the hero treatment applied twice. Two of the three findings are more than cosmetic. **(a) Pregnancy's bar was making a claim rule 3 forbids.** It filled from 0 to `fraction`, i.e. toward the EDD, which draws the due date as the finish line — the single-certain-date framing the whole prediction model exists to avoid, and the thing `estimateNote` immediately underneath had to keep apologising for. It now draws **37w–42w**, the term window, with today's marker travelling through it: term is a five-week range, most births land inside it rather than on the date, and the range is simultaneously the honest picture and the reassuring one. It reuses `predictionBand` with a `pad: 7` override, because 42w is a real outer bound and the default proportional pad would have pushed the end of a pregnancy into the middle of the bar. The pad being caller-supplied reintroduced a zero-span case the default could not produce, so the `span <= 0` guard came back with a test. **(b) Menopause gets the hero and, deliberately, no band — this is the decision, not an omission.** A track filling toward the twelve-month mark is the obvious next step and it must not be taken: the clinical convention is twelve months *with no other cause*, and a progress bar toward it reads as a countdown to a conclusion Femio is not allowed to reach (product rule 1). The number is stated, the convention is named as a convention, and nothing on the screen points at it. The four-line `notDiagnosis` paragraph moved out of the hero into a plain card below, because white-on-violet is not how you present the most important qualification on a screen. **(c) The "Log today" button moved below the mode panels** so pregnancy and menopause lead with their answer instead of with a button. **And the thing that was actually broken: `pregnancy`, `menopause` and `pregnancySymptoms` — 122 keys — had never been translated.** Key parity was perfect, every screen rendered, every check was green, and what an Arabic user saw was English inside a `dir="rtl"` container, which bidi reorders into nonsense: *"weeks, 0 days 27"*, *"2026/11/Due date: 06"*, *".entered. Your clinician may adjust it after a scan"*. It survived months because a missing translation is indistinguishable from a present one to anything that only compares key sets. All three namespaces are now authored in Arabic, French and Spanish, with placeholder tokens asserted identical to the English per key. **The safety copy in them is a draft, not a reviewed translation** — the pregnancy red-flag box, the `sameDay`/`emergency` urgency tiers, and `thoughtsOfHarm` — so P1.29 gates it behind a human reader before outside testers, the same posture P1.26.2 takes for crisis copy. `scripts/i18n/untranslated-lint.mjs` now compares **values**, not keys, with an explicit allowlist for genuine cognates ("Constipation" in French); it was watched failing on a namespace copied back to English before being trusted. An allowlist someone has to edit deliberately is the point — adding a line is a decision, copying a namespace is an accident. (→ apps/web/src/components/pregnancy/pregnancy-panel.tsx, menopause/menopause-panel.tsx, dashboard/hero-card.tsx, lib/cycle/band.ts, apps/web/messages/{ar,fr,es}.json, scripts/i18n/untranslated-lint.mjs)

## ADR-054 (2026-08-07): The wizard becomes a real radio group, and two silent failure modes surface — an unmapped token and a Tailwind cache that ignores it (P1.28.5)
Context: the wizard is the first screen a new user sees and the one that decides whether she comes back, and `assets/mockups/femio_personalized_screens.html` specified it in Phase 0.5 — option rows with a filled radio dot and a soft-primary fill, a progress bar, a brand bar. None of it was built. What shipped was four `aria-pressed` buttons whose only selectable signal was that selecting one changed its background, a "Step 1 of 3" line, and "Welcome to Femio" repeated at 36px on all three steps, which cost the top third of a 390px screen to say nothing new. Decision: **(a) `role="radiogroup"` with `role="radio"` children.** These options are mutually exclusive, so `aria-pressed` — a *toggle* role — was simply the wrong semantics: it announces "pressed/not pressed" instead of "2 of 4 selected", and it gives no group membership. The visible dot is the same promise made to sighted users: an affordance you can see *before* you guess. **(b) A sticky full-width action bar.** The primary button used to sit in the bottom-right corner, which on step 2 arrived after a screen and a half of consent copy — the hardest place on a phone to reach and the last place anyone looks. It carries the shared `app-bottom-bar` class, so the same `:has()` rule that lifts the crisis launcher over the signed-in tab bar (ADR-051) covers it too; the class was renamed from `app-tabbar` for exactly that reason, rather than adding a second selector. **(c) One h1 per view** — the welcome on step 1, the step's own heading after that. **Two silent failures came out of this, and both are the kind worth writing down.** First: `rounded-round` was used in two components and **never existed as a Tailwind utility**. `--radius-round: 50%` is in `femio.tokens.css`, but the preset's `borderRadius` map never listed it, and Tailwind emits *nothing* for an unmapped utility rather than warning — so the radio dots rendered as squares and the only symptom was a shape. Any token that is not in the preset is decoration in a file nobody reads; the map is now the thing to check when a token "does not work". Second, and more expensive: **editing the preset alone does not invalidate Next's PostCSS cache.** The rebuild after adding `round` reported success in 18s and shipped the *old* stylesheet — `rounded-round` was absent from `.next/static/css` while `rounded-pill`, from the same object, was present. The cache is keyed on the CSS entrypoint, not on the Tailwind config, so a token-only change can look applied, build green, and not be there. `rm -rf apps/web/.next/cache` fixed it, and the trap is recorded in the handover. It was caught only because the screenshot still showed a square — reading the diff would have confirmed the fix that had not shipped. Also fixed while measuring: with the sticky bar in place the last line of a scrolled page ended **3px** above it, so `.pb-tabbar` now includes a 16px gap. Finally, the radiogroup broke `getByRole("button", { name: /tracking my cycle/i })` in `onboarding.spec.ts` and `consent.spec.ts` — **both `@live`, so neither runs in CI and neither would have failed.** Updated, and `onboarding.spec.ts` now asserts the radio role and checked-state directly, so the next person to change it finds out from a test rather than from a screen reader. (→ apps/web/src/components/onboarding/onboarding-wizard.tsx, app/globals.css, components/app-nav.tsx, assets/brand/tokens/femio.tailwind.preset.js, e2e/onboarding.spec.ts, e2e/consent.spec.ts)

## ADR-055 (2026-08-07): Reduced motion is enforced globally, not per component — and press feedback belongs on the Button, not on whichever control someone remembered (P1.28.6)
Context: `femio.tokens.css` has shipped `--dur-instant/fast/base/slow` and four easing curves including `--ease-spring` since the token system was built, and until this workstream nothing used them. The three preceding subtasks started to, but only where they touched — which is exactly the failure mode worth designing out. Decision, three parts. **(a) `prefers-reduced-motion` is a global rule in `globals.css`, not a `motion-safe:` convention.** Tailwind's variant works, but it only protects the places someone remembered to type it, and the twelve `animate-pulse` loading skeletons predate the convention entirely — a user who has asked her OS for less motion was getting a pulsing skeleton on every screen that loads data. The blanket form (`animation-duration: 0.01ms`, `transition-duration: 0.01ms`, `scroll-behavior: auto` on `*`) is deliberate over-reach: a narrower rule would have to know which properties each `transition` shorthand covers, which CSS cannot express, and the only cost of the broad version is that colour fades become instant — which is what the preference asks for. The `motion-safe:` prefixes added in P1.28.3–.5 stay as redundancy; they document intent at the call site and cost nothing. **(b) Press feedback lives on the shared `Button`.** It had `hover:` only, and hover does not exist on a phone: tapping any button in the app produced no response at all until whatever it triggered finished, which on a slow connection is the difference between "it's working" and "it's broken, tap again". Every variant now has an `active:` colour and a `motion-safe:active:scale-[0.98]`. **(c) Two consistency gaps closed, both created by earlier subtasks in this same workstream.** The pregnancy symptom chips were still `px-3 py-1.5` (30px) after the cycle chips were raised to 44px in P1.28.3 — pregnancy is the mode where someone may be tapping urgently, so it had the *worse* control, which is the wrong way round. And Settings → "Your Femio experience" was still four `aria-pressed` toggles after the wizard became a radio group in P1.28.5, although it is the same control for the same choice; Settings is where a wrong onboarding answer gets corrected, so the two must behave identically. **The guard runs in both directions, and that is the point.** A reduced-motion rule that never applies and one that always applies both look like "no animation" from outside the browser, so `e2e/a11y.spec.ts` asserts that the shared Button transitions for ≥100ms under `no-preference` **and** under 1ms under `reduce`. It was watched failing — 150ms received against `< 1` — with the rule deleted, before being trusted. (→ apps/web/src/app/globals.css, components/ui/button.tsx, components/account/experience-settings.tsx, components/pregnancy/log-pregnancy-symptoms.tsx, e2e/a11y.spec.ts)

## ADR-056 (2026-08-07): The design workstream's own duplication, removed — and a conventions doc so the next session inherits the rules rather than re-deriving them (P1.28.9)
Context: six commits of UI work (ADR-051…055) landed fast and left the debt that fast UI work always leaves. Rather than guess at it, `/simplify` ran four independent review passes over the diff. The finding that mattered most was not a style issue: **the workstream had generalised its own fixes only as far as the files it happened to touch.** Three defects fell out of that. `LogPregnancySymptoms` never received the P1.28.3 treatment — no `date`/`today` props, so the day strip rendered above it, moved when tapped, and the entry still saved as *today*; and it still called `router.refresh()`, the exact no-op ADR-052 was written about, so the history below stayed stale. The P1.28.2 shell retune (`gap-5 px-5 py-6`) reached the *ready* branch of two screens and not their loading and error branches, so the page visibly reflowed — 48px of padding collapsing to 24px — the moment a query resolved. And the day strip was the third mutually-exclusive control in the same workstream left on `aria-pressed` after the other two were converted. Decision: fix the defects, then remove the conditions that produced them. **(a) One chip.** Four hand-rolled copies had already drifted — a flow chip bolder than a symptom chip, a period chip with no surface fill, a severity chip hovering to a different token — and the 44px touch-target fix had to be landed *twice* because of it. `components/ui/chip.tsx` is a `cva` in the same shape as `buttonVariants` and `badgeVariants`, with the pregnancy urgency tiers as a `tone` variant instead of a nested ternary. **(b) One choice control, and it now keeps its promise.** The wizard and Settings each had their own; Settings had already lost the radio dot, whose entire justification is that you can see a card is selectable before you guess. Worse, both announced `role="radio"` while implementing **none** of the radiogroup keyboard contract — four independent tab stops and dead arrow keys. Announcing a role without its behaviour is worse than plain buttons, because it tells a keyboard user to expect something that will not happen; `ChoiceGroup` owns roving `tabindex` and Arrow/Home/End so no screen can implement half of it again. **(c) One shell.** `AppScreen` + `ScreenError` replace nine copies of a `<main>` class string and three verbatim copies of a twelve-line error branch; the loading branches now use the existing `patterns/LoadingState`, which had been sitting unused while every screen hand-rolled a skeleton *without* its `aria-live` announcement. **(d) Things moved to the altitude they were already being used at.** `HeroCard` was under `dashboard/` with two of its three consumers reaching sideways for it, and its `HeroTone` mixed life stages with colours so badly that menopause passed `tone="cycle"` — now `components/ui/hero-card.tsx` with `brand | fertile | warm`, a palette the caller picks rather than a taxonomy the component tracks. `predictionBand` was `lib/cycle/band.ts` while the pregnancy panel used it for a 37w–42w term range and had to hand it a computed LMP as `cycleStart`; now `lib/ui/range-band.ts` with an `axisStart`. **(e) The guard for the class of bug that has no symptom.** A Tailwind utility with no theme entry emits *nothing* — no error, no warning — which is how `rounded-round` shipped as a square. `scripts/design/tokens-parity-lint.mjs` fails the build on any `--radius-*`/`--gradient-*`/`--shadow-*`/`--z-*` token that is unreachable from the preset; it found two more (`--z-base`, `--z-raised`) on its first run, and a bug in *itself* on the second — it was line-anchored, so it saw only the first of several declarations packed onto one line. Both it and `i18n-untranslated-lint`, which had been written but never wired, are now CI steps. **(f) `docs/archive/2026-11/22_APP_UI_ARCHITECTURE.md`.** The reason this cleanup was needed is that the conventions existed only in six ADRs and in whichever files a session happened to open. The doc states the screen shape, the layer boundaries, which control to reach for, why `motion-safe:` stays load-bearing under the global reduced-motion rule, the two date rules that have each already caused a bug, and the `router.refresh()` trap — plus a Known Gaps section so the things deliberately left (three pre-existing `aria-pressed` controls, an unused `EmptyState`, the caller-less `daysUntilPredicted`) are tracked rather than forgotten. Verified: full gate, 236 unit tests, 63 CI e2e, and a driven browser confirming arrow-key selection in the new radiogroup and every migrated screen still rendering at 390×844. (→ docs/archive/2026-11/22_APP_UI_ARCHITECTURE.md, apps/web/src/components/ui/{chip,choice-row,hero-card}.tsx, components/patterns/app-screen.tsx, lib/ui/range-band.ts, scripts/design/tokens-parity-lint.mjs, .github/workflows/ci.yml)

## ADR-057 (2026-08-07): The persona resolver, built so that it cannot restrict anything — and honest that it covers 15 personas, not 73 (P1.27.4)
Context: ~73 personas were specified in `docs/personas/` with a scoring resolver designed in `docs/09` §5, and the app mapped four onboarding modes to four hardcoded ids. The schema was never the obstacle — `persona_state` has carried `modifiers[]`, `emotional_context[]`, `confidence` and `clock_json` since v1, all unused. This is the scoring layer. Decision, four parts. **(a) The result type cannot express restriction, and a test enforces the shape.** `Resolution` is `{personaId, track, modifiers[], emotionalContext[], confidence, runnerUp}` — no `hidden`, `blocked`, `disabled` or `available`, and a test asserts the exact key set so one cannot be added quietly. Invariant 1 of docs/09 is "personalize, never restrict", and the difference between a rule someone remembers and a type that cannot represent the violation is the difference between this holding for a year and not. Same reasoning that kept a `result` column off the movement-log schema (ADR-049): if a future feature genuinely needs to hide something, that is a product decision with its own ADR, not a field quietly added here. **(b) Z1 is an answer, not a failure, and the resolver never applies a persona on its own authority.** Two conditions force Z1: a confidence below `CONFIDENCE_THRESHOLD` (0.6), and a top score within `AMBIGUITY_MARGIN` (0.08) of the runner-up — docs/09 §5's "blend the two nearest rather than committing". In both cases the runner-up is returned, so P1.27.5 can *offer* ("Want me to tailor Femio for X? You can undo this anytime"). Confidence is additionally scaled by **signal coverage**: a persona resolved from one populated signal out of six is a guess wearing a score, so thin evidence suppresses confidence even when the one signal matches perfectly. **(c) D3 and D4 are separated by construction.** docs/09 §8 rule 3 is explicit that gestational diabetes (resolves postpartum, one-off OGTT) and pre-existing diabetes (lifelong, ongoing E4) must never be conflated, and the only thing distinguishing them is whether diabetes was recorded before the pregnancy — so that is its own signal field and both personas gate on it, meaning exactly one can ever be a candidate. Scoring cannot get it wrong because scoring never sees both. Tested behaviourally *and* structurally, and both tests were watched failing against a deliberately conflated build. Modifiers resolve independently of which persona wins, because docs/09 §8 makes them composable layers — someone in D1 with a thyroid condition still gets the thyroid layer, and `prior_loss` marks emotional context wherever it appears, because invariant 7 suppresses celebratory content everywhere rather than in one persona. **(d) Fifteen rules, and the file says why not seventy-three.** A persona is listed only once Femio records the signals it keys on. Most of the taxonomy keys on labs, BBT/OPK series, partner semen analysis and validated screeners that no screen collects (P2.1, P2.7); writing rules for those would create branches that can never fire and a resolver that looks finished while quietly never resolving half its range. `PersonaSignals` is likewise restricted to data we actually hold, for the same reason. Each absent group is noted in place so the next session extends rather than rediscovers. **What is deliberately not done:** nothing reads this yet. Deriving signals from Supabase and writing to `persona_state` is tracked as **P1.27.4a**, and until it lands the app still uses the four hardcoded ids — the resolver is built, tested and unused, which is stated in the TODO rather than implied. (→ apps/web/src/lib/persona/signals.ts, resolver.ts, resolver.test.ts, lib/persona/state.ts)

## ADR-058 (2026-08-07): Correction to ADR-057 — 57 of 73 personas are resolvable now, and the blocker is the wizard, not the data model (P1.27.4)
Context: ADR-057 (d) claimed the resolver covers 15 personas because "most of the taxonomy keys on labs, BBT/OPK series, partner semen analysis and validated screeners that no screen collects." **That was asserted without reading the specs, and it is wrong.** Khaled pushed back on the number, and reading all 73 `docs/personas/*.md` §I sections settles it. The counts: **72 of 73 personas are keyed by a wizard question**; **53 of 73 by a self-reported condition**; 40 by age band; 30 by TTC intent; 24 by cycle regularity; **only 5 mention labs** and 14 a validated screener. Counting personas whose §I requires no collection surface beyond wizard answers gives **57 of 73 resolvable today**. Only 16 genuinely need something that does not exist: B17/C8/D7/D10/E7 (labs), B2/E1/E3/E4/F1–F5/X2 (screeners), C9 (partner data). Decision: record the real blocker, which is two application-layer gaps and neither is the schema. **(a) The wizard implements Q1 of the six branches `docs/09` §4 specifies**, and four of its eight options — there is no "learning about my body" (A1), no "recently started periods" (A2), no "recently gave birth" (E), and no "Skip / I'm not sure" → Z1 (which is separately tracked as P1.27.7). Q2–Q6 — the refinement questions that carry "which conditions is your clinician watching?" — do not exist at all. **(b) Nothing writes `conditions_flagged`.** The table has existed since schema v1, the visit summary reads it and the GDPR export includes it, and a grep for an insert across `apps/web/src` and `scripts/` returns **nothing**. So the highest-value signal in the entire taxonomy, the one 53 personas key on, is structurally unreachable — not missing from the design, just never wired. The correction matters beyond the number: it moves the work from "wait for P2.1/P2.7 to build labs and screeners" (a Phase 2 dependency, months away) to "extend the wizard and write one table" (application-layer, doable next). The resolver itself needs no change — its scoring already expresses these personas; the rule list is thin because its *input* is thin. **Method note, because this is the second time it has mattered:** the wrong claim in ADR-057 was reasoning from what I remembered of the schema rather than from the specs, exactly the failure the handover warns about ("a claim in a handover doc based on a grep run over an already-modified tree"). The counts above come from a script over all 73 files and are reproducible. (→ apps/web/src/lib/persona/resolver.ts comment, docs/archive/2026-11/07_MASTER_TODO.md P1.27.4a/P1.27.8)

## ADR-059 (2026-08-07): The wizard becomes medical triage, not a mood check — and a tie between two modifiers of the same track is not ambiguity (P1.27.8, P1.27.7)
Context: Khaled's correction, verbatim: *"the welcome wizard and app customization depend on the questionnaire as a medical triage as a competitor does or logic says, not depending on mood — the mood thing should be a minor fun thing for some tips according to mood and condition."* Checked before acting: the resolver already used **no mood signal at all** (symptoms appear three times, all vasomotor for perimenopause; `emotionalContext` carries only `prior_loss`/`waiting`, which is the tone suppression invariant 7 requires). So the direction was right and the gap was that the questionnaire asking the triage questions did not exist. Decision: **(a) The wizard is now Q1 life stage → Q2 triage → privacy → confirm.** Q2 is "anything your clinician is watching?", a stage-scoped multi-select over `CONDITIONS_BY_MODE` — 15 options in pregnancy, 10 in cycle, 6 in TTC, 3 in menopause, 0 in general. `docs/09` §4 specifies six branches (Q2–Q6); they differ only in which conditions they offer, so they collapse into one question parameterised by stage. It is always skippable — requiring a tick would push someone into claiming a condition she does not have. **(b) The persona now comes out of the resolver, not a four-entry lookup table.** `completeOnboarding` writes `conditions_flagged` first (so a failure cannot leave a persona resolved from answers we did not keep), then runs `resolvePersona` and stores `persona_id`, `modifiers`, `emotional_context` and `confidence`. **(c) "Skip / I'm not sure" → Z1 shipped** (closes P1.27.7, required by docs/09 §4 and missing since the wizard was written). **(d) A real bug the worked example caught.** Driving the flow with pregnancy + thyroid + prior loss — which is literally the blend `docs/09` §8 rule 2 documents — resolved to **Z1 at confidence 1.0**: maximum certainty and no answer. The cause was treating any near-tie as ambiguity. D2 and D7 both score 1.0 there, but they are not competing personas; they are one experience with different modifier emphasis, and the spec says the most-acute emphasis wins the hero. Ambiguity now only forces Z1 when the top two are on **different tracks**, which is the only case where we genuinely do not know which experience she needs. Tested against the worked example. **(e) Two guards caught my own copy**, which is the point of having them: claims-lint rejected "Femio never diagnoses" (the banned verb, even in a disclaimer — rephrased to "Femio records it — it never decides it", matching the existing menopause wording), and untranslated-lint flagged Spanish "Endometriosis" as identical to English, which is a genuine cognate and now an allowlist entry with a reason. **Still not done, and it is the thing that matters:** resolution changes a database column, not the app. Track A and Track E render nothing, and the dashboard is still four hardcoded `mode ===` branches — P1.27.9. (→ apps/web/src/lib/onboarding/complete.ts, components/onboarding/onboarding-wizard.tsx, lib/persona/{conditions,resolver}.ts, messages/*.json)

## ADR-060 (2026-08-09): Mobile is Flutter, and decisions move to the backend — ADR-048's packaging plan is retired (docs/23, docs/24)
Context: the owner restated the original intent on 2026-08-08 — mobile (Android first) is the destination, web is *also* a real product, and both sit on one shared backend. Every document in the repo said otherwise: ADR-001, `docs/06` and ADR-048 chose a **Capacitor wrap** of this Next.js codebase, and `docs/06` explicitly rejected Flutter. That premise is now false, so the decision built on it has to be re-taken rather than quietly inherited. Decision, in two parts, because the second is what makes the first cheap. **(a) Android/iOS ship as a Flutter client.** V1 was Flutter (367 Dart files, `docs/01`), so the skill exists; a webview app competing against Flo on daily feel loses that fight, and Apple 4.2 is a real exposure. **(b) Nothing ships to Flutter until the domain logic stops living inside the web client.** With two first-class clients, two independent implementations of cycle prediction, urgency tiers, red-flag thresholds and persona resolution is a **safety** problem, not a duplication problem — drift means one client tells a pregnant woman something the other does not, and neither codebase would notice. So the architecture becomes *the backend owns decisions, the clients render them*: tier 1 (Supabase Edge Functions, today's TypeScript reused verbatim) holds anything medical; tier 2 (cycle windows, gestational age, calendar geometry — ~900 of the current 2,425 domain lines) exists twice, in TS and Dart, bound by **shared golden JSON fixtures both runtimes must pass in CI**; tier 3 is rendering, and is the only layer Flutter rewrites. Consequences: **ADR-048's packaging plan (`packages/tracker`, `apps/native`) is retired** — a shared React screen package earns nothing once the client is Dart — and is marked `[DEPRECATED — approved 2026-08-09]` in the TODO rather than deleted, per the covenant. **`native-readiness-lint` is repointed, not removed**: its current rule ("no server reads in the tracker") now contradicts the architecture, and under the owner's answer that web is a real product it made the web app pay a permanent cost (browser-side request waterfalls, larger bundles, no server rendering) to buy a path we are not taking. It becomes "no medical decision logic inside a client component", which is the constraint that actually protects the product, with the same ratchet machinery and the same watch-it-fail rule. What is **not** wasted: P4.0's conversion to client-side reads plus `AuthGate` is good on its own merits, RLS stayed the security boundary, six routes became statically prerendered, and the client-fetch pattern is what tier 3 wants anyway. `trailingSlash` and the open `capacitor://` auth question (P4.0.5) become moot, which is a saving. Alternative rejected: keep Capacitor and accept the webview — cheapest today, and it forfeits the product's daily feel to save a rewrite of the layer that *should* be rewritten per platform.

## ADR-061 (2026-08-09): Personas reach the screen as an `ExperienceConfig` document, not as branches in components (docs/24, P1.27, P0.23)
Context: `lib/persona/resolver.ts` is well built and runs exactly once, at onboarding, writing `persona_id`, `modifiers` and `emotional_context` into `persona_state` — **and nothing in the application ever reads them back**. Every screen selects `persona_state.track` and passes it through `TRACK_TO_MODE` in `lib/persona/state.ts`, which knows five entries. Tracks **A (adolescent) and E (postpartum) are absent from that map entirely**, so the resolver can return A2/E1/E6 and the UI cannot change a pixel; the five outputs `docs/09` §2 specifies (home config, surfaced tools, content skin, alert logic, EMR view) exist nowhere; and adding persona #6 means editing `dashboard-screen.tsx`. ADR-058 correctly diagnosed the *input* half (the wizard asks one question of six) but that is only half — even the 15 personas that resolve collapse into 4 modes on screen. Decision: tier 1 returns a versioned **`ExperienceConfig`** — track, personaId, modifiers, emotionalContext, confidence, an optional Z1 offer, plus exactly the five outputs — and clients render `home.modules` by **id** through a component registry. A persona then ships as a **row of data**, derived from the §E/§F/§G/§I sections its spec already writes in prose, which **un-defers P0.23** (machine-readable persona export, parked in July as "revisit before engineering handoff" — this is that handoff). Two properties are load-bearing and must survive: the type has **no `hidden`/`blocked`/`disabled`/`available` field** and `tools` means *surfaced*, so product rule 2 ("personalize, never restrict") is structural rather than remembered — the same reasoning that keeps a `result` column off the movement-log schema (ADR-049) and a restriction field off `Resolution` (ADR-057); and **every module is addressable by id**, because that indirection is the entire difference between 73 personas as data and 73 personas as branches. Re-resolution becomes event-driven on the universal events of `docs/09` §6 rather than once at signup, each writing an `adaptation_events` row. Offline is a **cache of the last document**, not a second decision path: nothing medical is decided offline, only re-displayed. Proven on Track D first (D1/D2/D3/D4/D7 + thyroid/prior-loss/diabetes modifiers, including the C8→D7 flagship of `docs/09` §9) before it is rolled anywhere else — if D3 and D4 do not visibly differ after that step, the design is wrong and that is the cheap place to find out. Also fixed there: the two writers of `persona_state` currently disagree, since Settings' `switchMode` overwrites `persona_id` with the track's first persona while leaving the resolver's `confidence` and `modifiers` behind as stale values describing someone else.

## ADR-062 (2026-08-09): Split the task queue from the task archive; raise the bar for an ADR (docs/23 §3.5)
Context: the MASTER_TODO covenant — every task gets a line the moment it is identified, nothing is silently dropped — is right and has worked. What broke is that the queue and the archive were never separated: entries grew into paragraph-length post-mortems, some over 700 words, until a 265-line document could no longer answer "what do I do next?". Alongside it sit 59 ADRs, seven dated handover files, and a handover that instructs the reader to *"trust DECISIONS.md and CHANGELOG.md where they conflict"* — an admission that the single source of truth had stopped being true. The 2026-08-06 audit measured 46 documentation touches against 40 application touches in one session. Decision: **the covenant is kept and the format changes.** `archive/2026-11/07_MASTER_TODO.md` becomes a scannable queue of one-line open items, each linking to its detail; completed work moves verbatim to `archive/2026-11/07_MASTER_TODO_ARCHIVE.md`, so nothing is lost and every historical ID is still findable. The seven dated handovers move to `docs/archive/` and are replaced by **one living `docs/STATE.md`**, rewritten in place rather than re-created per session. The ADR bar rises to what the 2026-08-06 audit already recommended and nobody adopted: **an ADR is for a decision that cost something, or that a future session could reverse by accident — a commit message is for everything else.** Consequence, stated plainly because it is the risk: a shorter TODO makes it easier to lose the reasoning behind a closed item, which is exactly what the archive exists to prevent — so the archive is verbatim, not summarised, and a covenant check (every previously tracked ID appears in one file or the other) runs whenever the split is touched.

## ADR-063 (2026-08-11): The review gates move from *before the build* to *during testing*, and the owner is the recorded reviewer (owner direction — P1.29, P1.26.1, P1.26.2, R1.3, R1.4)
Context: four items were parked waiting on a review that had no scheduled reviewer, and between them they were holding back the Arabic experience — a stated differentiator — indefinitely. Owner direction, verbatim: *"approve and ungate every pending… leaving the option to edit translation later if needed as the reviews would be during testing."* Decision. **(a) P1.29 — the 122 AR/FR/ES life-stage keys are approved.** They were authored by Claude on 2026-08-07 and include real safety copy: the pregnancy red-flag box, the `pregnancySymptoms` urgency tiers where `sameDay` and `emergency` must not blur, and `thoughtsOfHarm`. The owner is a clinician **and an Arabic speaker**, so this is not "review skipped" — it is the reviewer reading them in the running app during testing rather than in a spreadsheet beforehand, which is the same posture ADR-032 already took when he held `medical_reviewer` himself. **(b) P1.26.2 — ar/fr/es crisis copy authored and approved.** This one was *not* what the queue implied: the translations did not exist at all (`strings: null` in all three), so ungating meant **writing** the copy, not releasing held work. The English is medically-reviewed verbatim wording where paraphrase is explicitly forbidden, so each locale is translated sentence for sentence, adds no promise about cost/confidentiality/hours/dispatch, introduces no phone number, and keeps the `{directory}` placeholder. **The EN fallback was the prior safe state and this replaces it** — which is the honest risk of this decision and the reason the owner should read the ten Arabic strings, since a wrong word here costs differently from a wrong word anywhere else in the product. Correction is now an edit plus a new `reviewDate`, not a blocked release. **(c) P1.26.1 — the global-only crisis posture (no country phone packs) is signed off by the owner as clinician**; the DPIA §5 note stands and a DPO can revisit before public launch without changing code. `NEXT_PUBLIC_CRISIS_DIRECTORY_URL` stays unset and P1.26.1a (the ThroughLine confirmation email) stays an owner action — the prior analysis found their terms place no restriction on a plain inbound link, so the link is permitted meanwhile. P1.26.3 stays open and is **not** a gate: no screener ships yet. **(d) R1.3 and R1.4 are approved as design direction**, with the fixes recorded on their TODO lines rather than blocking. Consequences, stated because they are the cost: an e2e test that asserted *"the unreviewed Arabic copy falls back to English"* was inverted to assert the fallback is **absent** and the Arabic routing sentence is present — asserting absence is the load-bearing half, since a locale silently reverting to `pending` would still pass a "some Arabic is visible" check via the surrounding page chrome. The launcher and urgent-copy fixtures became per-locale for the same reason. Verified: `crisis-lint` green with key parity across four locales, no digits in any string, 63/63 CI-mode e2e. **Revisit trigger:** before inviting outside testers (P0.12.5), re-read the crisis strings in the running app in all four locales — that is the moment the audience stops being the owner.

## ADR-065 (2026-08-16): E3 resolves from what she said, not from her EPDS score — and E5 is not a persona at all (R2.5f)
Context: Track E had three specs left unbuilt — E3 (postpartum mood), E4 (follow-up after a complicated pregnancy), E5 (contraception and return of fertility) and E7 (thyroiditis watch). E4 and E7 were mechanical: the postpartum triage already asks about `gestational_diabetes`, `diabetes`, `hypertension`, `pre_eclampsia` and `thyroid`, so each has a signal and a gate. **The other two forced decisions that a future session could reverse by accident, which is what puts them here rather than in a commit message.** Decision. **(a) E3 is gated on the `depression_anxiety` code she selected, never on a screener total.** E3 §A describes her arriving "when an EPDS check-in came back elevated", and `screener_results` has held EPDS totals since P2.7, so wiring the score to the resolver was available and would have read as the obvious implementation. It is the wrong one: reconfiguring a woman's app because a questionnaire crossed a line is Femio deciding she has a condition, which is product rule 1, and it is the same line P2.7 already refused to cross at the point of *scoring* — no band, no label, no cut-off in the module. A score that cannot be allowed to produce the sentence "your symptoms are severe" cannot be allowed to silently produce a mood-shaped app either. The self-reported code is her own statement about her own history, which is what every other persona in the resolver keys on. **Consequence, stated plainly:** a woman who develops postpartum depression *after* onboarding and never re-answers the triage will not resolve to E3. She still gets E1 with the EPDS on it and the crisis route on item 10, which is the part that matters; the persona is tone and emphasis, and buying it with an inference would cost more than it is worth. Re-answering the triage (P1.27.3) is the intended route, and an *offer* on a sustained mood trend — offered, never applied, like every other transition — is the honest version of the score idea if it is ever wanted. **(b) E5 is not built as a persona, and its substance ships as content on E1.** Its spec's success criterion is "no surprise: she knows fertility can precede the first period" — which is true of *everyone* in Track E, not of a distinct group. Femio holds no signal that separates the woman thinking about contraception from the woman who is not, and inventing one (weeks postpartum, "not TTC") would have produced a record that outscored E1 for almost every postpartum account, making the general persona vestigial to no benefit. So the P2.3c articles carry it — `contraception-after-birth` and `periods-after-birth`, both foregrounded from E1 — and E5's LAM-criteria awareness prompt stays queued as a *module*, not a persona. **(c) E4 is ordered ahead of E7, and E3 ahead of both**, because `docs/09` §8 rule 2 gives the hero to the most acute: the E4 schedule is time-critical (the 72-hour and 7–10-day blood-pressure checks, the 4–12 week glucose test), postpartum thyroiditis is a watch across a year, and postpartum mood is the tier this product treats as its highest sensitivity. **(d) E1 gained `conditions.length === 0` as a signal — the fourth appearance of the same trap.** Without it E1 and E7 both scored 1.0 for a woman who had reported her thyroid, E1 won on rule order, and the condition she had told us about changed nothing at all. Watched failing: removing that one line makes E3, E4 and E7 unreachable and six tests go red. **The rule, now written down: when a specific persona extends a general one, the general one needs a signal that is false in the specific case.** Revisit trigger for (a): if the EPDS is ever wired to anything beyond crisis routing and her own record, this ADR is the thing being overturned.

## ADR-064 (2026-08-11): English is the master and lives in the repo — the `ui_strings` overlay no longer applies to the source locale (found while implementing R1.3)
Context: the new homepage was implemented, the catalogs were updated, every guard passed, the build succeeded — and the page rendered **the new markup with the old text**. `home.heroTitle` still read "One account for your whole health life." and the CTA still read "Get started". Cause: the P1.19 seed script imported the *whole* English catalog into `ui_strings` as `status = 'human_reviewed'`, and `loadMessages` overlays approved DB rows on top of the JSON base for **every** locale including `en`. Verified against the live database, not inferred — the three rows were read back and they hold exactly the pre-R1.3 wording. **The scope is the part that matters: this was not an R1.3 problem.** Since the seed, *every English copy edit to any of the ~293 seeded keys has silently had no effect in production* — the repo stopped being the source of truth for English and nobody noticed, because a diff looks correct, the build succeeds, and only a rendered page disagrees. Decision: `loadMessages` takes the default locale and **never overlays it**; `overlaysFromDatabase(locale, defaultLocale)` is a one-line pure function with tests asserting both directions. This is not a workaround, it is what the portal already meant: P1.19's board is per-locale for **ar/fr/es** and renders English as the read-only master column, so English rows in `ui_strings` were only ever an artefact of seeding the whole file. Translations still overlay exactly as before, so the portal is untouched. Consequences: the stale English rows can stay — they are now inert — but P1.19.3's re-seed should skip `en` entirely rather than refresh it, and the live DB still holds `home.title = "Scaffold online."`, a placeholder deleted from the repo weeks ago, which is a good illustration of how long this had been silently diverging. **Trap worth naming for the next session:** a green build plus green guards is not evidence that copy changed — only a rendered page is, which is the same lesson `docs/STATE.md` records as "check the deployed thing", arriving here from a new direction.

## ADR-066

**Femio names the cycle phases — but only when her own cycles support it.**

Date: 2026-08-21 · Owner: Khaled · Status: accepted · Supersedes the inline refusal in
`cycle-experience.tsx` · Related: ADR-042, ADR-049, `docs/25` §5a, `docs/26` §7, `docs/27` phase 1

### Context

Two prior decisions pointed the other way, and both were reasoned.

`cycle-experience.tsx` shipped a "Where you are" card that gives a cycle **day** and deliberately
no phase name, with the comment: *"naming a phase from cycle length alone is an inference about
her hormones."* That is a fair objection. For an anovulatory cycle — PCOS being the obvious case,
and one Femio explicitly serves — calling days 12–16 "ovulatory" is not an approximation, it is
wrong, and it is wrong in the direction of implying fertility.

Against that: the design tokens have carried `--phase-menstrual`, `--phase-follicular`,
`--phase-ovulatory` and `--phase-luteal` since the token work, unused. And the competitive
research behind `docs/26` §7 is unambiguous that apps which explain the phases deliver
dramatically more value than apps which only predict when bleeding starts. Femio was doing only
the second, in prose, on a dashboard measuring 844px.

So the choice was not "honest vs useful". It was whether the honest version of useful exists.

### Decision

It does, and it is a **conditional** naming rule:

1. **Phases are named only when her cycles are regular enough to support the estimate.**
   `lib/cycle/phases.ts` returns `null` for `irregular`, and for any cycle shorter than 21 days
   where the backwards estimate would collide with the bleeding days. `null` is rendered as
   "still learning your pattern", never as a default phase.
2. **Ovulation is estimated backwards** — `cycleLength - 14` — never assumed to be day 14. Day 14
   is true only of a 28-day cycle and is the most common error in this category; for a 32-day
   cycle it puts the window four days early.
3. **The ovulatory phase is a window, never a day.** A single highlighted day is the shape read
   as a fertility guarantee, and product rule 1 keeps Femio out of contraception entirely.
4. **Framing is "typical for a cycle your length", never "your hormones".** Femio describes a
   pattern that has already happened. It does not report an endocrine state it cannot measure.

The original objection is therefore preserved rather than overridden: Femio still refuses to
infer a phase from cycle length alone *when the length does not support it*. What changes is that
it no longer refuses when it does.

### The visual is a strip, not a ring

`docs/25` §5a rejects rings and circular progress outright — a ring implies a target and a
completion, and a cycle is not a task you finish (ADR-049, ADR-042). That decision stands
untouched. This work was drafted as a ring, caught against §5a, and rebuilt as the **strip**
§5a already prescribes: horizontal, phases as segments, soft edges, a today marker. Same
glance-value, no completion metaphor, mirrors in RTL for free.

Recording that near-miss deliberately: the ring was half-built before the rejection was found,
which is exactly the "reversed by accident" failure the ADR bar exists to catch.

### Consequences

- Phase education (`docs/27` phase 3.1) becomes buildable, and is the differentiator the research
  identified.
- The four phase tokens are used for the first time.
- Irregular-cycle users get a visibly *different* and better-reasoned experience than at Flo or
  Clue, where neither handles them well — turning the constraint into the positioning.
- `LUTEAL_DAYS`, `OVULATORY_SPAN` and `DEFAULT_PERIOD_DAYS` carry `[NEEDS SOURCE]` and must have
  Tier-1 citations before any of this reaches user-visible educational copy.

## ADR-067

**WITHDRAWN — there was no contradiction. B12 was raised on a misreading.**

Date: 2026-08-22 · Status: withdrawn same day · Kept in place per the covenant, because a
withdrawn ADR is more useful than a deleted one

### What I claimed

That `docs/25` §5a and ADR-051 disagreed about whether the signed-in app may use a gradient hero,
and that the owner had to choose between them. B12 was opened, the owner answered, and this ADR was
written to record keeping the hero.

### What §5a actually says

> `--gradient-hero-*` marks the answer card and its stop is chosen by life stage. **`--gradient-dawn`
> (violet → raspberry → amber) is unused today and becomes the marketing signature** — homepage
> hero, app icon, store assets — **and is never used inside the signed-in app**, which stays calm.

The "never used inside the signed-in app" clause attaches to **`--gradient-dawn`**, the marketing
gradient, not to `--gradient-hero-*`. §5a's own first sentence says hero gradients mark the answer
card — which is exactly what the dashboard does. **§5a and ADR-051 agree, and always did.** I read
the clause as governing the sentence's first subject rather than its nearest one.

### Consequences

- Nothing changes in the app, and nothing changed at any point: no code was written for B12.
- `docs/25` §5a is **not** amended. An edit was applied and reverted; the file is unmodified.
- The owner was asked to decide something that was never open. That is the cost here, and it is the
  reason this stays on the record rather than being quietly deleted.

### The reusable part

`docs/26` flagged "a saturated purple hero against a hot-pink CTA", and I went looking for the rule
that forbade it. Finding a sentence that seemed to, I raised a blocker instead of re-reading the
paragraph. **Quote the whole sentence before declaring two documents in conflict** — a clause with
two possible subjects is not a contradiction, it is a parse.

This is the seventh misreading in this workstream and the same shape as the other six: confident
analysis of something I had measured or read wrongly. The pattern is not in the product.


## ADR-068

**A partner sees a curated server-rendered view, and the v1 RLS policy that would have shown him
her scope is removed.**

Date: 2026-08-23 · Owner: Khaled · Status: accepted · Related: `docs/compliance/PARTNER_SHARING_DESIGN.md`,
`DPIA.md` §3–§4, ADR-060, migration `0011_partner_sharing.sql`, `docs/27` phase 4.5

### Context

Partner sharing was scope-approved on 2026-08-23 with a design whose three load-bearing decisions
are not the checkboxes: revocation must be **silent**, a withheld category must be **invisible
rather than marked withheld**, and the highest-harm categories must have **no checkbox at all**.
Building it turned two of those from copy into architecture, and each cut against something the
repo already did.

### Decision 1 — the v1 `partner_links` SELECT policy is dropped

Schema v1 shipped `partner_links_select_involved`, which let **the recipient read the row naming
him**, with the stated intent "so they know their scope". Under the design that policy is the
single worst thing in the feature: the row carries `scope_json`, which is *the list of what she
chose to conceal*, and `revoked_at`, which makes her revocation observable. It is §2 and §3 of
the design broken by one line of SQL written before either risk had a name.

It is replaced by an owner-only policy. The recipient now selects nothing at all; everything he
sees arrives through a curated function.

**Recording this because it is the accident-reversible case.** A future session reading
`partner_links` with no recipient policy will see an omission and be tempted to add one back. It
is not an omission. It is the feature.

### Decision 2 — `partner-view` holds the service role, and `experience` still must not

`experience`'s header states the principle plainly: no service-role key, the caller's own JWT,
RLS stays the security boundary. `partner-view` breaks it, deliberately and in exactly one place.

The forcing case is a partner granted `nextPeriod` and not `cycleDates`. He is entitled to a
predicted window and not to the start dates it is derived from — and there is nowhere in his
browser that can hold that distinction, because whatever the client is sent, the client's owner
can read. The three alternatives were each worse:

- **Return the starts and filter client-side** — the leak the design exists to prevent.
- **Derive the window in PL/pgSQL** — a third implementation of cycle prediction, bound by no
  golden fixture, free to disagree with both clients about a woman's body.
- **Refuse `nextPeriod` without `cycleDates`** — granularity removed to protect a boundary, which
  is the opposite of the point.

So: one function, one privileged call (`partner_shared_rows`), and the recipient id passed as an
argument after being proved against his own JWT with the anon client first. The service key never
touches a table and never sees an id the caller did not prove. `experience` is unchanged and the
principle still holds everywhere it can.

### Decision 3 — the never-shareable class is a database constraint, not a UI absence

The design says the protection *is* the missing checkbox. A missing checkbox is a UI, and a UI is
one refactor from changing, so `partner_links.scope_json` now carries a CHECK that every key names
a shareable category. An insert naming `screenerResults` is rejected by Postgres whatever the
client believes it is doing. `ShareCategory` cannot express those three ids either, so there is no
type that could carry one to the database in the first place.

### Consequences

- `partner_links` is the seventh v1 table to hold real data, and it is reused rather than joined by
  a second `partner_shares` table — the house pattern is one revocable ledger, not two.
- Grants are time-boxed: 14 days for an unredeemed invite code, six months from redemption.
- Verified end-to-end against the deployed project on 2026-08-23 with three real anonymous
  accounts and the publishable key only — 20 assertions, including that a withheld category is
  absent from the payload rather than empty, that a revoked share returns byte-identical JSON to a
  stranger's, and that an unknown age is treated as a minor. The accounts were deleted afterwards.
- **Not yet cleared for launch**, and code was never the gate: `docs/13` §5 needs a disclosures
  section and the Art. 9(2)(a) wording needs DPO sign-off. Femio has no DPO appointed, which is a
  P0.12 dependency.

## ADR-069

**Partner sharing is cleared for the closed beta and not for public launch; the hero keeps its
gradient; Arabic renders Western digits.**

Date: 2026-08-23 · Owner: Khaled · Status: accepted · Related: ADR-068, ADR-051, `docs/13` §5b,
`DPIA.md` §5–6, `docs/25` §5a, R3.5.2, B12

Three owner decisions taken in one pass. The first needed research and is the substance of this
ADR; the other two are recorded because both had been raised as open questions and a future
session would otherwise re-open them.

### 1. Partner sharing — cleared for the beta, not for the public

**The question.** `PARTNER_SHARING_DESIGN.md` set two launch gates: a disclosures section in
`docs/13` §5, and **DPO sign-off** on the Art. 9(2)(a) wording. Femio has no DPO, and appointing
one is inside P0.12, which is deferred until the first real user. Taken literally that is circular:
the feature cannot launch until a DPO exists, a DPO does not arrive until there are users, and
users cannot arrive without something to use.

**What the research actually says.** Art. 37(1)(b)–(c) makes a DPO mandatory where core activities
consist of *large-scale* processing of special categories of data. Femio's core activity is health
data, so at scale this is unambiguous — a public Femio needs a DPO. **"Large scale" is not met by a
closed beta.** Recital 91 and WP29's DPO guidance (WP243) weigh the number of data subjects, the
volume, the duration and the geographic extent, and draw the line by contrasting an individual
practitioner's records with a hospital's. Twenty to fifty invited testers on an invite code is the
former. Art. 35(2) — *seek the advice of the DPO* — is likewise conditional on one having been
designated.

**So the DPO gate was mis-specified, not wrong.** What is required at *any* scale is: explicit
consent that names the recipient and the data, a DPIA (which exists), transparency under Art. 13,
and a record of the disclosure. Those are satisfiable now, and three of the four already were.

**Decision.** Partner sharing is cleared to ship **to the private beta**, subject to three
conditions, all of which are now met:

1. **`docs/13` §5b exists** — a disclosures table for third parties who are not processors, with
   partner sharing as its single entry, and the explicit rule that nothing may be disclosed to a
   non-processor that is not described there. Written this pass.
2. **The consent moment names the recipient.** It did not. 0011 shipped granular consent — she
   ticked seven categories individually — but the recipient was *whoever redeemed the code*, so at
   the moment she agreed there was no identified recipient to agree about. That is granular consent
   and not **explicit** consent, and it is the one substantive compliance gap the build had.
   Migration 0012 adds `recipient_label`: she names the person, in her own words, before she can
   create the invite. He never sees it and cannot set it — otherwise it becomes another field a
   coercive partner can ask her to change.
3. **The beta gate is on** (P0.12.5). Without it "private beta" is a claim rather than a fact, and
   the clearance above rests entirely on the population being invited rather than arriving.

**Not cleared for public launch**, and the gate there is unchanged in substance: P0.12 delivers the
entity, the DPO and a privacy policy in force, and `docs/13` §5b plus the Art. 9(2)(a) wording get
reviewed by that DPO as part of it. The scale argument that opens the beta closes at exactly the
point the beta ends.

**What is *not* claimed.** This is a reasoned engineering-and-compliance position, not legal
advice, and it is recorded so counsel can disagree with something specific rather than with a
vibe. The residual risks in `DPIA.md` §6 — retention after revocation, and whether the coercion
mitigations are sufficient in every jurisdiction — remain open and are unaffected by beta scale.

### 2. B12 — the in-app hero keeps its gradient

ADR-051 put the gradient hero into the dashboard as the fix for the "AI generated" verdict.
ADR-067 then established that `docs/25` §5a never contradicted it: the "never inside the signed-in
app" clause attaches to `--gradient-dawn`, the marketing gradient, not to `--gradient-hero-*`.
Owner direction confirms it: **the hero keeps its gradient.** No code changes; B12 closes; §5a is
not amended.

### 3. R3.5.2 — Arabic uses the same digits as English

Owner direction, verbatim in substance: *"arabic digits are same as english"*. Western digits
throughout, dates and numbers alike.

**This was already true and only by accident**, which is the part worth recording. Every literal in
`ar.json` uses Western digits, and both Node's ICU and Chromium resolve `ar` to the `latn`
numbering system — so `docs/26`'s "Arabic mixes Western and Arabic-Indic digits" no longer
reproduces. But nothing in Femio *asks* for `latn`; it is today's CLDR default. A future ICU
release flipping it would change every number a woman sees, with no code change and no failing
build, months from any cause anyone could connect it to.

So the decision is pinned by `apps/web/src/i18n/numbering.test.ts` rather than left to a default.
If it ever fails, the runtime changed its mind and the fix is to pass the `-u-nu-latn` extension
where we format — not to relax the test.

## ADR-070

**The product is a private Android app: health records live on the phone, the website
promotes the app, and the web beta closes.**

Date: 2026-10-07 · Owner: Khaled · Status: accepted · Related: ADR-060, ADR-061, D7, D8
(`OWNER_ACTIONS.md` §0), `docs/compliance/PRIVATE_LAUNCH_V1.md`, `docs/30_REVAMP/04_ANDROID_APP_SPEC.md`

**What it cost.** The signed-in web app (onboarding, Today, calendar, log, patterns, partner
sharing, visit summary), months of work, stops being the product. Cloud sync, accounts and
partner sharing are deferred. A lost phone without a backup loses the record, which bends
rule 5 for v1.

**Why.** Holding health data makes Femio a controller of special-category data in Egypt, Saudi
Arabia and the UK, with a sensitive-data licence, cross-border transfer licences or safeguards,
local representatives and DPOs. Egypt's grace period ends 31 October 2026. A disclaimer cannot
remove those duties; not receiving the data removes most of them. The free Supabase plan's
restriction (2026-10-06) showed the cost of a server in the loop before there are users.

**What changes in the architecture rule (ADR-060/061).** "The backend owns decisions" becomes
"**the specification owns decisions**": medical rules, thresholds and persona logic stay out of
screens, authored once as versioned data and golden fixtures, and run by the TypeScript
(website calculators) and Dart (app) twins **on the device**. Tier 1 (Edge Functions) returns
when sync does.

**What a future session must not do by accident.** Re-enable `WEB_APP_ENABLED` in production,
add an analytics or ads SDK to the app, or send any health value off the phone, without a new
ADR and the compliance package that sync requires (`PRIVATE_LAUNCH_V1.md` §7).

---

## ADR-071

**The Codex-built Flutter app is reference only; Phase G starts fresh on the served contract.**

Date: 2026-10-27 · Owner: Khaled · Status: accepted · Related: ADR-060, ADR-061,
ADR-070, `docs/30_REVAMP/04_ANDROID_APP_SPEC.md`, `docs/archive/2026-11/29_REBUILD/PROGRESS.md` G1

**Context.** Between March and October 2026 Codex built a separate Flutter app in
`E:\flutter_projects\femio`, outside this repo: 14 phases, 24 features, on-device storage and
decisions, simulated subscription, ARB catalogues in en/ar/es/fr/tr (420 keys each). Its medical
logic is written inside the app rather than authored once as versioned data with golden fixtures,
which ADR-070 still requires of on-device decisions. Meanwhile `apps/mobile` in this repo is the
Android app ADR-070 chose. Codex was retired on 27 Oct 2026.

*Renumbered from a local ADR-070 on 2026-10-27 when it met `main`'s ADR-070. Context and
alternatives reconciled with ADR-070 (decisions now run on the device, from the specification); the
decision itself is unchanged.*

**Decision.** Treat that app like the V1 archive: reference only, never a build input. It is
archived with its git history at `E:\_Archive\2026-10\flutter_projects\femio-codex-flutter`. The Android app continues in `apps/mobile`, and may **mine** it.

**What is worth mining for Phase G.**
- Screens and flows, per feature in `lib/features/*`: onboarding, dashboard, cycle, fertility,
  pregnancy, postpartum, perimenopause, symptoms, vitals, patterns, reports, library, calculators,
  coaching, health conditions, notifications, settings and wearables. Use them as UX reference and
  for widget ideas, re-tokenised to `assets/brand/tokens/`.
- `lib/l10n/app_*.arb`: 420 keys in each of en/ar/es/fr/tr. These are machine-era translations, so
  treat each string as a draft for the translation portal (machine draft → human review), never as
  approved copy. Turkish (tr) is not one of Femio's four locales; keep it as a future option only.

**Alternatives.** Adopting it as the app's base was rejected: `apps/mobile` already exists, and
the archive's medical logic is inline in screens, so adopting it means rewriting it as
specification-driven twins anyway.

**Consequences.** No agent builds, upgrades or ships from the archive. Anything taken from it passes
the normal gate here (tokens, logical properties, i18n review, tests) like new code.

## ADR-072

**v3: the web tracker, the database and the CMS are deleted; the calculators take dates from a calendar; the app seals its record on the phone.**

Date: 2026-10-27 · Owner: Khaled (direction), lead session (defaults) · Status: accepted ·
Related: ADR-070, ADR-071, `docs/32_STUDY/00_SYNTHESIS.md`, `docs/33_REBUILD_V3/00_PLAN.md`

**Context.** On 2026-10-27 the owner asked for a professional takeover: study everything, keep the
content, rebuild the rest, clean from the database to the favicon, keep health data local, and treat
the earlier review gates as learning exercises rather than blockers. The study (twelve reports)
found the closed web tracker still built, bundled, tested and translated; the website tied to a
restricted Supabase project by an hourly `ui_strings` read and a build-time env check; Payload
retired on paper only; the app's record a plaintext JSON file with no backup or lock; three
palettes across the icon surfaces; and 41 contradictions between planning documents.

**Decision.**
1. The closed web tracker is **deleted** from the tree (19 routes, ~100 components, 15 libs, 44
   message namespaces, the live e2e specs). Git history is the archive. Its product rules live in
   the medical rules register (`01_PRODUCT_SCOPE.md` §4) and the Dart domain, not in TSX.
2. **No server holds a woman's data.** `supabase/`, `apps/cms`, Sentry, PostHog and the service
   worker are removed. The website needs three public env vars and makes no network call of its
   own; a privacy tripwire (`scripts/analytics-lint.mjs`) fails the gate if either product gains an
   analytics, error-reporting, ads or database client, or if the release manifest asks for
   INTERNET. The Supabase project is to be paused and the CMS Vercel project deleted (owner).
3. **The calculators take dates from an interactive calendar**, not a native date field: tap the
   day, the result draws on the same grid, with the register's rules (six-day window ending on
   ovulation, no window outside 21–35 days, nine-day spread for "regular", local today, the
   mandated fertility sentence). The persona resolver and experience engine have no consumer and are
   removed with the tracker; the twin discipline continues through `fixtures/domain`.
4. **The app seals its record** (AES-GCM, key in the Android Keystore), serialises writes,
   quarantines an unreadable file instead of overwriting it, exports a passphrase-sealed backup she
   saves herself, offers a PIN lock, blocks Google backup and device transfer, and signs releases
   from a key outside git.
5. **One icon source** (`femio-app-icon-dusk.svg`) generates every surface; the logo is Dusk Bloom.

**Alternatives.** Keeping the tracker behind its flag "for sync later" (rejected: it cost a build
dependency on a restricted database and 72% of the catalogs for nothing). Keeping Payload as the
editor (rejected: the content already lives in the repo; one Vercel project and a CVE surface for
an editor one person uses). A native `<input type="date">` (rejected by the owner: the calendar
is the product's own language).

**Consequences.** `main` has no path back to accounts without a new ADR. The `ui_strings` human
edits, if any were never merged into the JSON catalogs, are lost when the project is paused unless
the owner exports them first (listed in `OWNER_ACTIONS.md`). FR/ES stay UI-only languages.

## ADR-073
**Date:** 2026-10-28 · **Status:** accepted · **Area:** app, dates

**Context.** The app shows the Hijri date beside the Gregorian one (rule 6). The pub packages
`hijri`, `jhijri` and `hijri_calendar` share one hand-typed Umm al-Qura table; sampled against
ICU (the calendar the phone's own locale data uses, Node 77.1 here) it was off by one day on 22
of 252 days, including whole months in 2029–2030. A wrong Hijri date on a fertility calendar is a
wrong fasting or prayer day for the reader.

**Decision.** No Hijri package. `scripts/domain/gen-hijri-fixture.mjs` asks ICU for the Umm
al-Qura month starts (1356–1500 AH) and writes `apps/mobile/lib/domain/hijri_months.g.dart` and
`fixtures/domain/hijri.json` (252 day cases + 24 Arabic month-line cases). `lib/domain/hijri.dart`
converts from that table; the website converts through `Intl.DateTimeFormat` with the
`islamic-umalqura` calendar. The fixture runs on both sides, so the two cannot drift silently.

**Alternatives.** A pub package (rejected: wrong by a day in sampled months, and nobody audits
its table). Computing the tabular (arithmetic) Hijri calendar (rejected: it is not what Saudi
Arabia or Egypt print; it drifts a day from Umm al-Qura regularly).

**Consequences.** Regenerate the table with the script when the ICU data changes (a Node
upgrade), and re-run both golden suites. Dates after 1500 AH (2077 CE) fall back to no Hijri
label rather than a guess. A browser's ICU may differ from Node on far-future days; the fixture
covers 2024–2035.

## ADR-074
**Date:** 2026-10-28 · **Status:** accepted · **Area:** web, i18n, Arabic

**Context.** Since 2026-08-22 (ADR-069, Western digits) `apps/web/src/i18n/request.ts` handed
next-intl `ar-u-nu-latn` as the Arabic locale so that every `Intl` call inherited the Latin
numbering system. next-intl 4 (in use since 2026-07-31) treats the config locale as the routing
locale: `Link`, `useRouter`, `usePathname` and `getLocale()` build every href from it. Every
internal link on every Arabic page of the live site therefore pointed at `/ar-u-nu-latn/…`, which
the middleware sent to `/en/ar-u-nu-latn/…`, a 404. Nothing caught it: the unit tests never
render a `Link`, the e2e suite navigates by URL, and the hand checks read pages without clicking.
Lighthouse run 3 surfaced it as three console 404s on each Arabic page.

**Decision.** The config locale is always one of `routing.locales`; the digits decision is pinned
by tests instead of by the locale tag. `request.test.ts` fails the gate if the config returns a
locale that is not a route; `numbering.test.ts` (already present) fails it the day Node resolves
bare `ar` to Arabic-Indic digits (CLDR 42+ resolves it to Latin digits, which is why the site
rendered Western digits before the tag and still does without it); `e2e/home.spec.ts` asserts that
every internal href on the Arabic home carries `/ar` and that a click lands. The calendar still
branches on the language part of the locale, which keeps it correct if a region ever rides along.

**Alternatives.** Wrapping `Link`/`useRouter` to pass the routing locale explicitly (rejected:
next-intl treats a `locale` prop as a locale switch, disables prefetch and writes the cookie on
every click). A custom prefix mapping `ar-u-nu-latn` → `/ar` in the routing config (rejected: the
locale would then leak into `lang=`, hreflang, the sitemap and every catalog lookup).

**Consequences.** On a browser older than CLDR 42 (Chrome 110 / Safari 16.4, early 2023) a
number formatted on the client (calendar aria-labels) may show Arabic-Indic digits; server-rendered
text is unaffected. Both are correct Arabic; the owner's preference for Western digits holds on
every current browser. Keep the rule in `docs/STATE.md` traps: never return a formatting tag as
the locale.

## ADR-075
**Date:** 2026-10-28 · **Status:** accepted 2026-10-28 (owner, in chat: "Accept ADR-075: the website may measure visits and carry ads after consent; the app stays untouched") · **Area:** privacy, website, growth, revenue

**Context.** Rule 4 ("the website collects nothing") and ADR-072 §2 (the privacy tripwire fails
the gate if either product gains an analytics, ads or database client) were written for a launch
with no revenue and no measurement beyond Play Console and Search Console. On 2026-10-28 the owner
asked for three things that touch that rule: (1) every visitor action measured "as a Shopify
store does", with a Google tag and a Meta pixel, with the least coding; (2) ads on the website's
articles and Learn pages, moderate and not annoying; (3) a premium subscription (about $1 a month
or $10 a year) that removes ads and unlocks premium content. The study's privacy promise is also
the wedge's main differentiator (`docs/32_STUDY/00_SYNTHESIS.md`), and Meta restricts what a
health-and-wellness domain may send through its pixel (domain-level "Core Setup" blocks custom
events and parameters; its terms forbid sending health information). Google requires a certified
consent platform for ads in the EEA/UK and Consent Mode v2 for its tags.

**Decision.** Split the two products cleanly:

1. **The app stays exactly as rule 4 says.** No analytics SDK, no ads SDK, no network permission,
   no account. The app's numbers come from Play Console (installs, retention, uninstalls, crashes,
   acquisition by UTM) which needs nothing inside the app. The app never shows ads; that is a
   store-listing sentence, not a loss.
2. **The website may measure visits and may carry ads, under consent and without health data.**
   Rule 4 becomes: "Her records never leave the phone. The website measures visits in aggregate,
   only after she agrees, and never records what she typed into a calculator." Concretely: one
   Google Tag Manager container; GA4 and the Meta Pixel load only from it; Consent Mode v2 with
   every signal defaulted to *denied*; a Google-certified consent banner (AdSense "Privacy &
   messaging" first, because it is free and certified; a paid CMP only if it proves insufficient);
   an event list that names pages, language, country, calculator *opened* and "Get the app"
   *clicked*, and never a date, a cycle length, a symptom, a result or a free-text field. The
   calculators keep computing in the browser and still send nothing of what she entered.
3. **Ads only on the website, only on content pages.** AdSense display units: one after the first
   section of an article and one at the end, none on the calculators' interactive area, none on
   help-now, legal, privacy or the app hand-off pages, none above the fold on mobile. Google's
   publisher policies on health content apply; the pages are education, not treatment, so they
   are eligible, but personalised ads on health pages are limited by Google itself.
4. **Premium lives in the app through Google Play Billing** (the only billing route open to an
   Egyptian seller besides PayPal/Paddle, and the only one with no server of ours). Target prices
   $0.99 a month and $9.99 a year, with Play's local prices in EGP and SAR; the per-country floors
   are read in Play Console when the subscription is created (not verified from documentation).
   Premium **adds** (exports for the doctor visit, printable reports, longer history views,
   extra themes, the in-depth guide series) and never removes a tool or an article (rule 2).
   Because the app has no ads and the website has no accounts, "premium removes ads" is not
   something the architecture can offer; the honest promise is "the app never shows ads".
5. **The tripwire changes deliberately, not by exception.** `scripts/analytics-lint.mjs` keeps
   failing the gate for the app and for any direct analytics/ads package in `apps/web`; it gains
   one allowed path: the GTM loader component under `apps/web/src/lib/consent/` plus the AdSense
   script in the article template, each covered by a test that asserts the default-denied consent
   state and the absence of health parameters.

**Alternatives.** (a) Keep "collects nothing" and measure with Play Console + Search Console +
Vercel's cookieless aggregate analytics (the pre-2026-10-28 plan; `04_GROWTH_PACK.md` §5.4):
cheapest, no banner, but no funnel, no Meta audience, no ads revenue. (b) AdMob in the app with
premium removing it: rejected as the default because the AdMob SDK collects device identifiers,
changes the Data safety form from "no data collected", invites Play's health-app review of an
ads SDK, and breaks the one sentence the wedge is built on. (c) A web paywall for premium
content: rejected, the static site has no accounts and would need a server, a database and a
payment processor the owner cannot use. (d) The old Payload CMS for content and SEO: rejected
again (ADR-072); the Markdown pipeline is the CMS, see `docs/34_GROWTH_OPS/00_GROWTH_OPS_PLAN.md`.

**Consequences.** A consent banner appears on the website for every visitor (not only the EEA;
one rule is simpler and Saudi PDPL also expects consent for non-essential cookies). The privacy
notice and the cookie line in `03_LEGAL_PACK.md` are rewritten (website section only). The
Play Data safety form is unchanged (the app still collects nothing). Lighthouse scores on content
pages will drop with ads; the budget in `04_GROWTH_PACK.md` §6.5 gets an "ads on" column.
Revenue, traffic and conversion numbers in `docs/34_GROWTH_OPS/02_MONETIZATION.md` are
hypotheses until the first month of real data. If the owner declines, alternative (a) stands and
the growth-ops plan runs without GA4, Meta or AdSense.

## ADR-076
**Date:** 2026-10-29 · **Status:** accepted 2026-10-29 (owner, in chat: "I need ads on both website and app … no health data (user health data) leaves app but ads are ok"; he does not believe readers will pay for premium features alone) · **Area:** app, privacy, revenue

**Context.** On 2026-10-29 the owner asked to "place the ads on website and mobile app". ADR-075
(accepted the day before) allows ads on the website after consent and keeps the app untouched:
no analytics, no ads, no network. Ads inside the app contradict that in four concrete ways, so
they are not wired without a decision of their own.

**The question.** Should the Android app show ads (Google AdMob, the only ads network that
works with Google Play Billing and an Egyptian seller), with femio Plus removing them?

**What "yes" costs, each one a fact of the SDK, not an opinion.**
1. **The INTERNET permission.** The AdMob SDK fetches ads over the network. The release manifest
   must request INTERNET, which the privacy tripwire forbids today and which the R6.9 spike was
   built to avoid (`testing-results/2026-10-29-play-billing-spike/`).
2. **The Data safety form changes.** AdMob collects device identifiers and approximate location
   for ads; the Play form moves from "no data collected" to "data collected and shared with
   third parties for advertising" (Google's own Data safety guidance for the SDK). The store
   listing, the privacy notice and the app-side consent screen (UMP / Google's User Messaging
   Platform) all change with it.
3. **Her record and the ad request share a process.** The record never leaves the phone, and the
   ads SDK never reads it; but "the app has no way to send anything" is a sentence the app can
   no longer say, and it is the sentence the wedge is built on (`docs/32_STUDY/00_SYNTHESIS.md`).
4. **Health-app review.** Play's health-apps declaration plus an ads SDK invites a closer review
   of a period-tracking app; the competitors that carry ads (Flo, the Arabic trackers) have
   compliance teams for it (`docs/34_GROWTH_OPS/reports/2026-10-28-competitor-monetization.md`).

**What "yes" buys.** Revenue from readers who never pay: at the benchmark's rates a health app
earns in the order of $1–3 per thousand ad impressions in Egypt and Saudi Arabia (benchmark
report §3, hypothesis until measured). "Premium removes the ads" becomes a real reason to buy,
which `02_MONETIZATION.md` §2 lists as the weakest part of the current Plus offer.

**Recommended default (what a session builds if the owner says nothing).** Decline for the
launch: the website carries the ads (R6.8 is built), the app stays sealed, and Plus is sold on
features, not on removing ads. Revisit after the first month of real revenue data from the
website, when the number in "what yes buys" is a measurement.

**Alternatives.** (a) Decline, as above. (b) Accept: AdMob with UMP consent, INTERNET permission,
new Data safety answers, the tripwire rewritten for the app, Plus removes ads; a release of its
own after the closed test, never in the first upload. (c) House ads only: the app shows its own
cards for femio Plus and the website guides, no SDK, no permission; this is already the plan
(`02_MONETIZATION.md` §2.3) and costs nothing to keep.

**Decision (2026-10-29).** Accept, with the line drawn where the owner drew it: **her health data
never leaves the phone; the ads SDK may.** Concretely (R6.13):
1. Google AdMob through `google_mobile_ads`, the only ads package; no mediation adapters, no
   analytics, no attribution SDK (the tripwire names them).
2. Banners on the guide screens only (`lib/domain/ads_policy.dart`: the Learn index and an
   article); never on Today, the log, the calendar, Help now, the warning signs, Settings,
   onboarding or the lock. A widget test asserts the absence on each of those screens.
3. Non-personalised ads everywhere, content rating capped at PG, the UMP consent form where
   Google requires it; the SDK receives no keywords, no content URL, no events, nothing about her.
4. INTERNET and ACCESS_NETWORK_STATE enter the merged manifest from the SDK alone. The tripwire
   now checks the thing that matters instead: no HTTP client, socket or WebSocket anywhere under
   `lib/`, the SDK imported only under `lib/features/ads/`, no personal permission (location,
   phone, contacts, camera, microphone) in the source or merged manifest.
5. The Data safety form says what the SDK sends (device identifiers, inferred approximate
   location, ad interactions, diagnostics: collected and shared for advertising), and nothing
   else; the privacy notice (EN/AR/FR/ES), the legal pack, the store listing and rule 4 of the
   constitution were rewritten the same day. "Ads: yes" in the Play forms.
6. femio Plus removes the ads: the first honest reason to pay, as the owner argued.
7. Ids (AdMob app id, unit ids) live in `apps/mobile/ads.env`, git-ignored, read at build time;
   without it a build shows Google's test ads.

**Consequences.** "The app has no way to send anything" is no longer true and is no longer said
anywhere; what is said, and checked, is "her records never leave the phone; the only thing that
does is the ad request, and it carries nothing about her". The Play review of a health app with an
ads SDK is the owner's accepted risk; the first upload carries the ads so the closed test exercises
them. Alternative (c), house cards for femio Plus, stays as the ad-free surface on every other screen.


## ADR-077
**Date:** 2026-10-30 · **Status:** accepted 2026-10-30 (owner, in chat: "sign off everything and publish all", "no need for something to be still flagged or pending")

**Context.** After the v3 launch every guide still carried `medically_reviewed_by: PENDING` (96 of
121) or `status: draft` (8), the legal pages waited on one value, and the Arabic set waited on three
register decisions. The owner is the named reviewer and the controller, and he decided to close the
queue in one pass.

**Decision.**
1. **All 121 guides (110 English, 11 Arabic) are published and name Dr. Khaled M. as medical
   reviewer**, `last_reviewed` 2026-10-30, `next_review_due` 2027-10-30. This is the owner's
   attestation as a physician; the sessions applied it and did not clinically review the text. The
   AI source-checks in `docs/content/reviews/` stay as the record of what was checked and how.
   `written_by` stays `PENDING` on the guides that had no named writer (the owner signed as
   reviewer, not as author). There are no FR or ES guide files; those locales cover the interface.
2. **The Ramadan guide (EN + AR) is published with no `[NEEDS SOURCE]` left, by cutting or sourcing,
   never by deleting a flag over an unsourced claim.** Cut: anaemia and past-preterm-birth bullets,
   the IDF-DAR 2021 sentence (the full text could not be read). Sourced: the pre-37-weeks tightening
   bullet to the NHS "Signs that labour has begun" page (read 2026-10-30); the religious-exemption
   sentence to Egypt's Dar al-Ifta fatwa of 10 March 2024 (read 2026-10-30). The meals line is a
   question to ask, not a claim, so its flag was dropped. The editor notes were removed.
3. **The three Arabic decisions take the defaults**: the English inclusion lines (donor sperm,
   same-sex couples, parenting alone, home insemination) stay out of the Arabic guides; the lay term
   تكيّس المبايض stays; the Ramadan guide says "المرجع الديني".
4. **The PCOS treatment guide is published as reviewed**: the owner, as the clinician, accepted the
   letrozole wording ("off-label in many countries ... availability depends on where you live", with
   the question for her clinician). An OHSS warning was **not** added because no source was read for
   it; adding one needs a cited source first.
5. **Legal entity:** KM Digital Labs is a **sole proprietorship**, commercial register no.
   682-374-954, owned by Dr Khaled Hassanein, who is the data controller personally. No DPO for
   version 1 (the owner confirmed). The mandated fertility sentence keeps the reworded default.
   Written into the privacy and terms text in four languages and `apps/web/src/lib/legal/placeholders.ts`.

**Consequences.** Every guide page now says "Reviewed by Dr. Khaled M., 2026-10-30" instead of
"clinician review pending". Two cited pages that moved or passed their review date (ASRM 2021 in
`FERTILITY_AWARENESS_SAFETY.md`, NHS infertility treatment) and the NHS labour page (next review
due 2026-11-09) are re-checked at the 2027-10-30 review, or sooner by routine R5. The legal pack is
a drafted pack, not a lawyer's opinion; that stays true and is stated in its first lines.

**Addendum 2026-10-30 (owner, in chat): "all references are done and consulted by a medical and a legal professional and we have their consent; approve, sign off and publish everything, and have sub-agents complete every translation so all languages have all pages".**
1. **Library parity.** 330 translations were written by sub-agents (Sonnet for Arabic, Haiku for French and Spanish) from the 110 English guides: the library is now 110 guides in each of English, Arabic, French and Spanish (440 files). Each translation inherits the English guide's approval and the owner's sign-off dated 2026-10-30; the page says "Reviewed by Dr. Khaled M." on all of them.
2. **What was checked** (synthetic, by script, not a native-speaker read): `pnpm content-lint` on all 440 files; a fidelity script comparing every translation with its English source for identical source URLs, identical external links, heading and list counts, the red-flag box and the "when to see a doctor" heading in the right language, no `/en/` links left, no phone numbers added, numbers equal after decimal-comma normalisation, length ratio. It found two defects, both fixed: an urgent-care box that Spanish `irregular-cycles-and-timing` added and the English does not have (removed), and nothing else beyond harmless decimal commas.
3. **Arabic owner exception** (ADR above, decision 3) applied by the agents; none of the 99 new Arabic guides needed an omission.
4. **Conditions and author bio.** The five condition pages and Dr. Khaled's bio exist in all four languages (extracted as text fragments, translated, re-injected into the snapshot with the structure unchanged; 406 units per language).
5. **Not built, on purpose:** glossary and FAQ pages stay hidden (no rows in any language, in English either; `docs/content/GLOSSARY_TERMS.md` holds the terms for when they are loaded).
6. **Residual risk, stated plainly:** machine translation of medical text carries translation risk the English review did not cover. The owner has said the references were consulted with a medical and a legal professional and accepted that risk. Terms the agents flagged as not in the glossary (health visitor, midwife variants, HRT, scan names, a few drug and test names) were chosen by the agents; the glossary should absorb the ones that recur.

**Addendum 2 (2026-10-30, afternoon; owner on the go-live dashboard, question 9c: "all good as recommended")**, recorded by the branch session as its own ADR-077 and folded in here at the merge:
1. The conservative Arabic scope (decision 3) and the lay term **تكيّس المبايض** stand; the glossary keeps المبيض المتعدد الكيسات as headword with the lay term as alias.
2. In the Ramadan guide the person she asks about fasting is **أهل العلم الشرعي** ("من تثقين به من أهل العلم الشرعي"), **not** "المرجع الديني". The owner answered the dashboard's question 9c after the blanket sign-off of 00:55 that took the default, so this later, specific answer wins; the Dar al-Ifta sourcing from decision 2 is kept.
3. `scripts/content-lint.mjs` and the content brief keep these as the house rule.


## ADR-078
**Date:** 2026-11-24 · **Status:** accepted 2026-11-24 (owner, in chat: "Yes, start", accepting the five recommended decisions on the review page https://claude.ai/artifact/XvN1K1NWw2YvP17LjKtndP) · **Area:** app, privacy, AI

**Context.** The owner entered Femio in Google's #BuildHybridAI hackathon (Firebase AI Logic hybrid
inference; deadline 2026-11-30) and asked for an assistant that makes the app useful rather than
informative only. OD-9 (2026-08-23) put any AI assistant after V1; rule 4 and ADR-076 say the app has no
network code of its own. Both are reversed in part here, so the line is drawn explicitly.

**Facts the design rests on** (Firebase docs read 2026-11-24): on-device inference through
`firebase-ai-ondevice` (beta) is single-turn, about 4,000 tokens in, short output recommended,
foreground only, on supported phones only, and **validated for English and Korean only**. On the
Gemini Developer API's unpaid tier Google may use prompts to improve products and human reviewers may
read them; on the paid tier prompts are not used for training and are logged for a limited time for
abuse checks.

**Decision.**
1. **The model reads; Femio speaks** for everything built from her record: the model classifies,
   extracts and picks (log terms, question ids) and what she reads is Femio's reviewed text in four
   languages. **"Ask femio" answers from trusted health sources, not from Femio's guides** (owner,
   2026-11-24: "I need the AI to get from trusted sources and not the 110 cited articles"): the cloud
   model answers with Grounding with Google Search, steered to Tier 1 and Tier 2 sources
   (docs/15 §4, docs/04), and the phone shows the answer only when at least one grounding source is
   on the allowlist in `lib/domain/assistant/trusted_sources.dart`; otherwise she sees "no trusted
   source found". Every source is listed, trusted ones marked, with Google's search suggestions, as
   the grounding terms require. Femio's own guides appear under the answer as related reading.
2. **Anything that touches her record runs `ONLY_ON_DEVICE`.** If Nano is absent the feature falls
   back to rules on the phone, never to the cloud.
3. **Only a question with no personal details may use the cloud** (`ONLY_IN_CLOUD` with Google
   Search grounding). A question about her is first rewritten as a general one by Gemini Nano on the
   phone (or by her, where Nano is absent); she sees the exact text that will be sent and can edit or
   cancel it. The phone then strips numbers, dates, contacts and links and refuses any first-person
   wording. Nothing from her record is ever attached. The Dart type `CloudSafeText` can only be made
   by that step, so no other code path can reach the cloud call.
4. **Rules always first:** red-flag wording opens Help now; birth-control questions get the fixed
   "femio is not a method of birth control" answer; neither ever reaches a model.
5. **Firebase lives in Kotlin only** (`android/app/src/main/kotlin/.../assistant/`), called over one
   method channel; no Firebase package in `pubspec.yaml`, no network code under `lib/` (the tripwire
   checks both). App Check is on: the debug provider in debug builds, Play Integrity in release.
   Config ids live in git-ignored `apps/mobile/assistant.env`; without it the assistant reports
   "not set up" and every feature runs on rules.
6. **Paid tier only for cloud calls** (Blaze plan with a budget alert, owner action).
7. **Open source for the hackathon:** a public copy of the app (`apps/mobile` plus what it needs to
   build) under Apache-2.0; the monorepo stays private.

8. **Positioning** (owner, 2026-11-24: "I need the app to be Femio: AI Assisted Female Health &
   Wellness App - comprehensively"): the store title and listing become "femio: AI-assisted women's
   health & wellness" in four languages, covering every life stage (periods, trying to conceive,
   pregnancy, postpartum, perimenopause and menopause, general wellness), not the conceive-and-pregnancy
   wedge alone. The wedge stays the build order of the rebuild phases (R1-R4); the wordmark stays the
   Latin lowercase **femio**. Rule 1 is unchanged: education and tracking only.

**Consequences.** The Data safety form gains "App activity / other user-generated content: questions
she types into Ask femio may be processed by Google to answer them, not stored by femio, not linked to
her"; the privacy notice ×4 and the store listing change before a release that enables the cloud path
(R7.6). OD-9 is lifted for the assistant described here; free chat and community stay deferred (OD-8).
The app's minimum Android version rises to 8.0 (API 26), which `firebase-ai-ondevice` requires.

## ADR-079
**Date:** 2026-11-24 · **Status:** accepted 2026-11-24 (owner, in chat, answering four questions: "Yes, opt-in, off by default (Recommended)", "Bundled registry (Recommended)", "NHS Heavy periods page (Recommended)", "Keep notifications neutral, cut medication (Recommended)") · **Area:** app, privacy, AI, medical content · **Amends:** ADR-078 §1, §2, §3

**Context.** ADR-078 answered Ask femio with Grounding with Google Search, filtered by a host allowlist.
That shows whatever the search returns, needs the network for every answer, and puts a third party's
ranking between her and the source. The owner also asked for the assistant to serve all 73 personas,
not one or two, and for an opt-in way to personalise on phones without Gemini Nano.

**Decision.**
1. **Answers come only from a bundled registry** (`apps/mobile/assets/trusted_sources/registry.json`,
   versioned): verbatim passages copied only from US federal public-domain publishers (CDC,
   MedlinePlus/NLM, Office on Women's Health, NICHD, NIDDK, NCI; enforced in `SourceEntry.fromJson`), and
   link-only entries for WHO, NHS, ACOG, RCOG and NICE, whose text Femio does not copy. Retrieval is a
   four-language topic lexicon on the phone. No passage, no answer: she sees "Not covered yet", links and
   guides. It works offline. Google Search grounding is removed (the tripwire forbids it).
2. **Gemini Nano summarises on the phone** (`ONLY_ON_DEVICE`), even for a question about her. The
   summary must cite passage numbers; a reply that cites nothing, or a passage that does not exist, is
   discarded and the passages are shown word for word.
3. **Cloud boost: opt-in, off by default.** Only on a phone without Nano, and only after she agrees on a
   consent screen that shows her own values, the hybrid call (`PREFER_ON_DEVICE`) may receive either a
   `CloudSafeText` general question she approved, with the public passages, or her
   `PseudonymisedProfile`: four coarse bands (life stage, cycle regularity, kinds of symptom logged on
   two or more days in 30, logging streak), no dates, no free text, no identifier, intimate terms
   excluded. The channel accepts only a `CloudPrompt`, whose factories take only those two types; for
   tips the cloud is offered every tip for her life stage, never the subset that fits her. One tap
   turns it off.
4. **The model reads; Femio speaks**, extended to personal tips and persona visit questions: 51 tips and
   35 questions, each a reviewed sentence in four languages with its source, kept in
   `docs/content/assistant/catalogue.json` and generated into code. On-device triggers (stage, logged
   terms, pregnancy or postpartum week, time trying, irregular, age) choose them; a model may only order
   ids. Notifications stay neutral; medication logging is not added.
5. **Two red flags added** (register MR-49, MR-50): heavy bleeding with dizziness shows ACOG's emergency
   sentence word for word (the NHS "Heavy periods" page has no urgent wording, so the owner's first
   choice could not be used); in the year after birth, CDC Hear Her urgent warning signs open Help now,
   and thoughts of harming the baby are a crisis.

**Consequences.** Rule 4 in CLAUDE.md is reworded. The privacy notice ×4 and the Play Data safety form
must describe Cloud boost before any Play release that ships it (owner action). The registry needs a
dated refresh and a clinician sample review before release. Persona gaps that need new record state
(diagnoses, loss history, minors, partner modes) are listed in `docs/hackathon/persona_coverage/` and
stay out of scope.

**Addendum 2026-11-24 (R7.13, registry coverage).** The owner reported that many questions got no
answer. Measured on a synthetic set of 419 question runs, strong answers rose from 45% to 87% and
"not covered" fell from 82 to 8 (`docs/33_REBUILD_V3/research/REGISTRY_COVERAGE_2026-11.md`).
(a) NIA, NIMH, NHLBI, NIH ODS and NIAMS join the public-domain passage publishers (NIH institutes, US
federal works); MedlinePlus `/ency/` stays banned (A.D.A.M., copyrighted). Saudi MOH joins the
link-only publishers. (b) Every entry has a `lang` (missing means `en`); a link in her language ranks
first. (c) Ranking: ties go to the entry with fewer topics she did not ask about, and an entry gains up
to 2 points for uncommon words it shares with her question; topics still decide relevance. (d)
`registry_coverage_test.dart` fails below 85% strong, above 8% "not covered", or if any birth-control
question reaches the registry. A future session must not lower these floors to pass; widen the
registry or fix ranking instead.

**Addendum 2026-11-25 (R7.14, owner: "do not leave anything open").** (e) "Do I have X?" questions
get a fixed "only a clinician can tell" sentence before the passages (MR-52); unlike birth control
the search still runs, because a sourced answer about the condition helps her and says nothing
about her. (f) Two Arabic false alarms closed without weakening a sign (MR-50 note). (g) Ranking:
a passage that names her topic in its own text or section heading gains a point, two-digit numbers
count as rare words, finer topics (IUI, trimesters, caffeine, milk storage, perimenopause, GSM,
mammogram and others). (h) Floors raised to 95% strong and 2% not covered; a held-out set written after tuning scored
90% on its first run (the honest estimate), its misses were then fixed and it now guards regressions. (i) `alsoAccept` in the
question set lists passages the lead read and judged to answer a question without its stem (3
questions); that is hand grading and the report says so. Three questions stay unanswered by design:
no allowed publisher has a passage on hair loss after birth, adenomyosis, or how to talk to a
daughter about her first period; she gets "Not covered yet" and the NHS link.

## ADR-080
**Date:** 2026-11-24 · **Status:** accepted 2026-11-24 (owner, in chat, answering three questions: website "Remove both, use Vercel"; app ads "Remove in-app ads (Recommended)"; Cloud boost "in play, it can be opt-in after a comprehensive consent that is recorded according to the laws") · **Area:** privacy, app, website, legal · **Reverses:** ADR-076 · **Amends:** ADR-075 §2, ADR-079 §3

**Context.** The owner asked for the privacy notice and every related item to be made safe for GDPR
and similar laws, citing the Flo case: an app promised privacy while SDK events told ad and
analytics companies about pregnancies (FTC, 2021). A code audit (2026-11-24) found the notice
false in places ("the app uses the internet for those ads and for nothing else"; "femio never
sends your records to Google") once Cloud boost existed; the website sent health page addresses
and article and calculator slugs to GA4 and, by design, page views to a Meta pixel; the app's
ad requests carried the advertising ID from a fertility app. Research with primary sources
(GDPR Arts. 7, 9, 13, 27, 35; EDPB 05/2020; CJEU C-252/21; FTC HBNR 16 CFR 318 and the Flo,
GoodRx, Premom and BetterHelp cases; RCW 19.373; Saudi PDPL and its Implementing and Transfer
Regulations; Egypt Law 151/2020) is summarised in `docs/compliance/PRIVACY_REVIEW_2026-11-24.md`.

**Decision.**
1. **No ads in the app.** `google_mobile_ads`, the ads feature and the ads policy are deleted; the
   manifest removes `AD_ID` and the `ACCESS_ADSERVICES_*` permissions; the tripwire fails on any
   ads, analytics or attribution package or on an ad-ID permission in the merged manifest.
   `INTERNET` is declared for Firebase AI Logic only. femio Plus stays a Play Billing probe with
   no features until the owner decides what it sells.
2. **No Google Analytics, Tag Manager or Meta pixel on the website.** Visits are counted with
   Vercel Web Analytics (cookieless, aggregate, page path without query). AdSense stays on content
   pages behind Consent Mode defaults and Google's certified consent message.
3. **Cloud boost ships in the Play release, opt-in, with recorded explicit consent.** One unticked
   box per purpose (general questions; tips from four bands), an "I agree" button, the screen
   naming Google as processor, the United States as a possible location, Google's paid-tier
   retention (up to 55 days, abuse monitoring, no product improvement), what is never sent and what
   Google still sees (internet address, Play Integrity check). The choice is stored as a receipt
   in her record (`CloudConsent`: purposes, UTC time, consent-text version, at most 50 entries,
   withdrawals included), shown on the screen, invalid when the consent text version changes.
   A restored backup keeps the receipts as proof but allows nothing: it adds a withdrawal, so
   she agrees again on the new phone. *Amended 2026-11-28: the limit was 20; the one AI wizard
   (consent version 3) writes several receipts per visit, so the code keeps 50, and the wording
   now says what the restore does (`CloudConsent.afterRestore`).*
4. **One honest notice.** The privacy policy (four languages) lists everything that can leave the
   phone; a separate consumer health data policy covers Washington's My Health My Data Act.
   Play Data safety declares Health info and user content for Cloud boost.

**Consequences.** The owner must: switch off Gemini request logging and Firebase AI monitoring
prompts, untick Firebase data sharing, enable Vercel Web Analytics, delete the GTM container,
the GA4 property link and the Meta pixel, and get one privacy-lawyer review before the Play
release, including whether an EU and UK representative (GDPR Art. 27) and an Egypt PDPC licence
for sensitive data (Law 151 Art. 12) are needed for Cloud boost (owner actions 29 to 36). Revenue
from in-app ads is gone; website ads remain.

## ADR-081
**Date:** 2026-11-24 · **Status:** accepted 2026-11-24 (owner rule 7 in `CLAUDE.md`, given in chat the same day: "the AI works as a companion but without touching the main functionality, sections or getting the sensitive data and whole context") · **Area:** app, assistant, privacy · **Builds on:** ADR-078, ADR-079, ADR-080

**Context.** The AI companion study (`docs/33_REBUILD_V3/research/AI_COMPANION_2026-11.md`)
found that four screens (Ask femio, Say it, Tips, Visit pack) each built their own prompt and
called the on-phone model with any string. Her data stayed on the phone, but nothing stopped a
screen from handing the model more than its use needed, and each screen handled timeouts and bad
replies its own way. The owner wants the AI everywhere as a companion, kept apart from the core
"like a surgical operation".

**Decision. The companion boundary.**
1. **One table of uses** (`lib/domain/assistant/uses.dart`): each use names where it may run
   (phone, or hybrid under Cloud boost), the consent purpose it needs, whether it may offer a
   draft for her record (only Say it, and only as a draft she ticks), and an off switch.
2. **Typed prompts only.** The on-phone call takes a `PrivatePrompt`, made only by factories
   that receive the narrow inputs their use needs (her question and registry passages; her note;
   four bands and reviewed tip ids; the visit summary's facts and reviewed question ids). The
   cloud call keeps taking only a `CloudPrompt` (ADR-079).
3. **One gateway** (`lib/data/assistant_gateway.dart`) is the only caller of the model. It checks
   the build switch (`FEMIO_ASSISTANT`), the use's policy and consent, waits at most 20 seconds,
   parses replies against the ids that were offered, and after three unusable replies in a row
   runs that use on rules for the rest of the session. Every failure returns the rules answer.
4. **The tripwire enforces it** (`scripts/analytics-lint.mjs` §3c): no `runPrivate`/`runHybrid`
   call outside the gateway, no `PrivatePrompt` built outside its file, no prompt builder called
   from a screen.

**Consequences.** A new AI use costs a policy row, a prompt factory, a gateway method and a test,
and cannot see more than its factory takes. Later R10.1 slices add typed contexts with manifests,
an on-phone ledger of AI calls, a master switch in Settings, and the shared draft-and-confirm
sheet. The AI view toggle for calculators and insights (R10.18) plugs into the same gateway.

**Addendum 2026-11-25 (R10.1 closed).** What the remaining slices became, so a later session does
not rebuild them:
- *Typed contexts with manifests* are the prompt factories themselves: each `PrivatePrompt` or
  `CloudPrompt` factory takes only its use's inputs, and `usePolicies` names those inputs
  (`AssistantInput`), which "What the AI can see" lists for her. No separate context layer.
- *Parsers* stay in `prompts.dart` beside the prompts they read. Each keeps only what was offered:
  reviewed ids, cited passage numbers that exist, and (since this addendum) log keys, flow levels
  and test results from the vocabulary. A reply of invented keys counts as unusable, so the
  circuit breaker sees it.
- *Drafts and the confirm step* stay per use: Say it shows one card per day and saves only on her
  tap (R10.7); the visit worry saves only the questions she ticks (R10.2). A generic shared sheet
  would add a layer without a second user; it is built when a third use needs one.
- *The gate* is the gateway's `_open` check (build switch, her master switch, the use's policy,
  consent, circuit breaker). Any bridge failure, not only a timeout, now returns the rules answer.
- *The ledger* records every call (R10.3).
- *Enforced by tests:* `test/assistant_boundary_test.dart` fuzzes the parsers with 1,500 random
  replies, runs every use against a failing bridge and with the AI off (offline parity: rules answer,
  no call, nothing logged), and fails if the gateway or any file in `lib/domain/assistant/` imports
  the store, the controller, the backup, the key vault or a screen: the AI code cannot reach her
  record, so it cannot write to it.

## ADR-082
**Date:** 2026-11-26 · **Status:** accepted 2026-11-26 (owner put R11.0–R11.2 and R11.6 in wave 2 on 2026-11-25 and said "start wave2" on 2026-11-26; scope below is the plan's R11 list, unchanged) · **Area:** app, record, privacy · **Builds on:** ADR-070, ADR-080, ADR-081

**Context.** The owner wants femio to keep her own medical file "like a professional record",
on her phone only (PROGRESS R11). Today the record holds cycle logs, weights and appointments;
there is no place for a visit, a lab result, a prescription or a scanned report, and no way to
say when something happened as opposed to when it was typed.

**Decision. Her health record, schema v3.**
1. **Typed entries.** `Profile.record` is a list of `RecordEntry`: an id, a kind (visit, lab,
   imaging, medicine, condition, allergy, procedure, pregnancy, document, note), her own title,
   **happened-on** (an ISO day, required: the date printed on the report or the day of the
   visit; never guessed), **added-on** (the moment it entered femio), a **source** (typed,
   scanned, Ask femio, Say it, imported), named text fields as she or the report wrote them
   (value, unit, the report's printed range, dose as written, how often, prescriber), the ids of
   linked attachments, and an **edit trail** (time and which fields changed, never the old
   health values in plain words outside the sealed record).
2. **Attachments** (R11.2) are separate files in app support storage, each sealed with the
   record key (same envelope as the record), named by a random id, never by her file name.
   Per file at most 10 MB; the sealed backup carries them, at most 100 MB in total, and says
   so before writing. They arrive only through the system document picker or the system
   camera intent: no CAMERA or storage permission (the tripwire checks the manifest).
   *Built 2026-11-26:* the camera intent comes from `image_picker` (flutter.dev, adds no
   permission); a PDF is drawn in the app by Android's PdfRenderer from a plain copy in the
   private cache that is deleted at once; sharing writes a plain copy to `cache/shared/`,
   readable only by the app she picks through a FileProvider, and emptied at each start.
3. **Migration.** v2 → v3 adds an empty `record`; absent means empty, so a v2 file and a v2
   backup load unchanged. A file written by a newer femio (a higher `v`) is refused with a
   FormatException rather than read without its new parts. That check was added with v3
   (26 Nov 2026), before the first public release, so no build in her hands drops a field silently.
   The day note (R9.8) and the journal (R10.15) share this bump.
4. **Not a medical device.** femio stores, dates and draws what she enters or attaches. It
   never interprets: no "normal" or "abnormal", no reference range except the one printed on
   her own report, no dose advice, no interaction checker, never a contraceptive schedule
   (rule 1). Charts (R11.5) carry no verdict words.
5. **The AI only drafts** (rule 7, ADR-081): a scan or an Ask femio answer may propose
   entries through the gateway; nothing enters the record until she confirms each line, and
   the entry's source says where the draft came from. The record is never handed to a model
   whole; uses take typed slices.
6. **Privacy notice line** (four languages, with the release that ships R11.2): "Documents and
   photos you add stay on your phone, sealed like the rest of your record, and travel only
   inside the backup file you save."

**Consequences.** Every later R11 item (scan, charts, medicines, visit pack) reads and writes
this one list. The backup format grows and needs a size warning. Golden fixtures for the record
JSON keep the TypeScript side honest if the website ever reads a backup (it does not today).


*Medicines, built 2026-11-26 (R11.6).* Her times, reminder switch, reminder words and refill
day live in a separate `medicinePlans` list and her dose marks in `doses`, both keyed by the
medicine entry's id, so the entry itself stays exactly as she wrote it (rule 5). Two choices a
later session could undo by accident:
- **Her own words may appear on a medicine notification.** Every other notification stays
  "femio / Open the app". A label is optional, capped at 40 characters, shown only on that
  medicine's notifications, with a note under the field to keep it vague; the reminder and
  consent privacy lines now say so in four languages. Owner direction: "neutral text she can
  label" (R11.6).
- **No schedule for a contraceptive.** A medicine whose title or fields match the assistant's
  birth-control phrases, or a short list of pill words, gets no times, marks or reminders and
  says why; it stays in the record. Rule 1: femio is never a way to avoid pregnancy, so it keeps
  no pill schedule and gives no missed-pill advice.

## ADR-083
**Date:** 2026-11-27 · **Status:** accepted 2026-11-27 (standing owner delegation for R14.13 and the
tripwire part of R14.14; the recommended defaults were taken) · **Area:** app security, privacy
guard, website headers (recorded only) · **Builds on:** ADR-070, ADR-078, ADR-080, ADR-082 ·
**Findings:** SEC-1 to SEC-4, SEC-8 to SEC-17, PRIV-11 (`docs/33_REBUILD_V3/audit-2026-11-26/`)

**Context.** The 2026-11-26 judge-style audit scored security 7/10. It found what a security judge
tests first: the recent-apps thumbnail showed her record, the PIN allowed unlimited guesses, the
backup passphrase was stretched with 120,000 PBKDF2 rounds (a fifth of OWASP's floor), an imported
file was trusted too early, and the privacy tripwire did not look at native code, Gradle or a
current merged manifest. None was an exploitable remote exposure.

**Decision.**
1. **Screen protection follows the app lock (SEC-1).** While a PIN is set, `FLAG_SECURE` is on: the
   recent-apps thumbnail is blank and screenshots and recordings are black. With no PIN it is off,
   so the owner can record the demo video and she can screenshot a screen for her clinician by
   turning the lock off. No new setting. Dart (`lib/data/secure_screen.dart`) reports the lock on
   start, on set and on removal; `MainActivity` applies it and remembers one boolean
   (`femio_lock_state`, no PIN, nothing from her record) so a cold start is covered before the
   first frame.
2. **Wrong PINs cost time (SEC-2).** Four misses are free; the fifth starts a 30-second wait, and
   each further miss doubles it up to 30 minutes. The count and the end of the wait live in the
   key vault, so a restart does not reset them; a guess during a wait is refused without being
   checked; a wait that reaches further than 30 minutes (the clock was set back) is pulled in.
   The lock screen shows the time left. PIN rounds stay at 30,000: the count is not stored with
   the hash, so changing it would lock out every existing PIN.
3. **The PIN still guards the screen, not the key (SEC-3).** Unchanged on purpose days before the
   deadline: changing how the record key is stored risks data loss. ADR-084 proposes the change.
   No copy may say the PIN encrypts her record.
4. **Backup passphrase stretching (SEC-4): PBKDF2-HMAC-SHA256, 600,000 rounds** (OWASP Password
   Storage Cheat Sheet, 2023 figure). The `cryptography` package's pure-Dart PBKDF2 was too slow
   for that, so `lib/data/crypto/pbkdf2.dart` computes the same standard function with the HMAC
   pad states pre-computed and no allocation per round. It is checked byte for byte against the
   package (random passwords, Arabic text, keys over 64 bytes, multi-block output) and against
   published vectors, so every existing PIN hash and backup still matches. It runs on a
   background isolate. Measured on the development PC (Windows, `dart compile exe`, AOT, the same
   compiler mode as a release app), 2026-11-27:

   | Rounds | package PBKDF2 | fast PBKDF2 |
   |---|---|---|
   | 30,000 (PIN) | 0.23 s | 0.04 s |
   | 120,000 (old backups) | 0.95 s | 0.16 s |
   | 600,000 (new backups) | 4.9 to 5.2 s | 0.88 to 1.2 s |

   A mid-range phone was **not measured**; expect it several times slower than the PC, a few
   seconds per export or import, shown behind a "working on your backup" dialog. If a phone run
   shows more than about 5 s, lower `backupIterations` (the format allows any count) and record
   the figure here. Each file already stores its own count, so the format (`FMB1`) is unchanged
   and an old file opens at the count it recorded; a declared count below 1,000 or above
   2,000,000 is refused before any key work. A new passphrase needs 10 characters; opening a file
   still accepts 6, so older backups open. Argon2id was not chosen now: it needs a new file magic
   and memory-hard work in pure Dart whose phone cost is unmeasured; revisit after the hackathon.
5. **Import order and caps (SEC-11).** Cheapest checks first: the picked file's size (150 MiB at
   most: 100 MiB of documents in base64 plus the record) before it is read, then the magic, the
   declared round count and the minimum envelope size, and only then the key derivation and
   decryption. Then every document is checked before the caller clears her current documents:
   at most 2,000, an id of femio's own shape, at most 10 MiB each and 100 MiB together; a document
   the restored record does not describe is left out. **Not done:** the controller still clears
   her documents and then writes the restored ones (`lib/app.dart`, outside this change), so a
   full disk during the restore could leave her without them; staging and swapping is follow-up.
6. **A release build needs the release key (SEC-9).** Without `android/key.properties` a release
   APK or bundle fails to build instead of silently using the debug key. A tester who knowingly
   wants a debug-signed release passes `-P allowDebugSigning=true` (or
   `FEMIO_ALLOW_DEBUG_SIGNING=1`). `key.properties.example` now points outside the repository
   (SEC-10); the root `.gitignore` should also gain `*.jks` and `*.keystore` (outside this
   change's files).
7. **The widget respects the lock (SEC-14).** While a PIN is set the widget shows only the
   wordmark and "Open femio" in the phone's language. The detail line she allowed is still stored
   in the widget's private preferences so it returns when she removes the PIN; the privacy notice
   should say widget text she turns on is stored unencrypted (PRIV-14).
8. **Plain copies are cleaned up (SEC-15).** A shared document copy older than ten minutes is
   deleted when femio returns to the front and before each new share (and all of them at start).
   The file picker's cache copy is cleared as soon as the bytes are read (documents and backup
   import), and the camera's photo file is deleted once read.
9. **The native assistant call has its own 20-second timeout (SEC-12, partly).** The coroutine,
   and with it the SDK request, is cancelled when Dart stops waiting. A native consent flag set
   only by the consent screen is follow-up: it needs a change in `lib/features`.
10. **The tripwire covers native code (PRIV-11 a to c, SEC-16).** `scripts/lib/android-tripwire.mjs`,
    run by `analytics-lint`: network code in Kotlin or Java outside the assistant package fails;
    the app module's Gradle dependencies and plugins must be on a reviewed list, and tracking SDK
    coordinates fail anywhere; a current merged manifest is checked for ad-ID and personal
    permissions, ad or analytics metadata and unreviewed components. Google's `datatransport`
    components warn until the traffic capture (SEC-5) settles them. A stale merged manifest is
    skipped with a warning; `FEMIO_REQUIRE_MERGED_MANIFEST=1` makes it a failure for a release job.
11. **Website header trade-offs, recorded and unchanged (SEC-17).**
    - `'unsafe-inline'` in `script-src`: the static export inlines Next's bootstrap scripts.
      Nonces need a server per request, which a static site does not have; per-page hashes would
      need a build step that hashes every inline script. The risk is bounded: no third-party
      script, `connect-src 'self'`, `object-src 'none'`, `base-uri 'self'`, and no HTML from
      visitors. Revisit if Next supports static hashes.
    - `NEXT_LOCALE` without `Secure`: a session cookie that only remembers the language
      (`SameSite=Lax`, no identifier). HSTS keeps every visit after the first on https. Add
      `Secure` when the locale configuration allows it.
    - No HSTS preload: preload is slow to undo and binds every subdomain. Revisit after a year of
      https-only subdomains.
    - `Access-Control-Allow-Origin: *` on static public HTML is Vercel's default and exposes
      nothing a visitor could not read anyway.
12. **Left to others:** SEC-8 (restrict the Firebase API key to the package and signing SHA-1, and
    enforce App Check) is an owner console action; SEC-13 (redaction) lives in `lib/domain`; SEC-5,
    SEC-6 and SEC-7 were outside this change.

**Consequences.** Backup export and import take a few seconds on a phone, behind a dialog. Old
backups open. A forgotten PIN is still "delete everything"; a mistyped one now costs time after
four tries. Release builds from a checkout without the key fail with a message that says why. A
new native library or component fails the gate until someone states why it is safe.

**Amendment 2026-11-27 (R14.20, re-score findings SEC-N2-1 and the SEC-1 remainder; owner
delegation).** Two changes to points 1 and 2:
- **Point 1, "no new setting", is reversed.** Settings → Security now has "Hide femio in screenshots
  and recent apps" (Android only, off by default). With no PIN she can switch screen protection on
  herself; with a PIN it shows on and cannot be switched off. Off by default keeps the reasons
  above: the demo video and a screenshot for her clinician. The choice is one more boolean in the
  same `femio_lock_state` preferences (`screen_hidden`), outside her record and backups; the
  window is protected while either the PIN or this choice is on, cold start included.
- **Point 2: the wait is also timed on the boot clock.** Setting the phone's date forward used to
  end a wait. Each wait now also stores Android's `SystemClock.elapsedRealtime()` at its start,
  which the user cannot set; the time left is the larger of the wall-clock and boot-clock answers.
  After a reboot the boot clock starts again, so the wall clock rules (still capped at 30 minutes).
  A miss is now counted before the PIN is checked, so closing the app during the check cannot make
  a guess free; a right PIN clears the count.

## ADR-084
**Date:** 2026-11-27 · **Status:** proposed (not built; follow-up after the hackathon) ·
**Area:** app security, record storage · **Builds on:** ADR-070, ADR-083 · **Finding:** SEC-3

**Context.** The record, documents and AI ledger are sealed under `record-key-v1`, a random key in
Keystore-backed secure storage. The app lock compares a PIN hash but never takes part in
decryption, so anyone who can run code as the app (a rooted phone, a forensic image of an unlocked
phone) can decrypt without the PIN. ADR-083 left this unchanged because a key-storage change days
before the deadline risks losing her record.

**Proposal.**
1. **Bind the key to user authentication, not to a PIN-derived key.** A key derived from a 4-digit
   PIN can be brute-forced offline in 10,000 tries, so it adds little. Instead create a Keystore
   AES key with `setUserAuthenticationRequired(true)` (device credential or strong biometric
   through `BiometricPrompt`, with an authentication window of a few minutes) and use it to wrap
   `record-key-v1`. The phone's secure hardware then enforces the guess limit.
2. **Only when she turns the lock on.** Without a lock, nothing changes. Turning it on wraps the
   key; turning it off unwraps it back into secure storage. Both are atomic: write the new form,
   verify it decrypts, then delete the old form.
3. **What has to move.** Today the controller loads her record at start, under the lock screen,
   and tops up reminders and the widget before she unlocks. With a wrapped key, the record cannot
   be read until she authenticates, so reminder planning, the widget sync and the storage notice
   must wait for unlock, and pending reminders must already carry neutral text (they do).
4. **Failure cases to design and test first:** biometric enrolment changes (Keystore invalidates
   the key: she needs the backup file or her device credential path); OS upgrades; restore from a
   backup onto a phone with the lock on; a crash between wrap and delete; "delete everything".
5. **Copy.** Until this ships, Settings and the privacy notice say the PIN hides the app and the
   phone's keystore encrypts the record (SEC-3 wording).

**Why not now.** It changes when and how her record can be read, which is the one thing that must
never lose data. It needs device testing on several Android versions, which this change could not
do.

## ADR-085
**Date:** 2026-11-27 · **Status:** accepted 2026-11-27 (owner, in chat: "both the cloud boost and AI
to be on and off with 1 wizard ... log the acceptance of the user ... in a mean that can be proven";
a delete confirmation with an acknowledgement; stage moves without delete or reset)

**Context.** The AI had two switches (her master switch and Cloud boost) and only Cloud boost had a
consent screen. The owner wants one place, with the statements a data-protection law expects her
to see, a confirmation before anything changes, and a record that can show later what she chose.
femio has no server (ADR-070, ADR-080), so femio itself can hold no copy of that record. On the
owner's real phone Cloud boost "did nothing" and nothing said why: the native call swallowed its
error. A pregnancy that ended had no path except "I had my baby" or deleting everything (CLIN-1,
MR-35).

**Decision.**
1. **One wizard for the AI and Cloud boost** (`features/assistant/ai_choices_wizard.dart`): choose
   (No AI · AI on this phone · AI on this phone plus Cloud boost), read what it means (for Cloud
   boost: what may be sent, her own four bands, who receives it, the privacy notice link), then
   tick the statements (wellness not diagnosis; privacy notice read; for Cloud boost, each purpose
   and "I understand what Cloud boost may send"). Nothing is pre-ticked. A dialog asks "Confirm this
   change?" before anything is saved. Turning things off needs no boxes, only the confirmation, so
   withdrawing is as easy as agreeing (GDPR Art. 7(3)). On-device AI stays on by default because
   nothing leaves the phone; Cloud boost stays off by default.
2. **Sealed receipts** (`domain/assistant/cloud_consent.dart`, consent version 3): every choice
   is a receipt with the time (UTC), the AI switch, the purposes, the ticked statements, the text
   version and the screen language. Each receipt carries a SHA-256 seal of its own content and the
   seal of the one before it, so an edited, removed or re-ordered receipt no longer checks out
   (`CloudConsent.sealIntact`). The last 50 are kept, inside her encrypted record and backup.
   Settings → Assistant → "My AI choices" shows them and shares a full copy (seals included) with
   anyone she chooses, for example femio's support in a complaint. Receipts written before seals
   still read; the chain starts after them.
3. **Check Cloud boost** (Android only): one fixed sentence ("Reply with the single word OK.") goes
   to the cloud model and the result names the reason when it fails (`not_configured`, `app_check`,
   `service_disabled`, `api_key`, `quota`, `location`, `permission`, `timeout`, `network`, `other`).
   The check is logged in her AI ledger with what was sent, and the native side writes the reason
   to logcat under `femio-ai` (no prompt text, no record).
4. **Delete needs an acknowledgement**: the Delete button stays disabled until she ticks "I
   understand that this erases my records from this phone for good. femio keeps no copy anywhere".
5. **Stage moves without reset**: "I'm pregnant" from the trying Today (straight to the due-date
   question); "My pregnancy has ended" from the pregnancy Today (the day, then period or trying;
   week cards and the countdown stop because the goal changes; log, period and appointment
   reminders are switched off at once, medicine reminders stay; `Profile.pregnancyEnded` keeps
   bleeding up to that day out of her cycles); "I'm breastfeeding" after birth (a layer that only
   offers the reviewed guides); and "Now: {stage} · Change" under the Today title.

**What this proves, and what it does not.** The seals prove the receipts on her phone, or a copy
she shares, have not been changed since they were written. They cannot prove the phone's clock was
right, and they are not a signature by femio: anyone with the code could compute a seal. A
server-held, signed receipt would prove more but would mean a femio server receiving an event each
time she changes a choice, which ADR-080 rules out; it needs its own ADR and a lawyer's view
(owner row 29). Cloud boost requests themselves are logged by Google under Firebase AI Logic, not by
femio.

**Why not a server log.** It would be the first femio server touching her choices, it would need
an identifier to link receipts to her (the thing ADR-080 removed), and Saudi PDPL and Egypt Law
151/2020 would then apply to femio as a controller of that log. The on-phone sealed record keeps
the promise "nothing leaves the phone without your yes".

**Amendment 2026-11-27 (re-score of eca4eaa, PRIV-N3-1/2/3, JUDGE-N3-2).** (a) Stepping down
from Cloud boost to on-phone AI is a withdrawal and asks for no ticks, like turning the AI off;
only moving up (off to on-phone, or to Cloud boost) asks for the statements. (b) The seal is an
unkeyed SHA-256: it shows that a receipt was damaged or edited after it was saved, not who did it,
so the screen says "Seals check out" and "this copy was damaged or edited after it was saved",
never "changed outside femio". (c) "Check Cloud boost" is the one cloud call outside
`CloudPrompt`: it sends only `CLOUD_CHECK_PROMPT` ("Reply with the single word OK."). The privacy
tripwire now fails if any model call sends anything but the prompt from Dart or that constant, if
`ONLY_IN_CLOUD` is used for anything else, or if the sentence changes.

## ADR-086 · The mic uses Android's on-device recognizer only (2026-11-27)

**Context.** The owner asked for a microphone on Ask femio and Say it ("speech to text"). Android
offers two recognizers: the ordinary one, which may send audio to a server, and the on-device one
(`SpeechRecognizer.createOnDeviceSpeechRecognizer`, Android 12+, source:
https://developer.android.com/reference/android/speech/SpeechRecognizer#createOnDeviceSpeechRecognizer(android.content.Context)).
**Decision.** femio requests `RECORD_AUDIO` and uses only the on-device recognizer, asked the first
time she taps the mic. No fallback to the ordinary recognizer: on a phone without it (or before
Android 12, or without the language pack) femio says why and suggests the keyboard's own mic. No
audio is recorded, kept or sent; the words only fill the field. The privacy tripwire allows
`RECORD_AUDIO` only while the speech package uses the on-device recognizer, no native code calls
`createSpeechRecognizer`, `AudioRecord` or `MediaRecorder`, and no other package touches the
microphone (fault injected 2026-11-27: 3 findings, restored).
**Cost.** One personal permission in the manifest and a Data safety line; some phones (many
Samsung models without Google's on-device speech service) get the explanation instead of the mic.

## ADR-087 · Gemini Nano reads her reports and visit notes, on the phone only (2026-11-28)

**Context.** The owner asked (28 Nov) that a phone with Gemini Nano reads an uploaded PDF or photo
of a lab report or prescription and fills her record, history and charts, while a phone without
Nano only uploads; and that her words after a visit become entries. Firebase AI Logic's on-device
mode takes text plus one picture, returns short replies (Google advises under 256 tokens, 4000 in
total) and is validated for English and Korean only
(https://firebase.google.com/docs/ai-logic/hybrid/android/get-started, read 28 Nov).
**Decision.**
1. Two new uses in the policy table, both `phone` tier and `draftSheConfirms`: `scanDocument`
   (sees one page picture of the document she chose) and `afterVisit` (sees her words).
2. A PDF is read as pictures: its first three pages are rendered on the phone and each is one
   `ONLY_ON_DEVICE` call (`privateImage` in the Kotlin assistant; pictures scaled to 1024 px). No
   cloud fallback, no Cloud boost path, nothing new leaves the phone. The tripwire allows a
   picture only in `privateImage` and only on device (fault injected 28 Nov: 1 finding, restored).
3. The model answers in short pipe-separated lines (`DATE`, `LAB`, `MED`, `NEXT`, `NOTE`); one
   parser keeps known shapes only, drops lab lines without a number, long parts and impossible
   or future report dates. Values, units and printed ranges are copied, never judged or converted.
4. She checks every line (tick, edit), confirms the report date (never guessed), then saves.
   Entries carry source `scanned` or `afterVisit` and the document link, so the timeline and the
   charts (R11.5) show them like typed ones.
5. Without Nano: "Read a report" says why and opens a lab entry to attach by hand; "After a visit"
   saves her words as a visit note. Every feature works with AI off.
**Cost.** Two more uses to keep honest in "What the AI can see"; reading quality in Arabic, French
and Spanish is unvalidated by Google (reports are usually printed in English in Egypt and Saudi
Arabia [NEEDS SOURCE]), so the draft screen is the safeguard; a dense page may be cut off at 256
output tokens.
6. **Translation bridge (added 28 Nov).** Because Nano is validated in English, Ask on the phone
   may translate her question to English and the answer back with Google ML Kit on-device
   translation (`com.google.mlkit:translate:17.0.3`, Kotlin `translate/`). The language file
   (about 30 MB) downloads only when she taps Download in Settings > Assistant; translation then
   runs offline. Citation marks are kept outside the translated words; any failed step falls back
   to asking Nano in her language, so a half-translated answer is never shown. The answer card
   says it was machine-translated on her phone. The tripwire keeps ML Kit Translate inside the
   translate package and the download on the settings row (fault injected 28 Nov, caught).
**Cost of 6.** ML Kit sends Google technical usage data (device and app details, identifiers,
timings, sizes, error codes, and for Translate the language pair), never her text
(https://developers.google.com/ml-kit/android-data-disclosure, read 28 Nov). The privacy notice,
Play Data safety and the lawyer's review must list it.

## ADR-088 · The mic prefers Gemini Nano speech, on the phone only (2026-11-28)

**Context.** ADR-086 chose Android's on-device recognizer. The owner asked (28 Nov) that speech to
text use Gemini Nano when the phone has it. ML Kit GenAI Speech Recognition
(`com.google.mlkit:genai-speech-recognition:1.0.0-alpha2`) has an Advanced mode on Gemini Nano
through AICore (ar-SA beta, en-US, es-ES, fr-FR; Pixel 10/11 and named Snapdragon, Dimensity and
Exynos chipsets) that transcribes the live microphone on the device
(https://developers.google.com/ml-kit/genai/speech-recognition/android, read 28 Nov).
**Decision.** `speech/GeminiDictation.kt` tries Advanced mode first when the feature reports
AVAILABLE for her language; otherwise, or if it fails before hearing a word, the ADR-086 on-device
recognizer runs exactly as before. femio starts no speech-model download. It listens to the live
microphone only and stops after 2.5 s of quiet, 8 s with nothing heard, or 60 s. The tripwire
keeps GenAI speech in the speech package, microphone-only and download-free (fault injected 28
Nov, caught). ADR-086 still holds for the fallback and the permission flow.
**Cost.** An alpha library (pinned); Arabic is beta; ML Kit GenAI sends technical usage data with
identifiers (not audio or text), to be disclosed with ADR-087 §6. Not yet tried on a Nano phone.

## ADR-089 · Cloud reading: a report or her words may go to the cloud, one approved item at a time (2026-11-28)

**Context.** ADR-079/080 let Cloud boost send only a redacted question she approved or her four
bands; ADR-087 kept reports and visit words on the phone (Gemini Nano, no cloud fallback). On a
phone without Nano that meant "this phone can't read reports" with no way forward. The owner ruled
(28 Nov): every AI feature on such a phone must offer Cloud boost, with an opt-in cloud reading
that asks each time with a preview.
**Decision.** A third Cloud boost purpose, `CloudPurpose.records` ("Reading reports and notes you
approve"), its own unticked box in the one AI wizard. Three hybrid uses (`scanInCloud`,
`afterVisitInCloud`, `sayItInCloud`) need it, write only drafts she checks, and each sees one input.
Two gates: the consent, then a preview sheet per item (`features/assistant/cloud_reading.dart`)
showing her words exactly or the number of page pictures, who receives it and how long it is kept,
with Send and Not now. Only Send makes an `ApprovedRecord` (private constructor; the tripwire
allows `approvedOnSheet` only in that file), and `CloudPrompt.record(ApprovedRecord …)` is the only
new factory and the only one that may carry a picture. Kotlin `hybridImage` sends it with
PREFER_ON_DEVICE (the tripwire checks it is the one cloud-capable picture call). A phone with Nano
never takes this path; rules still run first (Say it offers the cloud only after the rules draft,
never on a red flag). Consent version stays 3: the existing purposes' wording is unchanged and the
new purpose is a separate, unticked choice; `boostIntro`, `boostNever` and "What can leave this
phone" now name cloud reading. The Cloud boost check now runs under any purpose and shows
Android's technical line, and a disabled API is no longer mislabelled `app_check`.
**Cost.** Her record can now leave the phone, one approved item at a time: the privacy notice must
say so (owner action, website legal pages), and CLAUDE.md rule 4 is amended. Not yet tried on a
real phone: Cloud boost itself still fails App Check on the owner's phone.

## ADR-090 · Ask femio is a chat she can add a picture or file to, with no new cloud content (2026-11-28)

**Context.** The owner asked for a chat like ChatGPT or Claude: add a photo from the gallery, take
one, or add a file, then ask about it, with every exchange kept on screen.
**Decision.** Ask femio becomes a thread (`features/assistant/ask_screen.dart`, `ask_turn.dart`,
`ask_chat_widgets.dart`): her question bubbles, femio's cards under each, the box pinned at the
bottom with paperclip, mic and send. A picture or file is first kept in My documents (on the phone),
then read by the same code as Read a report (`attachment_reading.dart`, shared with
`record/scan_report.dart`): Gemini Nano on the phone; without Nano only through ADR-089's cloud
reading consent and preview sheet; with neither, nothing is sent and she is told why. What was read
is listed with "Check and save to my record"; nothing is written until she checks it. Up to five
test or medicine names from the reading join the words used to search the trusted registry; the
answer still comes only from the registry with citations, and Cloud boost still sees only a
redacted question she approves (its preview shows the exact text). A follow-up retries with the
previous question's words when it finds nothing alone. Gallery uses Android's photo picker (no
storage permission).
**Cost.** No new cloud content type and no new consent: the tripwire is unchanged. The thread lives
only in memory (New chat clears it; leaving the screen clears it). Not verified on a real phone.

## ADR-091 · AI answers beyond the trusted sources, labelled and rules-first (2026-11-29)

**Context.** The owner asked that a question the bundled trusted sources do not cover get an AI
answer instead of only "not covered", as the familiar chat apps do.
**Decision.** When the registry search finds nothing, Ask femio may write a short general-wellness
answer (`generalPrompt`, at most about 140 words) through two new uses in `uses.dart`:
`generalOnPhone` (Gemini Nano, her question stays on the phone) and `generalInCloud` (Cloud boost,
purpose "questions": only the redacted question she approves on the preview, built as
`CloudPrompt.general(CloudSafeText)`, so the cloud type stays closed). The red-flag and
contraception rules run first and win; a question asking what she has is never sent; the model may
reply `OUT_OF_SCOPE`; every reply passes `answerBreaksRules` and `parseGeneral` (no citations, no
verdicts, no doses) or nothing is shown. The answer sits in its own card labelled "AI answer, not
from femio's trusted sources", says who wrote it (on this phone or Google's cloud AI), and ends with
"AI can make mistakes. This is not medical advice; talk to your clinician." Related guides still
show. With AI off, or no Nano and no Cloud boost, she sees the old "not covered" notice and an
offer to turn Cloud boost on. `cloudConsentVersion` goes to 5 because the questions purpose now
covers general answers: everyone with Cloud boost re-agrees once.
**Cost.** The first model text not grounded in a cited passage. It is held to general wellness by
the prompt, the rules check and the label; quality is not verified on a real phone (Nano is absent
on the test phones, Cloud boost App Check passed only on the owner's phone in build 8). The privacy
notice on the website names general answers (messages updated in 4 languages).
