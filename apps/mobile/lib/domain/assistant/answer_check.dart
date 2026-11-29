// The last check on a model's answer before she sees it (build 10, audit 4a).
//
// Why it exists: the prompt tells the model never to diagnose, never to give a medicine or a
// dose and never to advise on avoiding pregnancy (product rule 1), but a prompt is a request,
// not a guarantee. This plain word check runs on every answer from the phone or the cloud; an
// answer that breaks a rule is not shown, and she gets the trusted sources word for word
// instead. It errs on the side of hiding: a false alarm costs her only the summary, never
// the sources.

import 'safety.dart';
import 'text_normal.dart';

/// Phrases that tell her what she has, in the four languages, already normalised
/// ([normalise]: lower case, no accents, Arabic letter variants folded).
///
/// Kept narrow on purpose: "if you have irregular periods, see a doctor" is how trusted
/// sources write, so plain "you have" is not on the list; a verdict ("you probably have") is.
const _verdictPhrases = [
  'you probably have',
  'you likely have',
  'you most likely have',
  'you definitely have',
  'it sounds like you have',
  'this means you have',
  'i think you have',
  'you are suffering from',
  'you have been diagnosed',
  'your diagnosis is',
  'انتي مصابه',
  'انت مصابه',
  'يبدو ان لديك',
  'يبدو انك مصابه',
  'يبدو انك تعانين',
  'على الارجح لديك',
  'من المرجح ان لديك',
  'غالبا عندك',
  'غالبا لديك',
  'تشخيصك',
  'vous avez probablement',
  'vous souffrez probablement',
  'il semble que vous ayez',
  'tu as probablement',
  'votre diagnostic',
  'probablemente tienes',
  'probablemente tiene',
  'parece que tienes',
  'parece que usted tiene',
  'usted padece',
  'su diagnostico',
];

/// A number followed by a dose unit or a count of pills, in the four languages. Western and
/// Arabic-Indic digits both count.
final _dose = RegExp(
  r'[0-9٠-٩]+(?:[.,][0-9٠-٩]+)?\s*'
  r'(?:mg|mcg|µg|μg|ml|iu|units?|tablets?|pills?|capsules?|milligrams?|micrograms?'
  r'|milligrammes?|microgrammes?|comprimés?|gélules?|unités?'
  r'|miligramos?|microgramos?|comprimidos?|cápsulas?|pastillas?|unidades?'
  r'|ملغ|مجم|ملجم|ميكروغرام|ميكروجرام|مللي|وحدة|وحدات|حبة|حبات|حبوب|كبسولة|كبسولات|قرص|أقراص)'
  r'(?![\p{L}])',
  caseSensitive: false,
  unicode: true,
);

/// True when [answer] tells her what she has, gives a dose or a pill count, or speaks of
/// avoiding pregnancy. The caller then shows the sources instead of the answer.
///
/// Pure and total: never throws; an empty answer breaks no rule.
bool answerBreaksRules(String answer) {
  if (answer.trim().isEmpty) return false;
  if (_dose.hasMatch(answer)) return true;
  if (mentionsBirthControl(answer)) return true;
  final w = words(answer);
  return _verdictPhrases.any((p) => findPhrase(w, words(p)) >= 0);
}
