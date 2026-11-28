# femio Android app: design review ("not feeling right", "no sense of AI")

Reviewer stance: senior product designer. Read-only review, 2026-11-28, branch `claude/amazing-keller-c3b83b` (build 5).
Evidence: code under `apps/mobile/lib`, golden screenshots under `testing-results/`, the owner's three Samsung screenshots (no Gemini Nano).
All paths are relative to `E:\Femio\.claude\worktrees\amazing-keller-c3b83b`.

## The diagnosis in one paragraph

The app is built as a **trust machine**, not as a **companion**. Each screen explains first what femio will *not* do, then where the data stays, then which model ran. Only after that does it give her something. On a phone without Gemini Nano, the "AI" is a search box that returns quoted paragraphs. Three separate locks stop the cloud path from ever running on the owner's phone (details under F1), so he has never seen the AI work. The assistant also has no home of its own: it is spread across the Today header chip, a "Tell femio anything" bar, two outlined buttons below the fold, a "+" sheet titled "Add to today", and a small text button on Learn. Each uses a different icon and a different name. The result reads as a careful medical-records app with an AI disclaimer attached, not as an app with an AI in it.

---

## Top 10 findings, ranked by impact on "does not feel right / no AI"

### F1. On the owner's phone, the AI can never run. Three locks are stacked (impact: critical)
- **Lock 1, App Check.** Settings > Assistant shows "Firebase App Check token is invalid" (screenshot `0009640c-image.jpg`). Every cloud call fails, so Cloud boost is dead on this build. The release App Check provider (`android/app/src/main/.../FemioAssistant.kt:341-389`; only debug and profile have a debug provider) does not accept this install. The likely cause is that the Play App Signing SHA-256 is not registered for Play Integrity in Firebase, or the build was sideloaded. This is an ops task, not a design task, but nothing in the design can be judged until it is fixed.
- **Lock 2, the "about you" filter.** `toCloudSafe` (`lib/domain/assistant/redaction.dart:68-81`) returns null for any question containing *my, I, me…*, and also for any **one-word question** (`words(text).length < 2`, line 80). "heartburn" is one word. Ask then shows **"Your question is about you, so it stays on this phone"** (`ask_screen.dart:161-162`, string `askAboutYouStays`). That message is wrong for this question and sounds like an accusation. Screenshot `819d4134-image.jpg`.
- **Lock 3, the hints steer her into Lock 2.** The TTC hint is "For example: when is my fertile window?" (`app_en.arb:1720`; golden `testing-results/2026-11-27-ask-log/ask_box_en_light.png`). The app suggests the exact phrasing it will refuse to send to the cloud. The planned fix, R10.9 "question generaliser" in `docs/33_REBUILD_V3/PROGRESS.md:231`, is still open.
- **Fix:**
  - (a) Fix App Check (owner and Firebase console) and add an on-device "Cloud boost check" pass to the release checklist.
  - (b) Treat 1–2-word questions as topics. Wrap them in a template ("What do trusted sources say about {heartburn}?"), which is general by construction. Give the null result separate reasons (`tooShort`, `aboutHer`, `hasDigits`) with separate copy.
  - (c) Ship R10.9: when a question is about her, offer the generalised version as one tap ("Ask it as: *What helps with heartburn in pregnancy?*"), not a refusal.
  - (d) Change the TTC hint to a general question.
- **Effort:** (a) S for the owner, (b) S, (c) M, (d) S. **Impact:** very high. Until this is fixed, the owner's own phone shows him the version with no AI.

### F2. Ask femio is a search form, not a conversation (impact: very high)
- **Evidence:** `ask_screen.dart:266-405` is one `ListView`:
  - a five-line intro (`askIntro`);
  - a bordered text field;
  - a full-width "Ask" button with a **search magnifier icon** (line 292);
  - the answer;
  - a second full copy of the sources list (`answer_card.dart:116-122`);
  - "Read more" links, a save card, related guides, the registry version, and "Ask another question" at the very bottom.

  After an answer the field is disabled and the Ask button is removed (`if (_stage == _Stage.asking)`, line 290). The only way to ask again is "Ask another question", far down the page. The Stitch target mock (`testing-results/2026-11-24-stitch-compare/page/img/5_ask_femio_en_light_stitch.jpg`) is a chat: the question as a bubble, a short answer, source chips, and a composer pinned at the bottom with a send button.
- **Fix:** rebuild Ask as a thread.
  - Pin the composer to the bottom (text, mic, paperclip, round send button). It is always enabled.
  - Show each Q&A as a turn: her bubble, then femio's answer card with source *chips* inside the card. Move the full source list into a "Sources (3)" expander.
  - Shrink the intro to one line under the title: "Answers from CDC, MedlinePlus, OWH · cited".
  - Keep the thread for the session only. Saving stays opt-in, as today.
- **Effort:** M. **Impact:** very high. This one screen decides whether she feels she is talking to something.

### F3. "Freezes while searching": the spinner appears only after the slow work (impact: very high, quick win)
- **Evidence:** in `_ask()` (`ask_screen.dart:102-170`), `_stage` stays `asking` while three things run:
  - `await _related(q, lang)` (line 119). On first use this loads and parses every article in two languages (`data/library.dart:101-116`) and then runs `searchGuides` over the full text on the UI isolate.
  - `loadTrustedRegistry()`, a `jsonDecode` on the main isolate (`data/trusted_registry.dart:21-30`).
  - For Arabic, French and Spanish, `questionInEnglish`, which uses ML Kit translation and may download a model (`assistant_gateway.dart:246-251`).

  `_Stage.working` (the spinner) is set only at line 124, after `_related`. The button stays live, so a second tap starts a second ask. "Turn on Cloud boost" then calls `_ask()` again without resetting the stage (line 227).
- **Fix:**
  - Set `_stage = working` *first*.
  - Preload the library and registry in `initState`.
  - Move JSON parsing and guide search into `compute()`.
  - Disable the send button while working.
  - Replace the bare spinner with **staged progress text**: "Checking safety rules ✓ → Searching 1,200 trusted passages… → Found 3 from MedlinePlus, OWH". Animate each step in (150–250 ms, `--motion-quick` / `--motion-standard`). This is the cheapest way to make the work *feel* intelligent, and every line is true.
- **Effort:** S. **Impact:** very high.

### F4. Without Nano, the answer is a wall of quoted text and two privacy notes, so it looks like a search result (impact: high)
- **Evidence:**
  - Verbatim mode prints every passage in full (`answer_card.dart:82-92`). The label "Word for word from trusted sources" sits above it.
  - Above that, an info card repeats the no-AI explanation ("This phone has no built-in AI (Gemini Nano)… Nothing from your record is sent"), headed "Ask femio" again (`ask_screen.dart:334`).
  - The sources then appear a second time below.
  - Screenshots `675482a5-image.jpg` and `819d4134-image.jpg`: the first readable answer sentence starts around 60% down the screen.
- **Fix:** an **answer-shaped verbatim mode** that needs no model and stays inside the rules.
  - (1) Lead with the single highest-scoring sentence from the top passage, quoted, in `bodyLarge`, as "the short answer". Pick it by rules on the phone.
  - (2) Show the other passages as collapsed "More from MedlinePlus ›" rows.
  - (3) Replace the no-AI notice with a one-line footnote chip, "Quoted, not summarised · why?", that opens a sheet holding the current long text and the Cloud boost button.

  The wording is still verbatim and cited, but it reads as an answer.
- **Effort:** S–M. **Impact:** high.

### F5. The assistant has no home, so it never feels like one presence (impact: high)
- **Evidence:** the bottom navigation is Today · Calendar · + · Log · Learn (`home/home_shell.dart:127-131`), with no assistant entry. The assistant's doors are:
  - the Today status chip "On this phone · femio's rules", sparkle icon (`ai_status_chip.dart`);
  - the "Tell femio anything" bar, sparkle (`today_screen.dart:120-126`);
  - "Ask femio" and "For my visit" outlined buttons **below the log buttons**, with a **book icon** `auto_stories_rounded` (`today_screen.dart:251-271`);
  - the "+" sheet titled **"Add to today"**, where "Ask femio" (book icon) sits beside "Log with femio" (sparkle) (`testing-results/2026-11-27-ask-log/add_sheet_en_light.png`);
  - a small `TextButton` with a book icon on Learn (`learn/learn_screen.dart:72-77`);
  - Say-it and Scan buttons on Log.

  That is five icon or label variants for one companion. Asking a question is not "adding to today".
- **Fix:**
  - Give femio **one mark**: the Bloom asterisk or a single sparkle used only for AI. Use it on every door and nowhere else.
  - Add a persistent **"Ask femio" entry**. Either make it a nav destination (swap Calendar into Today's hero, or use Today · Log · ✦femio · Learn · Me), or add a floating composer bar docked above the nav on Today and Learn.
  - Rename the "+" sheet to "Log" and take Ask out of it.
- **Effort:** M. **Impact:** high.

### F6. Copy over-explains privacy everywhere; the voice is a compliance officer, not a companion (impact: high)
- **Evidence:**
  - Ask intro: 37 words (`askIntro`).
  - `askNoAiHere`: 45 words.
  - The Settings > Assistant footer paragraph runs about 75 words (screenshot `0009640c`).
  - Assistant intro sheet: three dense paragraphs, the third about Cloud boost and "four broad facts" (`testing-results/2026-11-27-r14-19/en_light_04_assistant_intro.png`).
  - Today stacks five reassurance surfaces: the status chip, the storage notice, the prediction disclaimer card, the urgent notice, and "Stored on this phone only".
  - Every save produces a toast: "Saved. A dated receipt is in My AI choices."

  Words like "Gemini Nano", "Firebase", "App Check", "receipt", "registry version" and "four broad facts" are engineering terms in front of the user.
- **Fix:**
  - Set a copy budget: an intro of 12 words or fewer; a notice of 20 words or fewer with a "Why?" link to the full text.
  - Say privacy **once per surface**, as a small lock glyph plus 3–5 words ("Stays on your phone"). Put the detail behind a tap.
  - Remove the receipt toast. Show the receipt in Settings only.
  - Never show model or vendor names unless she opens "How this answer was made".
  - In Settings, put "Technical details: ServerException…" behind "Show details" (`assistant_settings_screen.dart`). The red error text should say one calm sentence: "Cloud boost isn't available on this copy yet."

  The legal pack still has the full text one tap away.
- **Effort:** S (strings), with translation passes in four locales. **Impact:** high.

### F7. Today has no "femio noticed…" moment, though the data for one already exists (impact: high)
- **Evidence:** `domain/patterns.dart` already produces rule-made statements such as "seen in N of M cycles" (R10.4, PROGRESS:225). They appear only on Calendar > My patterns (`patterns_screen.dart:122`), never on Today. The Today order is: brand, "Today" title, stage row, AI chip, say-it bar, hero, disclaimer card, "Why this range?", When to test, log buttons, Ask/Visit, medicines, tips, notices (`today_screen.dart:84-336`). The Stitch Today mock (`2_today_ttc_pcos_en_light_stitch.jpg`) has a "Personal insight · 4 of 6 cycles" card, an "Evidence of ovulation so far" card, and a suggested article. That is what makes Flo and Clue feel smart.
- **Fix:** a single **"femio noticed" card** on Today, built on the phone by rules:
  - one pattern statement, or a log-streak observation ("You've logged 9 days this cycle; the range will tighten after your next period"), or a "your next read" suggestion (R10.12);
  - a sparkle mark, a "Why am I seeing this?" link (R10.3 already exists), and an "Ask about this" chip that pre-fills Ask with a *general* question.

  It works with AI off (rule 7) and gives no verdicts, because the statements are counts.
- **Effort:** M. **Impact:** high.

### F8. The top of Today is cluttered; the hero and the companion compete with system chrome (impact: medium-high)
- **Evidence:** in `testing-results/2026-11-27-r14-ai-visible/today_en_light.png`:
  - The hero starts at about 560/1688 px. It sits under a wordmark row, a big "Today" serif title (a second title), "Now: Get pregnant · Change", a pink status chip that reads as a setting, and the say-it bar.
  - A boxed disclaimer card follows the hero immediately, giving it equal weight.
  - The hero holds four body lines of equal weight: ovulation, next period, the confidence sentence, and "Based on…".
- **Fix:**
  - Drop the "Today" title. The tab bar already says where she is; Flo and Clue lead with the date or cycle day.
  - Merge the stage into a small pill beside the wordmark ("TTC · PCOS", as in the Stitch mock).
  - Fold the status chip into the say-it bar as a lock glyph.
  - Turn the disclaimer into one muted line inside the hero.
  - In the hero, give "Medium confidence" a badge and set the period line one weight lighter.
- **Effort:** S–M. **Impact:** medium-high.

### F9. Navigation: Settings only on Today, and the main actions read as forms (impact: medium)
- **Evidence:** Help now appears on every tab through `TabHeader` (`widgets/tab_header.dart`), which is correct. Settings is only on Today (`today_screen.dart:100-107`), so Assistant settings are two levels deep from Today alone. Most actions are outlined M3 buttons in full-width stacks ("Log period today", "Log symptoms", Ask, Visit). Little is tappable *content*: chips, cards, quick-log row.
- **Fix:**
  - Add a "Me" or profile avatar to `TabHeader` on every tab, or a fifth nav item "Me" that holds Record, Settings and AI choices.
  - Replace the log-button stack with a horizontally scrolling **quick-log row** (Say it · Period · LH test · Mucus · Mood), as in the Stitch mock and as Clue and Flo do.
- **Effort:** S (header icon) / M (quick-log row). **Impact:** medium.

### F10. Polish: no motion, generic Material defaults, and no feedback on success (impact: medium)
- **Evidence:**
  - Motion tokens exist (`assets/brand/tokens/femio.tokens.css:130-137`), but Ask, Say it and Today use stock `CircularProgressIndicator`, `OutlinedButton` and `NoticeCard` with no entry or transition animation. Answers appear all at once.
  - The Ask field uses the default `OutlineInputBorder` (square-ish corners), unlike the pill say-it bar.
  - The Ask app bar in the golden is white while the page is cream (`ask_box_en_light.png`).
  - Saving a log gives only a snackbar.
  - The verbatim label uses a green verified tick, which reads like a "verified correct" verdict.
- **Fix:**
  - Fade and rise each answer section in, 250 ms staggered.
  - Use one soft "bloom" pulse while thinking: the asterisk mark breathing.
  - Give inputs pill or `radiusLg` shapes and a cream app bar.
  - On save, give a light haptic and an inline check that morphs.
  - Use a neutral quote glyph for verbatim answers and keep green for success states.
- **Effort:** S–M. **Impact:** medium (the feel of polish adds up over many small moments).

---

## How the companion can *feel* present with no on-device AI, inside the rules

Every idea below is rule-made or retrieval-made on the phone. None reads her record into a model, none sends her record anywhere, and none gives a verdict.

| Surface | Companion move | Source of words |
|---|---|---|
| Today | "femio noticed" card (F7) plus an "Ask about this" chip that pre-fills a *general* question | `patterns.dart` counts, the tip catalogue |
| Today hero | "Why this range?" opens as a short conversational explainer ("Your range is wide because you've logged 1 period. Each period you add narrows it.") | R10.13 explainer rules |
| Log | After Say it saves: "Logged cramps and tiredness for today. Want to see how often cramps show up before your period?" | Say-it parser and patterns |
| Learn | Each guide ends with three follow-up question chips that open Ask (R10.14); "In short" three lines at the top (R10.6) | reviewed authoring |
| Ask | Starter question chips by stage on the empty screen (replacing the blank 70% of `ask_box_en_light.png`); staged progress (F3); answer-shaped verbatim (F4); generaliser (F1c) | stage hints, registry |
| Ask, Cloud boost on | One-tap approval inline under the question ("Send this general question: *What helps heartburn in pregnancy?* · Send · Edit"), instead of a separate confirm stage with a second text field (`ask_screen.dart:298-316`) | existing CloudSafeText |
| Everywhere | One mark, one name ("femio"), one voice: short, warm, first person ("I found 3 answers from MedlinePlus") | strings |

The aim: **the companion talks first, and privacy is a quiet badge.** Today the order is reversed.

---

## Benchmark against best-in-class (specific interaction details)

- **Flo (Health Assistant / chatbot):** a chat with quick-reply chips, so the user rarely types. Insight cards on Today ("Your cycle insights"). femio has no chips and no insight on Today. Copy the chips and the insight card; skip Flo's verdict-like "you may have…" tone.
- **Clue:** the Today circle is rejected for femio (no rings), but the useful detail is the **horizontal quick-tracking row** and a "Clue's analysis" area that shows ranges with honest uncertainty. femio's hero already matches the honesty; it lacks the one-tap tracking row.
- **Natural Cycles:** a single strong daily status with one line of reason and a tap for "why". femio's hero has four equal lines. Copy the one-line reason plus the tap.
- **Ovia:** daily "health tips" and an article tied to the cycle phase on the home screen. femio's TipsCard sits at the bottom, below the buttons. Move one tip next to the hero.
- **BabyCenter:** week-by-week content with a "This week" hero and follow-up questions under each article. femio has ThisWeekCard. Add the question chips (R10.14).
- **AI assistants generally:** a composer pinned at the bottom, a typing or thinking indicator, answers that build progressively, and source chips inline. femio Ask has none of these.

---

## Quick wins (about a day each, or less)

1. **F3:** set the working stage first, preload, use `compute()`, disable the button, add staged progress text. (S)
2. **F1b and F1d:** one-word questions become topic questions; separate null reasons and copy; general TTC hint. (S)
3. **F6:** cut Ask intro, no-AI notice and settings footer to budget; remove the receipt toast; put technical details behind "Show details". (S, plus four locales)
4. **F5 (part):** one AI icon on every door; the "+" sheet title stops saying "Add to today" above Ask. (S)
5. **Ask empty state:** 4–6 stage starter chips under the field. (S)
6. **F4 (part):** collapse the duplicate source list into an expander; neutral glyph for verbatim. (S)
7. **F9:** a Settings or "Me" icon in `TabHeader`. (S)
8. **F8 (part):** drop the "Today" title; disclaimer becomes a line inside the hero. (S)

## Bigger moves (days)

1. **F1a:** fix App Check, plus a release gate that runs the Cloud boost check on a real Play-installed build. (owner and S engineering, but it blocks everything)
2. **F2:** Ask as a thread with a pinned composer. (M)
3. **F4:** answer-shaped verbatim mode. (M)
4. **F7:** "femio noticed" card on Today. (M)
5. **F1c:** R10.9 question generaliser, offered as a one-tap rewrite. (M)
6. **F5:** a persistent assistant entry (nav or docked composer) and IA cleanup of "+". (M)
7. **F9:** quick-log row on Today. (M)
8. **F10:** a motion pass using the existing tokens; one "thinking" animation for the whole app. (M)

## Not verified

- App Check root cause: inferred from the error string and the provider split by build type. Not checked against the Firebase console.
- The freeze: diagnosed from code order, not profiled on the device.
- Arabic and dark renders: not re-inspected beyond existing goldens.
- No competitor app was opened today. Benchmark details come from known product patterns, not a fresh teardown.
