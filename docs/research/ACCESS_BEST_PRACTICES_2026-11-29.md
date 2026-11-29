# Access and AI-control best practices (2026-11-29)

For agents. Why: the owner reported that the AI, uploads and the AI mode were hard to find and the app froze on search.
A Sonnet research pass collected these from search excerpts; the lead checked them against what build 9 already does.
Items marked [NEEDS SOURCE] were not sourced.

## Done in build 9
- Visible, reversible AI mode control (off / on this phone / Cloud boost) in Ask femio and Settings, not only deep in
  Settings. PAIR, Feedback and controls: https://pair.withgoogle.com/chapter/feedback-controls/
- One labelled primary action for the assistant on every tab (extended button). M3 FAB accessibility:
  https://m3.material.io/components/floating-action-button/accessibility
- Upload as a visible button at the start of the chat box and in the empty chat. Preview before any cloud send
  (ADR-089) matches PAIR's "ask permission before acting on data".
- Heavy parsing off the UI thread (guide files in a background isolate). Flutter: https://docs.flutter.dev/perf/isolates ,
  https://docs.flutter.dev/cookbook/networking/background-parsing . Android ANR rule (5 s input timeout):
  https://developer.android.com/topic/performance/anrs/diagnose-and-fix-anrs

## Open (PROGRESS R14.51)
- Show the mode on each answer ("on your phone" / "with Cloud boost"). Microsoft HAI guidelines (explain why the system
  did what it did): https://www.microsoft.com/en-us/research/wp-content/uploads/2019/01/Guidelines-for-Human-AI-Interaction-camera-ready.pdf
- Nano status inside the mode chip (ready / downloading / not on this phone). Firebase hybrid: the SDK does not start the
  download itself: https://firebase.google.com/docs/ai-logic/hybrid/android/get-started
- With AI off, Ask femio opens library search and topics first (PAIR: manual failsafe).
- Touch targets 48 dp with 8 dp gaps; TalkBack and 200 % text pass on the composer and chip:
  https://support.google.com/accessibility/android/answer/7101858
- Keep one assistant with a narrow context, not AI on every surface: https://www.anthropic.com/research/building-effective-agents
- How Gemini, ChatGPT, Flo and WhatsApp place entry points and upload buttons: [NEEDS SOURCE].

## Anti-patterns
- Silent cloud fallback, or the mode buried in Settings only.
- Overpromising "AI magic" (PAIR, Mental models: https://pair.withgoogle.com/chapter/mental-models/).
- Over-explaining or over-agenting.
