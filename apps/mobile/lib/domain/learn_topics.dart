// Which Learn topic each guide belongs to, for the filter chips.
//
// Why it exists: the website groups guides into topic rows (`apps/web/src/lib/content/
// topics.ts`, "so a future Flutter client can share it"). The bundled content JSON carries
// no category, so the app keeps the same explicit slug lists here. Filtering only: every
// guide stays reachable under "For you" (product rule 2). Keep in step with topics.ts;
// `test/learn_filters_test.dart` fails when a bundled guide has no topic.

/// A topic chip on the Learn screen, in the order the chips appear after "For you".
enum LearnTopic { ttc, pregnancy, cycles, conditions, afterBirth, newborn, teens, menopause }

final RegExp _pregnancyWeek = RegExp(r'^pregnancy-week-\d{1,2}$');

const Map<LearnTopic, List<String>> _slugs = {
  LearnTopic.ttc: [
    'trying-to-conceive-guide',
    'fertile-window-explained',
    'irregular-cycles-and-timing',
    'when-to-take-pregnancy-test',
    'age-and-fertility',
    'preconception-appointment',
    'pcos-and-fertility',
    'endometriosis-and-fertility',
    'thyroid-and-conceiving',
    'fertility-tests-what-to-expect',
    'when-to-seek-fertility-help',
  ],
  LearnTopic.pregnancy: [
    'pregnancy-basics',
    'early-pregnancy-changes',
    'first-pregnancy-appointment',
    'pregnancy-warning-signs',
  ],
  LearnTopic.afterBirth: [
    'postpartum-recovery-first-six-weeks',
    'postpartum-warning-signs',
    'bleeding-after-birth',
    'afterpains-after-birth',
    'postpartum-wound-healing',
    'mood-after-birth',
    'sleep-and-exhaustion-after-birth',
    'breastfeeding-first-two-weeks',
    'when-breastfeeding-is-not-working',
    'pelvic-floor-after-birth',
    'periods-after-birth',
    'contraception-after-birth',
    'six-week-postnatal-check',
    'sex-after-birth',
  ],
  LearnTopic.newborn: [
    'newborn-first-two-weeks',
    'newborn-warning-signs',
    'feeding-your-newborn',
    'bottle-and-formula-feeding',
    'safer-sleep-for-your-baby',
    'newborn-crying',
    'newborn-nappies-skin-and-cord',
    'newborn-checks-and-vaccinations',
  ],
  LearnTopic.cycles: [
    'menstrual-cycle-basics',
    'is-my-period-normal',
    'how-to-track-menstrual-cycle',
    'period-pain-care-options',
    'how-painful-periods-are-assessed',
    'heavy-periods-iron-deficiency-anaemia',
    'track-pms-pmdd-symptoms',
    'period-myths-checked',
  ],
  LearnTopic.conditions: [
    'pcos-signs',
    'how-pcos-is-assessed',
    'pcos-lifestyle-and-weight',
    'pcos-insulin-resistance',
    'pcos-treatment-options-to-discuss',
    'pcos-hair-skin-and-mood',
    'endometriosis-signs',
    'how-endometriosis-is-assessed',
  ],
  LearnTopic.teens: [
    'whats-changing-in-my-body',
    'what-is-a-period',
    'getting-ready-for-your-first-period',
    'choosing-period-products',
    'period-at-school',
    'period-pain-in-teens',
    'tracking-your-cycle-as-a-teen',
    'when-to-tell-an-adult',
  ],
  LearnTopic.menopause: [
    'perimenopause-explained',
    'track-perimenopause-symptoms',
    'menopause-explained',
    'menopause-care-options',
    'postmenopausal-bleeding',
  ],
};

final Map<String, LearnTopic> _bySlug = {
  for (final e in _slugs.entries)
    for (final s in e.value) s: e.key,
};

/// The topic of the guide with [slug], or null when it is in no topic row (it still shows
/// under "For you" and in search). Weekly pregnancy guides belong to [LearnTopic.pregnancy].
LearnTopic? learnTopicOf(String slug) =>
    _pregnancyWeek.hasMatch(slug) ? LearnTopic.pregnancy : _bySlug[slug];
