// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'femio';

  @override
  String get welcomeTitle => 'Votre cycle, vos projets, votre grossesse.';

  @override
  String get welcomeBody =>
      'Vos données restent sur ce téléphone. Pas de compte, et femio ne les voit jamais.';

  @override
  String get welcomeTagline =>
      'Santé et bien-être des femmes, assistés par l\'IA';

  @override
  String get language => 'Langue';

  @override
  String get getStarted => 'Commencer';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get back => 'Retour';

  @override
  String get notSure => 'Je ne sais pas';

  @override
  String get goalTitle => 'Qu\'est-ce qui vous amène sur femio ?';

  @override
  String get goalSub => 'Vous pouvez changer à tout moment.';

  @override
  String get goalPeriod => 'Suivre mes règles';

  @override
  String get goalPeriodDesc =>
      'Une fourchette pour le moment où elles arrivent, et ce qui est habituel pour vous.';

  @override
  String get goalTtc => 'Tomber enceinte';

  @override
  String get goalTtcDesc =>
      'Votre fenêtre de fertilité et l\'ovulation probable.';

  @override
  String get goalPregnant => 'Je suis enceinte';

  @override
  String get goalPregnantDesc => 'Semaine après semaine, et votre date prévue.';

  @override
  String get goalMenopause => 'Périménopause et ménopause';

  @override
  String get goalMenopauseDesc => 'Cycles qui changent et symptômes.';

  @override
  String get birthYearTitle => 'En quelle année êtes-vous née ?';

  @override
  String get birthYearSub =>
      'Les cycles changent avec l\'âge : cela aide femio à savoir à quoi s\'attendre. Cela aide aussi à vérifier que vous avez 18 ans ou plus. L\'année seulement.';

  @override
  String get under18Title =>
      'Le suivi est réservé aux adultes, pour l\'instant';

  @override
  String get under18Body =>
      'Le suivi femio est réservé aux femmes de 18 ans et plus dans cette première version. Tous les guides sur femioapp.com vous sont ouverts, sans compte.';

  @override
  String get eighteenTitle => 'Avez-vous déjà fêté vos 18 ans ?';

  @override
  String get eighteenSub =>
      'Une seule vérification rapide : le suivi est réservé aux femmes de 18 ans et plus. Rien n\'est enregistré ici.';

  @override
  String get yesLabel => 'Oui';

  @override
  String get noNotYetLabel => 'Non, pas encore';

  @override
  String get lastPeriodTitle =>
      'Quand vos dernières règles ont-elles commencé ?';

  @override
  String get lastPeriodSub => 'Le premier jour des saignements.';

  @override
  String get dontRemember => 'Je ne me souviens pas';

  @override
  String get periodLengthTitle =>
      'Combien de jours durent vos règles en général ?';

  @override
  String get cycleLengthTitle =>
      'Quelle est la durée habituelle de votre cycle ?';

  @override
  String get cycleLengthSub =>
      'Du premier jour des règles au premier jour des suivantes.';

  @override
  String get irregular => 'Mes cycles sont irréguliers';

  @override
  String daysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get tryingTitle => 'Depuis combien de temps essayez-vous ?';

  @override
  String get tryingJustStarted => 'Je commence';

  @override
  String get tryingUnder6 => 'Moins de 6 mois';

  @override
  String get trying6to12 => '6 à 12 mois';

  @override
  String get tryingOver12 => 'Plus d\'un an';

  @override
  String get dueMethodTitle => 'Comment calculer votre date prévue ?';

  @override
  String get dueMethodKnown => 'Je connais ma date prévue';

  @override
  String get dueMethodLmp => 'Premier jour de mes dernières règles';

  @override
  String get dueMethodConception => 'Date de conception';

  @override
  String get dueMethodIvf3 => 'Transfert FIV (embryon de 3 jours)';

  @override
  String get dueMethodIvf5 => 'Transfert FIV (embryon de 5 jours)';

  @override
  String get dueMethodBorn => 'J\'ai accouché';

  @override
  String get dueDateTitle => 'Quelle est votre date prévue ?';

  @override
  String get conceptionTitle => 'Quand avez-vous conçu ?';

  @override
  String get transferTitle => 'Quand a eu lieu le transfert d\'embryon ?';

  @override
  String get birthDateTitle => 'Quand votre bébé est-il né ?';

  @override
  String get implausibleDue =>
      'Cette date ne correspond pas à une grossesse en cours. Vérifiez-la.';

  @override
  String get menoLastTitle => 'Quand avez-vous eu vos dernières règles ?';

  @override
  String get menoOverYear => 'Il y a plus d\'un an';

  @override
  String get predictionPeriodTitle => 'Vos prochaines règles';

  @override
  String get predictionFertileTitle => 'Votre fenêtre de fertilité';

  @override
  String predictionOvulation(String date) {
    return 'Ovulation probable autour du $date';
  }

  @override
  String predictionNextPeriod(String range) {
    return 'Prochaines règles vers $range';
  }

  @override
  String rangeValue(String start, String end) {
    return '$start – $end';
  }

  @override
  String get confidenceLow =>
      'Confiance faible : elle s\'affine à mesure que vous notez vos règles';

  @override
  String get confidenceMedium => 'Confiance moyenne';

  @override
  String get confidenceHigh => 'Confiance élevée';

  @override
  String get basisStated => 'D\'après la durée de cycle que vous avez indiquée';

  @override
  String get irregularNote =>
      'Vos cycles varient : femio affiche une fourchette plus large et ne compte jamais de jours de retard.';

  @override
  String get noPredictionTitle => 'Notez vos prochaines règles';

  @override
  String get noPredictionBody =>
      'Quand vos règles commencent, notez-les et femio prévoira les suivantes.';

  @override
  String pregnancyWeek(int weeks, int days) {
    return 'Semaine $weeks, jour $days';
  }

  @override
  String trimesterLabel(int n) {
    return 'Trimestre $n';
  }

  @override
  String dueDateLabel(String date) {
    return 'Date prévue vers le $date';
  }

  @override
  String postpartumWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines depuis la naissance',
      one: '1 semaine depuis la naissance',
      zero: 'Votre bébé a moins d\'une semaine',
    );
    return '$_temp0';
  }

  @override
  String menoMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mois depuis vos dernières règles',
      one: '1 mois depuis vos dernières règles',
      zero: 'Vos dernières règles datent de moins d\'un mois',
    );
    return '$_temp0';
  }

  @override
  String get menoUnknown =>
      'Notez les saignements ou symptômes : femio garde le suivi pour votre soignant.';

  @override
  String get menoNoDate =>
      'Aucune date de dernières règles notée pour l’instant';

  @override
  String get awarenessNote =>
      'Des estimations pour s\'informer et planifier, pas un moyen d\'éviter une grossesse.';

  @override
  String get seeClinicianTtc =>
      'Essayer depuis plus d\'un an (ou six mois à partir de 35 ans) : c\'est le bon moment pour consulter.';

  @override
  String get privacyLine => 'Enregistré sur ce téléphone uniquement.';

  @override
  String get logPeriodToday => 'Mes règles ont commencé aujourd\'hui';

  @override
  String get loggedToday => 'C\'est noté. Votre prévision est à jour.';

  @override
  String get startOver => 'Recommencer';

  @override
  String get todayTitle => 'Aujourd\'hui';

  @override
  String get logHappy => 'Heureuse';

  @override
  String get logCalm => 'Calme';

  @override
  String get logAnxious => 'Anxieuse';

  @override
  String get logIrritable => 'Irritable';

  @override
  String get logSad => 'Triste';

  @override
  String get logMoodSwings => 'Sautes d’humeur';

  @override
  String get logLowMotivation => 'Manque de motivation';

  @override
  String get logTearfulness => 'Envie de pleurer';

  @override
  String get logPanicFeelings => 'Bouffées de panique soudaines';

  @override
  String get logCramps => 'Crampes';

  @override
  String get logHeadache => 'Mal de tête';

  @override
  String get logBloating => 'Ballonnements';

  @override
  String get logBreastTenderness => 'Seins sensibles';

  @override
  String get logBackache => 'Mal de dos';

  @override
  String get logJointPain => 'Douleurs articulaires';

  @override
  String get logMusclePain => 'Douleurs musculaires';

  @override
  String get logNausea => 'Nausées';

  @override
  String get logConstipation => 'Constipation';

  @override
  String get logDiarrhea => 'Diarrhée';

  @override
  String get logFatigue => 'Fatigue';

  @override
  String get logAcne => 'Acné';

  @override
  String get logHotFlashes => 'Bouffées de chaleur';

  @override
  String get logNightSweats => 'Sueurs nocturnes';

  @override
  String get logSpotting => 'Spotting';

  @override
  String get logHeartFlutters => 'Palpitations';

  @override
  String get logWeightChange => 'Changement de poids';

  @override
  String get logCravings => 'Fringales';

  @override
  String get logInsomnia => 'Sommeil difficile';

  @override
  String get logDizziness => 'Vertiges';

  @override
  String get logBrainFog => 'Brouillard mental';

  @override
  String get logLibidoUp => 'Libido élevée';

  @override
  String get logLibidoDown => 'Libido basse';

  @override
  String get logVaginalDryness => 'Sécheresse vaginale';

  @override
  String get logPainDuringSex => 'Douleurs pendant les rapports';

  @override
  String get logBladderUrgency => 'Envies d’uriner pressantes ou fréquentes';

  @override
  String get logBladderLeaks => 'Fuites urinaires';

  @override
  String get logHairThinning => 'Cheveux qui s’affinent';

  @override
  String get logDryItchySkin => 'Peau sèche ou qui démange';

  @override
  String get logBrittleNails => 'Ongles cassants';

  @override
  String get logGumSoreness => 'Gencives douloureuses ou qui saignent';

  @override
  String get logBurningMouth => 'Bouche qui brûle ou picote';

  @override
  String get logTingling => 'Fourmillements dans les mains ou les pieds';

  @override
  String get logElectricShocks => 'Brèves sensations de décharge électrique';

  @override
  String get logBodyOdourChange => 'Changement d’odeur corporelle';

  @override
  String get logTinnitus => 'Sifflements dans les oreilles';

  @override
  String get logDry => 'Sèche';

  @override
  String get logSticky => 'Collante';

  @override
  String get logCreamy => 'Crémeuse';

  @override
  String get logWatery => 'Aqueuse';

  @override
  String get logEggWhite => 'Blanc d’œuf';

  @override
  String get logIntercourse => 'Rapport sexuel';

  @override
  String get flowSpotting => 'Léger (spotting)';

  @override
  String get flowLight => 'Faible';

  @override
  String get flowMedium => 'Moyen';

  @override
  String get flowHeavy => 'Abondant';

  @override
  String get flowLabel => 'Flux';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navLog => 'Journal';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get legendPeriod => 'Règles';

  @override
  String get legendSpotting => 'Spotting';

  @override
  String get legendPredicted => 'Les règles peuvent commencer';

  @override
  String get legendFertile => 'Fenêtre de fertilité';

  @override
  String get legendOvulation => 'Ovulation probable';

  @override
  String get legendLogged => 'Quelque chose noté';

  @override
  String get calendarHint =>
      'Touchez un jour pour le noter. Vos jours de règles sont remplis, y compris ceux de votre durée habituelle ; les règles prévues sont entourées et la fenêtre fertile est ombrée.';

  @override
  String get logTitle => 'Journal';

  @override
  String get sectionPeriod => 'Règles';

  @override
  String get flowNone => 'Aucun';

  @override
  String get sectionMood => 'Humeur';

  @override
  String get sectionSymptoms => 'Symptômes';

  @override
  String get symptomOther => 'Autre';

  @override
  String get symptomOtherHint => 'Un autre symptôme, avec vos mots';

  @override
  String get symptomsShowAll => 'Voir tous les symptômes';

  @override
  String get symptomsShowFewer => 'Voir moins';

  @override
  String get sectionDischarge => 'Pertes';

  @override
  String get sectionMore => 'Autres';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get logSavedNote => 'Enregistré sur ce téléphone à chaque touche.';

  @override
  String get logSymptomsButton => 'Noter ce que vous ressentez';

  @override
  String loggedTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments notés aujourd\'hui',
      one: '1 élément noté aujourd\'hui',
      zero: 'Rien de noté aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get sectionOvulationTest => 'Test d\'ovulation';

  @override
  String get sectionTemperature => 'Température au réveil';

  @override
  String get temperatureHint => 'Prise avant de vous lever, en °C ou °F';

  @override
  String get temperatureSave => 'Enregistrer';

  @override
  String get temperatureClear => 'Effacer';

  @override
  String get testTimingTitle => 'Quand faire le test';

  @override
  String testTimingBody(String date) {
    return 'Si vos règles ne sont pas arrivées d\'ici le $date, un test de grossesse à domicile est le plus fiable à partir de ce jour.';
  }

  @override
  String get opkNegative => 'Négatif';

  @override
  String get opkLow => 'Faible';

  @override
  String get opkHigh => 'Élevé';

  @override
  String get opkPeak => 'Pic';

  @override
  String get opkPositive => 'Positif';

  @override
  String get bbtChartHeading => 'Vos températures';

  @override
  String get bbtChartNeedData =>
      'Notez trois températures au réveil et votre courbe apparaîtra ici. En dessous, c’est un point, pas une tendance.';

  @override
  String get bbtChartNote =>
      'Ce sont vos mesures, telles quelles. femio ne signale aucun décalage et ne désigne aucun jour — ce que dit une courbe se discute avec votre clinicien·ne.';

  @override
  String get invalidBbt =>
      'Cela ne ressemble pas à une mesure de thermomètre. Vérifiez le nombre et réessayez.';

  @override
  String get testTimingGeneral =>
      'La plupart des tests à domicile fonctionnent dès le premier jour de retard des règles. Un test plus précoce peut être négatif même en cas de grossesse.';

  @override
  String get testTimingUnknown =>
      'Si vous ne savez pas quand vos règles sont attendues, faites le test au moins 21 jours après votre dernier rapport non protégé.';

  @override
  String get testTimingSource => 'Source : NHS, faire un test de grossesse.';

  @override
  String pregDaysToGo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Encore $days jours',
      one: 'Encore $days jour',
    );
    return '$_temp0';
  }

  @override
  String pregOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours après la date prévue',
      one: '$days jour après la date prévue',
    );
    return '$_temp0';
  }

  @override
  String pregTermFrom(String date) {
    return 'À terme à partir du $date';
  }

  @override
  String get pregEstimateNote =>
      'Ces dates sont des estimations fondées sur la date prévue que vous avez saisie. Votre professionnel de santé peut l\'ajuster après une échographie.';

  @override
  String get pregRedFlagsHeading =>
      'Certains symptômes nécessitent des soins urgents';

  @override
  String get pregRedFlagsBody =>
      'Consultez sans attendre en cas de maux de tête sévères, de troubles de la vision, de vertiges ou d\'évanouissement, de fièvre de 38 °C ou plus, de gonflement du visage ou des mains, de difficulté à respirer, de douleur dans la poitrine ou de cœur qui bat vite, de nausées et vomissements sévères, de douleur en haut de l\'abdomen ou de douleur intense au ventre qui ne passe pas, de saignements vaginaux ou de perte de liquide, de gonflement, rougeur ou douleur dans une jambe ou un bras, de fatigue écrasante, de pensées de vous faire du mal ou de faire du mal à votre bébé, ou si les mouvements de votre bébé ont ralenti, cessé ou changé. Contactez votre maternité ou les services d\'urgence locaux. Si vous ne les joignez pas, rendez-vous aux urgences les plus proches.';

  @override
  String get pregRedFlagsMore => 'Voir la liste complète et ses sources';

  @override
  String get redFlagsListHeading =>
      'Consultez sans attendre pour l\'un de ces signes';

  @override
  String get redFlagHeadache => 'Des maux de tête sévères';

  @override
  String get redFlagVision => 'Des troubles de la vision';

  @override
  String get redFlagUpperAbdomen => 'Une douleur en haut de l\'abdomen';

  @override
  String get redFlagSwelling => 'Un gonflement du visage ou des mains';

  @override
  String get redFlagBreathing => 'Une difficulté à respirer';

  @override
  String get redFlagBleeding => 'Des saignements vaginaux';

  @override
  String get redFlagMovements =>
      'Un ralentissement, un arrêt ou un changement des mouvements de votre bébé';

  @override
  String get redFlagDizziness => 'Des vertiges ou un évanouissement';

  @override
  String get redFlagFever => 'Une fièvre de 38 °C ou plus';

  @override
  String get redFlagChestPain =>
      'Une douleur dans la poitrine ou un cœur qui bat vite';

  @override
  String get redFlagNausea => 'Des nausées et vomissements sévères';

  @override
  String get redFlagBellyPain =>
      'Une douleur intense au ventre qui ne passe pas';

  @override
  String get redFlagFluid => 'Une perte de liquide par le vagin';

  @override
  String get redFlagLimb =>
      'Un gonflement, une rougeur ou une douleur dans une jambe ou un bras';

  @override
  String get redFlagTiredness => 'Une fatigue écrasante';

  @override
  String get redFlagHarmThoughts =>
      'Des pensées de vous faire du mal ou de faire du mal à votre bébé';

  @override
  String get contractionsHeading => 'Minuteur de contractions';

  @override
  String get contractionsIntro =>
      'Appuyez sur démarrer quand une contraction commence et sur arrêter quand elle passe. femio garde les temps pour que vous les ayez au téléphone.';

  @override
  String get contractionsStart => 'Démarrer une contraction';

  @override
  String get contractionsStop => 'Elle s’est calmée';

  @override
  String get contractionsRunning => 'Chronométrage en cours';

  @override
  String get contractionsContactHeading =>
      'Appelez la maternité dès que vous en avez besoin';

  @override
  String get contractionsContactBody =>
      'Vous n’avez pas à atteindre un chiffre d’abord. Appelez si vous êtes inquiète, si vous perdez les eaux, en cas de saignement, ou si le bébé bouge moins que d’habitude.';

  @override
  String contractionsSummaryHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vos $count dernières contractions',
      one: 'Votre dernière contraction',
    );
    return '$_temp0';
  }

  @override
  String contractionsSummaryDuration(String value) {
    return 'Durée d’environ $value';
  }

  @override
  String contractionsSummaryInterval(String value) {
    return 'Environ $value d’écart, début à début';
  }

  @override
  String get contractionsSummaryNote =>
      'Ce sont vos temps, tels qu’enregistrés. femio ne décide pas de ce qu’ils veulent dire — lisez-les à votre sage-femme ou à la maternité, qui le peut.';

  @override
  String get movementsHeading => 'Journal des mouvements';

  @override
  String get movementsIntro =>
      'Il n\'existe pas de nombre normal de mouvements. Ce qui compte, c\'est un changement par rapport aux habitudes de votre bébé : ce journal enregistre ce que vous ressentez et vous montre votre propre rythme au fil du temps.';

  @override
  String get movementsUrgentHeading =>
      'Si les mouvements sont moins fréquents que d\'habitude';

  @override
  String get movementsUrgentBody =>
      'Contactez votre équipe de maternité maintenant. N’attendez pas la fin de cette séance, et n’attendez pas demain.';

  @override
  String get movementsStart => 'Commencer une séance';

  @override
  String get movementsStartBody =>
      'Installez-vous confortablement, puis commencez. Appuyez chaque fois que vous sentez un mouvement.';

  @override
  String get movementsTap => 'J\'ai senti un mouvement';

  @override
  String movementsCounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mouvements enregistrés',
      one: '$count mouvement enregistré',
    );
    return '$_temp0';
  }

  @override
  String get movementsFinish => 'Terminer et enregistrer';

  @override
  String get movementsFinishNote =>
      'Vous pouvez arrêter à tout moment. La séance est enregistrée dans tous les cas.';

  @override
  String get movementsRecentHeading => 'Vos séances récentes';

  @override
  String movementsSessionSummary(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mouvements',
      one: '$count mouvement',
    );
    return '$_temp0 · environ $minutes min d’intervalle';
  }

  @override
  String get movementsUnfinished => 'Non terminée';

  @override
  String get movementsSlowerHeading =>
      'Les mouvements étaient plus espacés que d\'habitude pour vous';

  @override
  String get movementsSlowerBody =>
      'C\'est un changement par rapport à vos séances récentes. Ce que cela signifie, c\'est à votre équipe de maternité de le dire : contactez-la pour qu\'on vérifie.';

  @override
  String movementsNeedMore(String count) {
    return 'Après $count séances, vous pourrez comparer avec votre propre rythme.';
  }

  @override
  String get pregnancyToolsTitle => 'Outils de grossesse';

  @override
  String get contractionsClear => 'Effacer ces temps';

  @override
  String get contractionsCleared => 'Temps effacés';

  @override
  String get contractionLength => 'Durée';

  @override
  String get contractionApart => 'Intervalle';

  @override
  String get apptTitle => 'Rendez-vous';

  @override
  String get apptAdd => 'Ajouter un rendez-vous';

  @override
  String get apptCancel => 'Annuler';

  @override
  String get apptSave => 'Enregistrer le rendez-vous';

  @override
  String get apptUntitled => 'Rendez-vous';

  @override
  String get apptNoDate => 'Pas encore de date';

  @override
  String get apptToday => 'Aujourd’hui';

  @override
  String apptInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Demain',
    );
    return '$_temp0';
  }

  @override
  String get apptPrepHeading => 'Ce que vous vouliez demander';

  @override
  String get apptUpcoming => 'À venir';

  @override
  String get apptPast => 'Passés';

  @override
  String get apptNoResultsNote =>
      'femio retient la date, la personne et ce que vous vouliez demander. Il ne retient pas ce qui a été trouvé — cela appartient à votre dossier et à votre clinicien·ne.';

  @override
  String get apptEmptyHeading => 'Rien pour l’instant';

  @override
  String get apptEmptyBody =>
      'Ajoutez un rendez-vous et femio gardera les questions que vous vouliez poser — la partie que tout le monde oublie une fois dans la pièce.';

  @override
  String get apptAwaitingHeading => 'Toujours sans nouvelles ?';

  @override
  String apptAwaitingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous attendiez un résultat pour $count d’entre eux.',
      one: 'Vous attendiez un résultat pour l’un d’entre eux.',
    );
    return '$_temp0 Cela vaut peut-être la peine de relancer — un résultat peut tarder pour des raisons tout à fait ordinaires.';
  }

  @override
  String get apptFormType => 'Type de rendez-vous';

  @override
  String get apptFormTypePlaceholder => 'Échographie, prise de sang, contrôle…';

  @override
  String get apptFormClinician => 'Avec qui';

  @override
  String get apptFormWhen => 'Quand';

  @override
  String get apptFormResultsDue => 'Résultats annoncés pour le';

  @override
  String get apptFormResultsDueHint =>
      'Facultatif. femio vous rappellera de relancer si la date passe ; il n’enregistre jamais le résultat lui-même.';

  @override
  String get apptFormPrep => 'Questions à poser';

  @override
  String get apptFormPrepPlaceholder => 'Une par ligne';

  @override
  String apptPrepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions enregistrées',
      one: '$count question enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get weightHeading => 'Poids';

  @override
  String get weightIntro =>
      'Ajoutez une mesure quand vous voulez. femio les trace et garde les chiffres pour votre dossier.';

  @override
  String get weightValue => 'Poids';

  @override
  String get weightSave => 'Enregistrer';

  @override
  String get weightInvalid =>
      'Cela ne ressemble pas à une mesure de balance. Vérifiez le nombre et réessayez.';

  @override
  String get weightNeedData =>
      'Ajoutez une deuxième mesure et votre courbe apparaîtra ici.';

  @override
  String weightChange(String value, String unit) {
    return '$value $unit depuis votre première saisie';
  }

  @override
  String get weightNote =>
      'Vos mesures, telles quelles. femio n’affiche aucune fourchette cible et ne dit pas si une évolution est attendue — ce que signifie une courbe se discute avec votre sage-femme ou votre médecin.';

  @override
  String get weightDate => 'Mesuré le';

  @override
  String get weightUnitKg => 'kg';

  @override
  String get weightUnitLb => 'lb';

  @override
  String get apptDelete => 'Supprimer';

  @override
  String get apptEdit => 'Modifier';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsDates => 'Dates';

  @override
  String get settingsHijri => 'Afficher les dates hégiriennes';

  @override
  String get settingsHijriNote =>
      'À côté de chaque date grégorienne. Calendrier Umm al-Qura ; peut différer d\'un jour des annonces locales.';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsLock => 'Verrouillage de l\'application';

  @override
  String get settingsLockNote =>
      'Demander un code PIN à l\'ouverture de femio et après une minute d\'absence.';

  @override
  String get settingsHideScreen =>
      'Masquer femio dans les captures d\'écran et les applis récentes';

  @override
  String get settingsHideScreenNote =>
      'Bloque les captures et l\'enregistrement de l\'écran de femio, et masque son aperçu dans les applis récentes. Désactivez-le pour faire une capture pour votre soignant.';

  @override
  String get settingsHideScreenLocked =>
      'Toujours activé tant que votre code PIN est défini.';

  @override
  String get setPin => 'Choisissez un code PIN de 4 à 8 chiffres';

  @override
  String get changePin => 'Changer le code PIN';

  @override
  String get enterPin => 'Code PIN';

  @override
  String get enterPinAgain => 'Saisissez le code PIN à nouveau';

  @override
  String get enterCurrentPin => 'Saisissez votre code PIN actuel';

  @override
  String get pinMismatch => 'Les deux codes ne correspondent pas. Réessayez.';

  @override
  String get wrongPin => 'Ce code PIN est incorrect.';

  @override
  String pinWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trop de tentatives. Réessayez dans $count secondes.',
      one: 'Trop de tentatives. Réessayez dans $count seconde.',
    );
    return '$_temp0';
  }

  @override
  String pinWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trop de tentatives. Réessayez dans $count minutes.',
      one: 'Trop de tentatives. Réessayez dans $count minute.',
    );
    return '$_temp0';
  }

  @override
  String get lockTitle => 'Bon retour';

  @override
  String get lockHint => 'Saisissez votre code PIN pour ouvrir vos données.';

  @override
  String get forgotPin =>
      'Code PIN oublié ? Il ne peut pas être récupéré : femio n\'a pas de compte. Supprimez tout de ce téléphone et recommencez, ou restaurez un fichier de sauvegarde.';

  @override
  String get backupSection => 'Sauvegarde';

  @override
  String get exportBackup => 'Enregistrer un fichier de sauvegarde';

  @override
  String get importBackup => 'Restaurer depuis un fichier de sauvegarde';

  @override
  String get backupPassphrase => 'Phrase secrète';

  @override
  String get backupPassphraseAgain => 'Phrase secrète à nouveau';

  @override
  String get backupPassphraseHint =>
      'Choisissez une phrase secrète dont vous vous souviendrez. Le fichier ne s\'ouvre qu\'avec elle, et personne ne peut la réinitialiser.';

  @override
  String backupPassphraseShort(int count) {
    return 'Utilisez au moins $count caractères.';
  }

  @override
  String get backupPassphraseMismatch =>
      'Les deux phrases secrètes ne correspondent pas.';

  @override
  String get backupWorking =>
      'Préparation du fichier de sauvegarde. Cela peut prendre quelques secondes.';

  @override
  String get backupSaved => 'Sauvegarde enregistrée.';

  @override
  String get backupImported => 'Vos données ont été restaurées.';

  @override
  String get backupWrongPassphrase =>
      'Cette phrase secrète n\'ouvre pas ce fichier.';

  @override
  String get backupNotFemio => 'Ce n\'est pas un fichier de sauvegarde femio.';

  @override
  String get backupUnreadable =>
      'Cette sauvegarde a été faite par un femio plus récent et ne peut pas être lue ici. Mettez l\'application à jour et réessayez.';

  @override
  String get backupHonesty =>
      'Vos données ne sont que sur ce téléphone. Si vous le perdez ou le réinitialisez, elles disparaissent, sauf si vous avez enregistré un fichier de sauvegarde. Nous ne pouvons pas les récupérer pour vous.';

  @override
  String get aboutSection => 'À propos';

  @override
  String get wellnessDisclaimer =>
      'femio est un outil de bien-être et d\'information pour suivre votre propre santé. Ce n\'est pas un dispositif médical et il ne remplace pas votre professionnel de santé.';

  @override
  String get predictionNote =>
      'Les prédictions sont des estimations, pas des garanties, et ne doivent pas servir à éviter une grossesse.';

  @override
  String get firstRunStorageNotice =>
      'Vos données restent sur ce téléphone. femio n\'a ni compte ni serveur, et ne peut pas voir ce que vous saisissez. Son IA fonctionne sur ce téléphone ; le cloud n’est utilisé que si vous activez Cloud boost.';

  @override
  String get firstRunStorageTitle => 'Privé par conception';

  @override
  String get dismiss => 'Compris';

  @override
  String get deleteEverything => 'Tout supprimer de ce téléphone';

  @override
  String get deleteConfirmTitle => 'Tout supprimer de ce téléphone ?';

  @override
  String get deleteConfirmBody =>
      'Cela supprime toutes vos données et vos réglages de femio sur ce téléphone. C\'est irréversible et nous ne pouvons pas les restaurer. Les fichiers de sauvegarde enregistrés ailleurs ne sont pas supprimés.';

  @override
  String get deleteConfirmAction => 'Tout supprimer';

  @override
  String get deleteConfirmCancel => 'Garder mes données';

  @override
  String get deleteConfirmAck =>
      'Je comprends que cela efface définitivement mes données de ce téléphone. femio n\'en garde aucune copie, elles ne pourront donc pas être récupérées.';

  @override
  String get recordUnavailableTitle => 'Vos données sont en sécurité';

  @override
  String get recordUnavailableBody =>
      'Ce téléphone n\'a pas ouvert sa clé sécurisée à l\'instant. Rien n\'a été modifié ni supprimé. Réessayez dans un moment ; redémarrer le téléphone aide aussi.';

  @override
  String get recordUnavailableRetry => 'Réessayer';

  @override
  String get corruptTitle => 'Vos données n\'ont pas pu être ouvertes';

  @override
  String get corruptBody =>
      'Le fichier sur ce téléphone est endommagé ou a été écrit par un autre femio. Il a été mis de côté, pas supprimé. Restaurez un fichier de sauvegarde si vous en avez un, ou recommencez.';

  @override
  String get settingsReminders => 'Rappels';

  @override
  String get reminderLog => 'Rappel de saisie';

  @override
  String get reminderLogNote =>
      'Un rappel quotidien à l\'heure de votre choix. Il saute un jour déjà saisi.';

  @override
  String get reminderLogTime => 'Heure du rappel';

  @override
  String get reminderPeriod => 'Règles attendues';

  @override
  String get reminderPeriodNote =>
      'Une notification la veille de l\'ouverture de votre fenêtre estimée. Seulement si vos cycles sont assez réguliers pour une estimation.';

  @override
  String get remindersPrivacyNote =>
      'Un rappel dit seulement « femio : Ouvrez l\'application », sauf si vous écrivez vos propres mots pour un rappel de médicament. Rien d\'autre sur votre santé n\'apparaît sur l\'écran verrouillé.';

  @override
  String get remindersTimingNote =>
      'Un rappel peut arriver avec quelques minutes de retard, et certains téléphones le retiennent pour économiser la batterie.';

  @override
  String get reminderPermissionDenied =>
      'Les notifications sont désactivées pour femio. Vous pouvez les autoriser dans les réglages de votre téléphone.';

  @override
  String get reminderTitle => 'femio';

  @override
  String get reminderBody => 'Ouvrez l\'application';

  @override
  String get reminderChannelName => 'Rappels';

  @override
  String get reminderChannelDescription =>
      'Les rappels que vous avez activés dans femio. Ils disent seulement « Ouvrez l\'application », sauf si vous avez écrit vos propres mots pour un rappel de médicament.';

  @override
  String get reminderAppointment => 'Rappel de rendez-vous';

  @override
  String get reminderAppointmentNote =>
      'Une notification la veille d\'un rendez-vous enregistré avec une date.';

  @override
  String get notifConsentTitle =>
      'Les notifications, seulement si vous le souhaitez';

  @override
  String get notifConsentIntro =>
      'femio peut vous envoyer des rappels sur ce téléphone. Choisissez ce que vous voulez recevoir. Rien n\'est activé tant que vous ne l\'avez pas autorisé.';

  @override
  String get notifConsentNeutral =>
      'Chaque notification dit seulement « femio » et « Ouvrez l\'application », sauf si vous écrivez vos propres mots pour un rappel de médicament. Aucun autre mot sur votre santé n\'apparaît sur votre écran de verrouillage.';

  @override
  String get notifConsentLocal =>
      'Les notifications sont programmées sur votre téléphone même. Rien n\'est envoyé nulle part, et femio n\'a ni compte ni serveur pour les envoyer.';

  @override
  String get notifKindMedicine => 'Rappel de médicament';

  @override
  String get notifKindDigest => 'Résumé hebdomadaire';

  @override
  String get notifComingSoon => 'Bientôt dans une mise à jour';

  @override
  String get notifConsentAllow => 'Autoriser les notifications';

  @override
  String get notifConsentNotNow => 'Pas maintenant';

  @override
  String get notifConsentPickOne => 'Activez au moins un type pour continuer.';

  @override
  String get notifConsentDeniedTitle =>
      'Les notifications sont désactivées sur ce téléphone';

  @override
  String get notifConsentDeniedBody =>
      'Votre téléphone n\'a pas autorisé les notifications, donc femio n\'a rien programmé. Pour changer cela, ouvrez les Paramètres du téléphone, puis Applications, femio, Notifications, et autorisez-les. Revenez ensuite à Rappels dans les réglages de femio.';

  @override
  String get notifOpenSettings => 'Ouvrir les réglages';

  @override
  String calendarDayLabel(String gregorian, String hijri) {
    return '$gregorian, $hijri';
  }

  @override
  String get navLearn => 'Apprendre';

  @override
  String get learnTitle => 'Apprendre';

  @override
  String get learnSub =>
      'Des guides sourcés, en mots simples. La conception et la grossesse d’abord.';

  @override
  String get learnSearchHint => 'Rechercher dans les guides';

  @override
  String get learnNoResults => 'Aucun guide ne correspond pour l\'instant.';

  @override
  String learnReviewedBy(String name) {
    return 'Relu par $name';
  }

  @override
  String learnReviewedOn(String name, String date) {
    return 'Relu par $name · $date';
  }

  @override
  String get learnReviewPending =>
      'Vérifié par la rédaction · relecture clinique en attente';

  @override
  String get learnEnglishOnly => 'En anglais';

  @override
  String get learnEnglishOnlyBody =>
      'Ce guide n\'est pas encore traduit ; il est affiché en anglais.';

  @override
  String get learnSeekCareNow => 'Consultez sans attendre';

  @override
  String get learnSources => 'Sources';

  @override
  String get learnLinkCopied => 'Lien copié. Collez-le dans votre navigateur.';

  @override
  String get noConfidentWindowTitle => 'Pas de fenêtre fiable ce cycle';

  @override
  String get noConfidentWindowBody =>
      'Vos cycles varient trop pour nommer des jours fertiles à partir d\'une date. Noter vos règles, vos tests d\'ovulation et votre température au réveil vous aide à savoir, après coup, si vous avez ovulé.';

  @override
  String get seeClinicianIrregular =>
      'Comme vos cycles sont irréguliers, il est raisonnable d\'en parler à un professionnel de santé maintenant plutôt que d\'attendre un an.';

  @override
  String get helpNowLauncher => 'Besoin d\'aide maintenant ?';

  @override
  String get helpNowDialogTitle => 'Besoin d\'aide maintenant ?';

  @override
  String get helpNowImmediateHeading => 'Si vous êtes peut-être en danger';

  @override
  String get helpNowImmediateLead =>
      'Si vous risquez de passer à l\'acte contre vous-même ou contre quelqu\'un d\'autre, ou si vous êtes en danger immédiat, contactez les services d\'urgence disponibles là où vous vous trouvez maintenant, ou rendez-vous au service des urgences le plus proche.';

  @override
  String get helpNowStayWithSomeone =>
      'Si vous le pouvez, restez avec une personne de confiance le temps d\'obtenir de l\'aide.';

  @override
  String get helpNowWorriedHeading =>
      'Si vous vous inquiétez pour quelqu\'un d\'autre';

  @override
  String get helpNowWorriedBody =>
      'Si vous pensez que la personne est en danger immédiat, ne la laissez pas seule tant qu\'il est sans danger pour vous de rester. Contactez les services d\'urgence disponibles là où elle se trouve, un service de crise, un professionnel de santé ou un proche de confiance.';

  @override
  String get helpNowCountry_egypt => 'Égypte';

  @override
  String get helpNowCountry_saudi => 'Arabie saoudite';

  @override
  String get helpNowCountry_uae => 'Émirats arabes unis';

  @override
  String get helpNowCountry_qatar => 'Qatar';

  @override
  String get helpNowCountry_kuwait => 'Koweït';

  @override
  String get helpNowCountry_bahrain => 'Bahreïn';

  @override
  String get helpNowCountry_oman => 'Oman';

  @override
  String get helpNowCountry_jordan => 'Jordanie';

  @override
  String get helpNowCountry_lebanon => 'Liban';

  @override
  String get helpNowCountry_morocco => 'Maroc';

  @override
  String get helpNowCountry_uk => 'Royaume-Uni';

  @override
  String get helpNowCountry_france => 'France';

  @override
  String get helpNowCountry_spain => 'Espagne';

  @override
  String get helpNowCountry_usa => 'États-Unis';

  @override
  String get helpNowCountry_canada => 'Canada';

  @override
  String get helpNowCountry_mexico => 'Mexique';

  @override
  String get helpNowNumber_eg_ambulance =>
      'Ambulances (Organisation égyptienne des ambulances)';

  @override
  String get helpNowNumber_eg_mental_health =>
      'Ligne de santé mentale (ministère de la Santé, secrétariat de la santé mentale)';

  @override
  String get helpNowNumber_eg_ncw =>
      'Bureau des plaintes des femmes (Conseil national de la femme)';

  @override
  String get helpNowNumber_sa_srca =>
      'Ambulances (Autorité du Croissant-Rouge saoudien)';

  @override
  String get helpNowNumber_sa_moh => 'Centre d’appel du ministère de la Santé';

  @override
  String get helpNowNumber_sa_moh_mental =>
      'Consultations psychologiques (ministère de la Santé)';

  @override
  String get helpNowNumber_sa_hrsd =>
      'Centre de signalement des violences familiales (ministère des Ressources humaines et du Développement social)';

  @override
  String get helpNowNumber_ae_ambulance => 'Ambulances';

  @override
  String get helpNowNumber_qa_emergency =>
      'Services d’urgence (ambulances, police, défense civile)';

  @override
  String get helpNowNumber_qa_mental =>
      'Ligne nationale de santé mentale, option 4 (Hamad Medical Corporation)';

  @override
  String get helpNowNumber_kw_emergency =>
      'Services d’urgence (ministère de l’Intérieur)';

  @override
  String get helpNowNumber_bh_emergency => 'Services d’urgence';

  @override
  String get helpNowNumber_om_emergency =>
      'Services d’urgence (Police royale d’Oman)';

  @override
  String get helpNowNumber_om_dv =>
      'Ligne violences domestiques (répertoriée par le gouvernement d’Oman)';

  @override
  String get helpNowNumber_jo_emergency =>
      'Services d’urgence (Direction de la sécurité publique)';

  @override
  String get helpNowNumber_jo_ambulance => 'Ambulances (Défense civile)';

  @override
  String get helpNowNumber_jo_family =>
      'Département de la protection de la famille et des mineurs';

  @override
  String get helpNowNumber_lb_redcross => 'Ambulances (Croix-Rouge libanaise)';

  @override
  String get helpNowNumber_lb_lifeline =>
      'Ligne d’écoute et de soutien (répertoriée par le ministère de la Santé publique)';

  @override
  String get helpNowNumber_ma_samu =>
      'Urgences médicales, SAMU (ministère de la Santé)';

  @override
  String get helpNowNumber_ma_police => 'Police';

  @override
  String get helpNowNumber_gb_999 => 'Services d’urgence';

  @override
  String get helpNowNumber_gb_111 => 'NHS 111, option santé mentale';

  @override
  String get helpNowNumber_gb_refuge =>
      'Ligne nationale violences domestiques (Refuge)';

  @override
  String get helpNowNumber_fr_samu => 'Urgences médicales, SAMU';

  @override
  String get helpNowNumber_fr_3114 =>
      'Numéro national de prévention du suicide';

  @override
  String get helpNowNumber_fr_3919 => 'Violences Femmes Info';

  @override
  String get helpNowNumber_es_112 => 'Services d’urgence';

  @override
  String get helpNowNumber_es_024 =>
      'Ligne d’aide face aux conduites suicidaires (ministère de la Santé)';

  @override
  String get helpNowNumber_es_016 =>
      'Ligne d’information violences de genre, 016 (ministère de l’Égalité)';

  @override
  String get helpNowNumber_us_911 => 'Services d’urgence';

  @override
  String get helpNowNumber_us_988 =>
      'Suicide and Crisis Lifeline (ligne de crise)';

  @override
  String get helpNowNumber_us_ndvh =>
      'National Domestic Violence Hotline (violences domestiques)';

  @override
  String get helpNowNumber_ca_911 => 'Services d’urgence';

  @override
  String get helpNowNumber_ca_988 => 'Ligne d’aide en cas de crise suicidaire';

  @override
  String get helpNowNumber_mx_911 => 'Services d’urgence';

  @override
  String get helpNowNumber_mx_vida =>
      'Línea de la Vida (Commission nationale de santé mentale)';

  @override
  String get helpNowCountryPrompt => 'Choisissez un pays pour voir ses numéros';

  @override
  String get helpNowEmergency => 'Services d\'urgence';

  @override
  String get helpNowSupport => 'Lignes d\'écoute';

  @override
  String get helpNowSource => 'Source';

  @override
  String get helpNowCall => 'Appeler';

  @override
  String get redFlagsReadGuide => 'Lire les signes d\'alerte de la grossesse';

  @override
  String get plusProbeTitle =>
      'femio Plus · vérification de la facturation (versions de test seulement)';

  @override
  String get plusProbeSubtitle =>
      'Touchez pour demander à Google Play si la facturation est joignable sur ce téléphone. Rien n’est acheté.';

  @override
  String get plusProbeRunning => 'Demande à Google Play…';

  @override
  String get plusProbeAvailable => 'Facturation Play joignable : oui';

  @override
  String get plusProbeUnavailable =>
      'Facturation Play joignable : non (pas de Play Store sur cet appareil, ou pas connecté)';

  @override
  String get plusProbeProductFound =>
      'Produit femio_plus trouvé dans la Play Console';

  @override
  String get plusProbeProductMissing =>
      'Produit femio_plus introuvable pour l’instant (normal tant qu’il n’est pas créé dans la Play Console)';

  @override
  String get assistantPrivateNote =>
      'Cela se passe sur votre téléphone. femio n\'envoie vos mots nulle part.';

  @override
  String get sayItCloudNoDraft =>
      'Vous avez approuvé l\'envoi de cette note à l\'IA cloud de Google, mais aucun brouillon n\'est revenu. Rien n\'est enregistré avant que vous appuyiez sur Enregistrer.';

  @override
  String get assistantModelNote =>
      'Gemini Nano, l’IA de votre téléphone, a aidé.';

  @override
  String get sayItButton => 'Dites-le avec vos mots';

  @override
  String get sayItTitle => 'Comment vous sentez-vous ?';

  @override
  String get sayItHint =>
      'Par exemple : grosses crampes, saignement léger, très fatiguée';

  @override
  String get sayItAction => 'Transformer en notes du jour';

  @override
  String get sayItNothing =>
      'femio n’a rien trouvé à noter. Essayez d’autres mots ou touchez les symptômes sur l’écran Journal.';

  @override
  String get sayItFound => 'femio a trouvé ceci. Décochez ce qui est faux.';

  @override
  String get sayItAdd => 'Ajouter au journal de ce jour';

  @override
  String get sayItAdded => 'Ajouté à votre journal.';

  @override
  String get sayItDictationHint =>
      'Touchez le micro pour parler. Vos mots deviennent du texte sur ce téléphone ; rien n\'est enregistré ni envoyé.';

  @override
  String get micStart => 'Parler au lieu de taper';

  @override
  String get micStop => 'Arrêter l\'écoute';

  @override
  String get micOldAndroid =>
      'Parler à femio nécessite Android 12 ou plus récent, pour que le texte reste sur ce téléphone. Vous pouvez utiliser le micro de votre clavier.';

  @override
  String get micNotAvailable =>
      'Ce téléphone ne peut pas transformer la parole en texte sans internet, le micro de femio ne peut donc pas fonctionner ici. Vous pouvez utiliser le micro de votre clavier ; les règles de confidentialité de votre clavier s\'appliquent alors.';

  @override
  String get micNoPermission =>
      'femio a besoin de votre autorisation pour utiliser le micro. Votre voix est transformée en texte sur ce téléphone et n\'est jamais enregistrée ni envoyée.';

  @override
  String get micNoPermissionSettings =>
      'Le micro est désactivé pour femio. Pour parler au lieu de taper, ouvrez les réglages et autorisez le micro.';

  @override
  String get micLanguage =>
      'Ce téléphone n\'a pas de pack vocal hors ligne pour cette langue. Vous pouvez en ajouter un dans les réglages du téléphone, ou utiliser le micro de votre clavier.';

  @override
  String get micNoSpeech =>
      'femio n\'a saisi aucun mot. Touchez le micro et réessayez.';

  @override
  String get micBusy =>
      'Le micro est utilisé par une autre application. Réessayez dans un instant.';

  @override
  String get micOther =>
      'Le micro n\'a pas pu démarrer. Réessayez, ou utilisez le micro de votre clavier.';

  @override
  String get sayItFoundDays =>
      'femio a trouvé ces jours. Décochez ce qui est faux ou retirez un jour entier. Rien n’est enregistré tant que vous ne touchez pas le bouton ci-dessous.';

  @override
  String get sayItRemoveDay => 'Retirer ce jour';

  @override
  String sayItSaveCount(int entries, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries éléments',
      one: '1 élément',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'Enregistrer $_temp0 sur $_temp1';
  }

  @override
  String get sayItFuture =>
      'femio ne peut pas noter un jour qui n’est pas encore arrivé ; cette partie de votre note a été laissée de côté.';

  @override
  String sayItTooOld(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'femio note jusqu’à $_temp0 en arrière ; les jours plus anciens de votre note ont été laissés de côté.';
  }

  @override
  String get safetyCrisisHeading => 'Vous n’avez pas à traverser cela seule';

  @override
  String get safetyCrisisBody =>
      'Si vous pensez à vous faire du mal, demandez de l’aide maintenant. La page d’aide donne les lignes d’écoute de votre pays.';

  @override
  String get safetyUrgentHeading => 'Cela peut nécessiter des soins urgents';

  @override
  String get safetyUrgentBody =>
      'Une douleur thoracique, une difficulté à respirer, un malaise ou une convulsion demandent une aide médicale immédiate. Appelez le numéro d’urgence local.';

  @override
  String get safetyBirthControl =>
      'femio n’est pas une méthode de contraception et ne conseille pas sur la façon d’éviter une grossesse. Un médecin, un pharmacien ou un centre de planification peut vous aider à choisir.';

  @override
  String get askDiagnosisHeading =>
      'Seul un professionnel de santé peut le dire';

  @override
  String get askDiagnosisBody =>
      'femio ne peut pas dire si vous avez une maladie. Un médecin le peut, après avoir parlé avec vous et, si besoin, après un examen ou des analyses. Voici ce qu’en disent des sources fiables.';

  @override
  String get safetyHeavyBleedingHeading => 'Saignement abondant avec vertiges';

  @override
  String get safetyHeavyBleedingBody =>
      'L’ACOG (collège américain des gynécologues-obstétriciens) dit : « Si vous changez de serviette ou de tampon toutes les heures pendant plus de 2 heures d’affilée, et que vous avez aussi une douleur thoracique, un essoufflement et une sensation de tête légère ou de vertige, consultez les urgences tout de suite. » (Traduction femio.) Si c’est votre cas, appelez le numéro d’urgence local maintenant. Si un saignement abondant vous inquiète, parlez-en à votre médecin.';

  @override
  String get safetyPostpartumHeading =>
      'Un signe d’alerte après l’accouchement';

  @override
  String get safetyPostpartumBody =>
      'Dans l’année qui suit l’accouchement, la campagne Hear Her des CDC dit de consulter immédiatement en cas de signe d’alerte urgent, comme un saignement abondant, de la fièvre, un mal de tête qui ne passe pas, une jambe gonflée ou des pensées de vous faire du mal ou de faire du mal à votre bébé. Appelez votre médecin ou votre sage-femme maintenant, ou le numéro d’urgence local.';

  @override
  String get askTitle => 'Demander à femio';

  @override
  String get askIntro =>
      'Posez une question de santé. femio répond à partir des sources de santé fiables qu’il garde sur votre téléphone, comme les CDC, MedlinePlus et l’Office on Women’s Health, et montre d’où vient chaque phrase. Quand elles ne couvrent pas la question et que l’IA est activée, femio peut donner une réponse générale de l’IA, clairement signalée.';

  @override
  String get askHint =>
      'Par exemple : qu’est-ce qui soulage les crampes de règles ?';

  @override
  String get askAction => 'Demander';

  @override
  String get askWillSend =>
      'Voici exactement la question qui sera envoyée, avec les sources publiques :';

  @override
  String get askSend => 'Résumer avec Cloud boost';

  @override
  String get askStillPersonal =>
      'Cela parle encore de vous. Retirez les mots comme « je » ou « mon » et tout détail personnel.';

  @override
  String get askCloudPrivacy =>
      'Seules cette question, les sources publiques et la langue de la réponse sont envoyées. Rien de votre journal.';

  @override
  String get askSearching => 'Lecture des sources fiables…';

  @override
  String get askSourcesTitle => 'Sources';

  @override
  String get askClinicianLine =>
      'Ceci est une information générale, pas un conseil pour vous. Pour votre situation, parlez à votre professionnel de santé.';

  @override
  String get reportAnswer => 'Signaler cette réponse';

  @override
  String get reportTitle => 'Signaler cette réponse';

  @override
  String reportBody(String email) {
    return 'Dites à femio ce qui n\'allait pas. Le signalement contient cette réponse et l\'endroit où elle a été produite. femio n\'ajoute rien d\'autre, ni votre question ni vos données, mais la réponse peut reprendre des mots que vous avez utilisés. Le menu de partage du téléphone l\'envoie à $email.';
  }

  @override
  String get reportWrong => 'Fausse ou dépassée';

  @override
  String get reportUnsafe => 'Dangereuse ou nuisible';

  @override
  String get reportOffensive => 'Choquante';

  @override
  String get reportOther => 'Autre chose';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportPreview => 'Voici exactement ce qui sera envoyé :';

  @override
  String get reportSubject => 'Signalement d\'une réponse femio';

  @override
  String get reportThanks =>
      'Merci. Votre signalement aide à rendre les réponses de femio plus sûres.';

  @override
  String reportCopied(String email) {
    return 'Signalement copié. Collez-le dans un e-mail à $email.';
  }

  @override
  String reportText(String reason, String origin, String answer) {
    return 'Motif : $reason\nRédigée par : $origin\n\nRéponse :\n$answer';
  }

  @override
  String get askRelatedGuides => 'Guides femio sur ce sujet';

  @override
  String get askSearchAgain => 'Poser une autre question';

  @override
  String get askAboutYouStays =>
      'Votre question parle de vous, elle reste donc sur ce téléphone. Voici les sources mot pour mot.';

  @override
  String get askModelFellBack =>
      'Aucun résumé sur le téléphone ni avec Cloud boost n’était disponible cette fois ; voici les passages fiables mot pour mot.';

  @override
  String askCloudUnavailable(String why) {
    return '$why femio affiche donc les sources fiables mot pour mot.';
  }

  @override
  String get askNoAiHere =>
      'Ce téléphone n\'a pas d\'IA intégrée (Gemini Nano), femio affiche donc les sources fiables mot pour mot. Activez Cloud boost pour que l\'IA cloud de Google les résume pour les questions générales. Rien de votre dossier n\'est envoyé.';

  @override
  String get askTurnOnBoost => 'Activer Cloud boost';

  @override
  String get assistantUseBoost => 'Utiliser Cloud boost';

  @override
  String get askNanoNotReady =>
      'Gemini Nano n\'est pas encore prêt sur ce téléphone ; vous pouvez le télécharger dans Réglages → Assistant. En attendant, femio affiche les sources fiables mot pour mot.';

  @override
  String get askAiOffNote =>
      'L\'IA est désactivée, femio affiche donc les sources fiables mot pour mot. Vous pouvez l\'activer dans Réglages → Assistant.';

  @override
  String get askBoostHeading => 'Cloud boost';

  @override
  String get askBoostConfirm =>
      'L’IA de ce téléphone n’est pas prête. Avec Cloud boost, l’IA cloud de Google peut résumer ces sources publiques pour vous. Vérifiez d’abord la question.';

  @override
  String get askReadSourcesInstead => 'Lire plutôt les sources';

  @override
  String get askNotCoveredHeading => 'Pas encore couvert';

  @override
  String get askNotCovered =>
      'Les sources fiables de femio ne répondent pas à cela, donc femio ne devine pas. Essayez d’autres mots, lisez les liens ci-dessous ou demandez à votre professionnel de santé.';

  @override
  String get askAiAnswerLabel =>
      'Réponse de l’IA, hors des sources fiables de femio';

  @override
  String get askAiAnswerOnPhone =>
      'Rédigée sur votre téléphone par Gemini Nano, à partir de connaissances générales';

  @override
  String get askAiAnswerCloud =>
      'Rédigée par l’IA cloud de Google (Cloud boost), à partir de connaissances générales';

  @override
  String get askAiAnswerDisclaimer =>
      'L’IA peut se tromper. Ceci n’est pas un avis médical ; parlez-en à votre professionnel de santé.';

  @override
  String get askNotCoveredBoost =>
      'Avec Cloud boost activé, l’IA de femio peut donner une réponse générale, clairement signalée comme ne venant pas des sources fiables de femio.';

  @override
  String get askGeneralConfirm =>
      'Les sources fiables de femio ne couvrent pas cette question. Avec Cloud boost, l’IA cloud de Google peut donner une réponse générale, signalée comme ne venant pas des sources de femio. Vérifiez d’abord la question.';

  @override
  String get askWillSendGeneral =>
      'Voici exactement la question qui sera envoyée :';

  @override
  String get askGeneralPrivacy =>
      'Seules cette question et la langue de la réponse sont envoyées. Rien de votre journal.';

  @override
  String get askGeneralSkip => 'Ne pas envoyer';

  @override
  String get askWriting => 'Rédaction de la réponse…';

  @override
  String get aiUseGeneral => 'Réponses au-delà des sources de femio';

  @override
  String get aiUseGeneralCloud =>
      'Réponses au-delà des sources de femio, avec Cloud boost';

  @override
  String get aiHelpsGeneral =>
      'Quand les sources fiables de femio ne couvrent pas votre question, l’IA de votre téléphone donne une courte réponse générale, signalée comme ne venant pas des sources de femio. Sans elle, femio indique que la question n’est pas couverte.';

  @override
  String get aiHelpsGeneralCloud =>
      'Pour les téléphones sans IA intégrée : une fois votre question approuvée, sans rien de personnel, l’IA de Google donne une courte réponse générale, signalée comme ne venant pas des sources de femio.';

  @override
  String askRegistryVersion(String version) {
    return 'Bibliothèque de sources fiables $version';
  }

  @override
  String get askAnswerOnPhone =>
      'Résumé sur votre téléphone par Gemini Nano, à partir des sources ci-dessous';

  @override
  String get askAnswerCloud =>
      'Résumé par l’IA cloud de Google (Cloud boost), à partir des sources ci-dessous';

  @override
  String get askVerbatimLabel => 'Mot pour mot, depuis des sources fiables';

  @override
  String get askEnglishNote =>
      'Ces sources sont en anglais. femio les montre mot pour mot pour que rien ne se perde à la traduction.';

  @override
  String get askReadMore => 'En savoir plus auprès d’organismes fiables';

  @override
  String askSourceCopied(String publisher, String date) {
    return '$publisher · copié le $date';
  }

  @override
  String askSourceReviewed(String publisher, String date) {
    return '$publisher · revu le $date';
  }

  @override
  String get visitButton => 'Résumé pour la consultation';

  @override
  String get visitTitle => 'Résumé pour la consultation';

  @override
  String get visitIntro =>
      'Une page à montrer à votre professionnel de santé, faite à partir de votre journal. Elle reste sur votre téléphone, sauf si vous la partagez ou la copiez.';

  @override
  String visitCycles(int count, int longest, int shortest) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycles notés : de $shortest à $longest jours',
      one: '1 cycle noté : $shortest jours',
      zero: 'Aucun cycle complet noté pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String visitLastPeriod(String date) {
    return 'Dernières règles commencées le $date';
  }

  @override
  String get visitIrregular => 'Cycles décrits comme irréguliers';

  @override
  String get visitTopTerms => 'Le plus noté ces 90 derniers jours';

  @override
  String visitDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get visitHeavyDays => 'Jours de flux abondant';

  @override
  String get visitOpkPositive => 'Tests d’ovulation positifs';

  @override
  String get visitTemperatureDays => 'Jours avec une température au réveil';

  @override
  String get visitTryingFor => 'Essai de grossesse';

  @override
  String get visitQuestionsTitle => 'Questions à poser';

  @override
  String get visitCopy => 'Copier en texte';

  @override
  String get visitCopied => 'Copié. Collez-le dans un message ou vos notes.';

  @override
  String get visitQ_cycleSpread =>
      'La durée de mes cycles varie. Faut-il s’y intéresser ?';

  @override
  String get visitQ_ttcTests =>
      'Vu le temps depuis lequel j’essaie, quels examens proposeriez-vous ?';

  @override
  String get visitQ_ovulation => 'Comment savoir si j’ovule ?';

  @override
  String get visitQ_folicAcid =>
      'Devrais-je prendre de l’acide folique maintenant ?';

  @override
  String get visitQ_painfulPeriods =>
      'Mes douleurs de règles gênent mes journées. Qu’est-ce qui peut aider ?';

  @override
  String get visitQ_heavyPeriods =>
      'Mes règles sont abondantes. Une prise de sang serait-elle utile ?';

  @override
  String get visitQ_moodCycle =>
      'Mon humeur change beaucoup autour des règles. Pouvons-nous en parler ?';

  @override
  String get visitQ_skinHair =>
      'J’ai des changements de peau ou de cheveux avec des cycles irréguliers. Faut-il les examiner ensemble ?';

  @override
  String get visitQ_tiredness =>
      'Je suis souvent fatiguée. Y a-t-il quelque chose à vérifier ?';

  @override
  String get visitQ_menopause =>
      'Mes symptômes pourraient-ils être liés à la périménopause, et quelles sont mes options ?';

  @override
  String get visitQ_pregnancyNext =>
      'À quoi dois-je faire attention avant notre prochain rendez-vous ?';

  @override
  String get visitQ_pregnancyMovements =>
      'Quand dois-je commencer à surveiller les mouvements du bébé ?';

  @override
  String get visitQ_anythingElse =>
      'Y a-t-il quelque chose dans mon journal que vous aimeriez regarder de plus près ?';

  @override
  String get assistantSettingsTitle => 'Assistant';

  @override
  String get assistantSettingsSub =>
      'IA sur votre téléphone, sources fiables et Cloud boost';

  @override
  String get assistantOnDeviceTitle => 'IA sur votre téléphone (Gemini Nano)';

  @override
  String get assistantOnDeviceAvailable =>
      'Prête. Elle lit vos notes sur le téléphone ; vos mots ne sont pas envoyés.';

  @override
  String get assistantOnDeviceDownloadable =>
      'Peut être téléchargée sur ce téléphone.';

  @override
  String get assistantOnDeviceDownloading => 'Téléchargement…';

  @override
  String get assistantOnDeviceUnavailable =>
      'Non disponible sur ce téléphone. Demander à femio répond toujours à partir de ses sources fiables, et Cloud boost peut les résumer pour les questions générales.';

  @override
  String get assistantDownload => 'Télécharger';

  @override
  String get assistantCloudTitle => 'Cloud boost';

  @override
  String get assistantCloudOff => 'Désactivé. Tout se fait sur ce téléphone.';

  @override
  String get assistantHowItWorks =>
      'Votre journal reste sur votre téléphone. Vos notes et votre journal sont lus par les vérifications intégrées de femio et, si votre téléphone l’a, par Gemini Nano sur le téléphone. Les règles de sécurité passent toujours en premier : un signe de danger ouvre la page d’aide, et femio ne conseille jamais sur la façon d’éviter une grossesse. Demander à femio répond à partir de sources de santé fiables intégrées à l’application et les montre avec chaque réponse ; quand elles ne couvrent pas une question, toute réponse de l’IA est signalée. Cloud boost reste désactivé sauf si vous l’acceptez ; alors seul ce que son écran énumère est envoyé à Google.';

  @override
  String get assistantCloudNotBuilt =>
      'Non disponible dans cette version de l’application.';

  @override
  String get aiChoicesTitle => 'IA et Cloud boost';

  @override
  String get aiChoicesSubOff =>
      'Désactivée. femio fonctionne uniquement avec ses propres règles.';

  @override
  String get aiChoicesSubPhone =>
      'Activée, sur ce téléphone uniquement. Vos mots et vos données ne sont pas envoyés.';

  @override
  String aiChoicesSubCloud(String purposes) {
    return 'Activée, avec Cloud boost pour : $purposes.';
  }

  @override
  String aiWizardStep(int n) {
    return 'Étape $n sur 3';
  }

  @override
  String get aiWizardChooseHeading => 'Comment femio doit-il utiliser l\'IA ?';

  @override
  String get aiModeOff => 'Sans IA';

  @override
  String get aiModeOffSub =>
      'femio fonctionne entièrement avec ses propres règles : prévisions, suivi, guides et réponses tirées mot pour mot de sources fiables.';

  @override
  String get aiModePhone => 'IA sur ce téléphone uniquement';

  @override
  String get aiModePhoneSub =>
      'Gemini Nano fonctionne dans votre téléphone. Rien de ce que vous écrivez ou notez n\'en sort. Les téléphones sans Gemini Nano fonctionnent aussi, sans IA.';

  @override
  String get aiModeCloud => 'IA sur ce téléphone, plus Cloud boost';

  @override
  String get aiModeCloudSub =>
      'Si votre téléphone n\'a pas Gemini Nano, l\'IA cloud de Google peut répondre à ce que vous choisissez et approuvez.';

  @override
  String get aiWizardReadHeading => 'Ce que cela signifie';

  @override
  String get aiWizardOffBody =>
      'femio cesse d\'utiliser l\'IA. Vos données, prévisions, rappels et guides restent tels quels. Rien n\'est envoyé nulle part.';

  @override
  String get aiWizardPhoneBody =>
      'Vos mots et vos données sont lus uniquement sur ce téléphone, par Gemini Nano si votre téléphone l\'a. Les règles de sécurité de femio passent toujours en premier : les signes d\'alerte et les numéros d\'aide n\'attendent jamais l\'IA. Les réponses sont des informations de bien-être avec leurs sources, à discuter avec votre professionnel de santé. L\'IA ne modifie jamais vos données sans votre confirmation.';

  @override
  String get aiWizardConfirmHeading => 'Confirmer';

  @override
  String get aiAckWellness =>
      'Je comprends que l’IA de femio donne des informations de bien-être issues de sources fiables ou, quand c’est signalé, de connaissances générales de l’IA ; ce n’est pas un avis médical, elle peut se tromper, et je dois parler de ma santé à un professionnel de santé.';

  @override
  String get aiAckNotice => 'J\'ai lu l\'avis de confidentialité de femio.';

  @override
  String get aiAckCloud =>
      'Je comprends ce que Cloud boost peut envoyer, qui le reçoit, et que je peux le désactiver à tout moment.';

  @override
  String get aiWizardOffConfirm =>
      'Rien à cocher : désactiver l\'IA se fait toujours en une étape. Votre choix est enregistré avec la date.';

  @override
  String get aiWizardLessConfirm =>
      'Rien à cocher : réduire l\'usage de l\'IA se fait toujours en une étape. Votre choix est enregistré avec la date.';

  @override
  String get aiWizardNext => 'Suivant';

  @override
  String get aiWizardBack => 'Retour';

  @override
  String get aiWizardSave => 'Confirmer mon choix';

  @override
  String get aiConfirmDialogTitle => 'Confirmer ce changement ?';

  @override
  String aiConfirmDialogBody(String mode, String purposes) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'off': 'femio cessera d\'utiliser l\'IA.',
      'phone': 'femio utilisera l\'IA sur ce téléphone uniquement. Rien ne sera envoyé.',
      'other':
          'femio utilisera l\'IA sur ce téléphone, et Cloud boost pour : $purposes.',
    });
    return '$_temp0 Un reçu daté de ce choix est conservé dans vos données.';
  }

  @override
  String get aiConfirmDialogYes => 'Confirmer';

  @override
  String get aiConfirmDialogNo => 'Annuler';

  @override
  String get aiChoiceSaved =>
      'Enregistré. Un reçu daté se trouve dans Mes choix d\'IA.';

  @override
  String get aiRecordTitle => 'Mes choix d\'IA';

  @override
  String get aiRecordSub => 'Chacun de vos choix, avec sa date';

  @override
  String get aiRecordIntro =>
      'Chaque fois que vous modifiez l\'IA ou Cloud boost de femio, femio garde ici un reçu : ce que vous avez choisi, les phrases cochées, quand, ainsi que la version et la langue du texte lu. Les reçus restent sur ce téléphone et voyagent dans votre sauvegarde chiffrée. Chacun porte un code de contrôle qui révèle une modification accidentelle.';

  @override
  String get aiRecordIntact =>
      'Sceaux vérifiés : chaque reçu correspond au sceau écrit avec lui.';

  @override
  String get aiRecordBroken =>
      'Un reçu ne correspond pas à son sceau : cette copie a été abîmée ou modifiée après son enregistrement.';

  @override
  String get aiRecordEmpty => 'Aucun choix enregistré pour l\'instant.';

  @override
  String aiRecordAi(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'on': 'activée',
      'off': 'désactivée',
      'other': 'non enregistrée',
    });
    return 'IA sur ce téléphone : $_temp0';
  }

  @override
  String aiRecordCloud(String purposes) {
    return 'Cloud boost : $purposes';
  }

  @override
  String get aiRecordCloudOff => 'Désactivé';

  @override
  String aiRecordAcks(String statements) {
    return 'Cochées : $statements';
  }

  @override
  String get aiAckShortWellness => 'informations de bien-être uniquement';

  @override
  String get aiAckShortNotice => 'avis de confidentialité lu';

  @override
  String get aiAckShortCloud => 'Cloud boost compris';

  @override
  String aiRecordMeta(int version, String lang, String seal) {
    return 'Version du texte $version · affiché en $lang · sceau $seal';
  }

  @override
  String get aiRecordShare => 'Partager une copie';

  @override
  String get aiRecordShareSubject => 'Mes choix d\'IA femio';

  @override
  String get cloudCheckButton => 'Vérifier Cloud boost';

  @override
  String get cloudCheckNote =>
      'Teste la connexion à l\'IA cloud de Google avec une phrase de test fixe. Rien vous concernant n\'est envoyé.';

  @override
  String get cloudCheckRunning => 'Vérification…';

  @override
  String cloudCheckOk(String seconds) {
    return 'Cloud boost fonctionne : l\'IA cloud de Google a répondu en $seconds s.';
  }

  @override
  String cloudCheckFailed(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'app_check': 'Cloud boost n\'a pas pu vérifier cette copie de femio, il n\'est donc pas disponible pour le moment. Tout le reste de femio fonctionne normalement.',
      'service_disabled':
          'Cloud boost est temporairement indisponible. Réessayez plus tard.',
      'quota':
          'Cloud boost est très sollicité en ce moment. Réessayez plus tard.',
      'location': 'Cloud boost n\'est pas encore proposé dans votre pays.',
      'network': 'Pas de connexion internet. Connectez-vous et réessayez.',
      'timeout':
          'L\'IA cloud de Google a mis trop de temps à répondre. Réessayez.',
      'not_configured':
          'Cloud boost n\'est pas disponible dans cette version de femio.',
      'api_key':
          'Cloud boost n\'est pas disponible dans cette version de femio.',
      'permission':
          'Cloud boost n\'est pas disponible dans cette version de femio.',
      'other': 'Cloud boost n\'a pas répondu. Réessayez plus tard.',
    });
    return '$_temp0';
  }

  @override
  String cloudCheckCode(String code) {
    return 'Code d\'assistance : $code';
  }

  @override
  String cloudCheckDetail(String detail) {
    return 'Détails techniques : $detail';
  }

  @override
  String get boostPurposeRecords =>
      'Lecture des comptes rendus et notes que vous approuvez';

  @override
  String get boostAgreeRecords =>
      'J’accepte que, quand l’IA de ce téléphone n’est pas prête, femio envoie un compte rendu, mes mots après un rendez-vous ou une note « Dites-le » à l’IA cloud de Google pour en faire un brouillon que je vérifie. femio me montre exactement ce qui sera envoyé à chaque fois et ne l’envoie que lorsque j’appuie sur Envoyer.';

  @override
  String get cloudReadTitle => 'Envoyer ceci à l’IA cloud de Google ?';

  @override
  String get cloudReadWhy =>
      'L’IA de ce téléphone n’est pas prête. L’IA cloud de Google le lit et femio vous montre un brouillon à vérifier. Rien n’est ajouté à votre dossier avant que vous l’enregistriez.';

  @override
  String cloudReadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images de pages du document choisi',
      one: '1 image de page du document choisi',
    );
    return '$_temp0';
  }

  @override
  String get cloudReadWordsLabel => 'Exactement ce qui sera envoyé :';

  @override
  String get cloudReadWho =>
      'Envoyé via Firebase AI Logic (API Gemini Developer payante de Google). Selon les conditions payantes de Google, ce qui est envoyé ne sert pas à améliorer ses produits ; Google l’enregistre pendant une durée limitée pour détecter les abus et enregistre des détails techniques d’utilisation pour faire fonctionner le service. femio n’a pas de serveur et n’en garde rien.';

  @override
  String get cloudReadSend => 'Envoyer';

  @override
  String get cloudReadNotNow => 'Pas maintenant';

  @override
  String get cloudReadOfferTitle => 'Utiliser plutôt l’IA cloud de Google ?';

  @override
  String get cloudReadOfferBody =>
      'L’IA de ce téléphone (Gemini Nano) n’est pas prête. Activez la lecture dans le cloud dans Cloud boost et l’IA cloud de Google pourra le lire pour vous. Vous verrez exactement ce qui serait envoyé à chaque fois, et rien ne part avant que vous appuyiez sur Envoyer.';

  @override
  String get cloudReadTurnOn => 'Activer la lecture dans le cloud';

  @override
  String get cloudReadButton => 'Le faire lire par l’IA cloud de Google';

  @override
  String get cloudReadDone =>
      'Lu par l’IA cloud de Google après votre accord. Rien n’est enregistré avant que vous appuyiez sur Enregistrer.';

  @override
  String get scanCloudDeclined =>
      'Rien n’a été envoyé. Le document est enregistré dans Mes documents, et vous pouvez ajouter les résultats vous-même.';

  @override
  String get scanCloudFailed =>
      'L’IA cloud de Google n’a pas pu lire ce document cette fois. Il est enregistré dans Mes documents, et vous pouvez ajouter les résultats vous-même.';

  @override
  String get scanCloudNote =>
      'Lu par l’IA cloud de Google après votre accord. Le document lui-même reste enregistré sur votre téléphone.';

  @override
  String get aiUseScanCloud => 'Lire un compte rendu avec Cloud boost';

  @override
  String get aiUseAfterVisitCloud => 'Après un rendez-vous avec Cloud boost';

  @override
  String get aiUseSayItCloud => 'Dites-le avec Cloud boost';

  @override
  String get aiHelpsScanCloud =>
      'Pour les téléphones sans IA intégrée : après votre accord sur les pages dans un aperçu, l’IA cloud de Google lit le compte rendu en résultats et médicaments que vous vérifiez.';

  @override
  String get aiHelpsAfterVisitCloud =>
      'Pour les téléphones sans IA intégrée : après votre accord sur vos mots dans un aperçu, l’IA cloud de Google en fait un brouillon de médicaments, résultats et prochain rendez-vous que vous vérifiez.';

  @override
  String get aiHelpsSayItCloud =>
      'Pour les téléphones sans IA intégrée : après votre accord sur votre note dans un aperçu, l’IA cloud de Google ajoute les éléments que les règles de femio ont manqués, à cocher.';

  @override
  String get boostTitle => 'Cloud boost';

  @override
  String get boostIntro =>
      'Certains téléphones n’ont pas d’IA intégrée. Sur ces téléphones, Cloud boost permet à l’IA cloud de Google de résumer des sources fiables pour une question que vous approuvez (ou de donner une réponse générale signalée quand elles ne la couvrent pas), d’ordonner vos conseils, ou de lire un compte rendu ou vos notes en un brouillon que vous vérifiez. Chacun est facultatif et reste désactivé tant que vous n’acceptez pas ci-dessous. Tout le reste de femio fonctionne sans.';

  @override
  String get boostSendsHeading => 'Ce qui peut être envoyé';

  @override
  String get boostStageLabel => 'Étape de vie';

  @override
  String boostStage(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'period': 'Suivi des règles',
      'ttc': 'Essai de conception',
      'pregnant': 'Enceinte',
      'postpartum': 'Après l’accouchement',
      'menopause': 'Ménopause',
      'other': 'Non défini',
    });
    return '$_temp0';
  }

  @override
  String get boostRegularityLabel => 'Régularité du cycle';

  @override
  String boostRegularity(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'regular': 'Régulier',
      'variable': 'Variable',
      'unknown': 'Pas encore connu',
      'notApplicable': 'Non suivi pour l’instant',
      'other': 'Pas encore connu',
    });
    return '$_temp0';
  }

  @override
  String get boostCategoriesLabel => 'Types de symptômes notés le mois dernier';

  @override
  String boostCategory(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'pain': 'Douleur',
      'mood': 'Humeur',
      'digestion': 'Digestion',
      'sleepAndEnergy': 'Sommeil et énergie',
      'skinAndHair': 'Peau et cheveux',
      'hotFlashes': 'Bouffées de chaleur',
      'bladder': 'Vessie',
      'other': 'Autre',
    });
    return '$_temp0';
  }

  @override
  String get boostNone => 'Aucun';

  @override
  String get boostStreakLabel => 'Suivi continu';

  @override
  String boostStreak(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'none': 'Aucun',
      'underAWeek': 'Moins d’une semaine',
      'weeks': 'Quelques semaines',
      'overAMonth': 'Plus d’un mois',
      'other': 'Aucun',
    });
    return '$_temp0';
  }

  @override
  String get boostNeverHeading => 'Ce qui n’est jamais envoyé';

  @override
  String get boostNever =>
      'Rien d’autre de votre dossier : ni votre journal, ni vos notes, dates, durées de cycle, médicaments, résultats d’analyses, rendez-vous, documents, photos ou année de naissance, sauf si vous acceptez la lecture dans le cloud et approuvez cet élément dans un aperçu. Jamais vos contacts ni votre identifiant publicitaire.';

  @override
  String get boostTurnOff => 'Désactiver Cloud boost';

  @override
  String get boostNotNow => 'Pas maintenant';

  @override
  String get boostAgreeQuestions =>
      'J’accepte que femio envoie une question générale que j’approuve, une à la fois, avec les sources publiques trouvées (s’il y en a) et la langue de la réponse, pour que l’IA cloud de Google y réponde : à partir de ces sources ou, quand les sources de femio ne la couvrent pas, à partir de connaissances générales, signalées comme telles. femio retire d’abord les nombres, les adresses e-mail et les liens, et je vois et peux modifier le texte exact avant tout envoi.';

  @override
  String get boostAgreeTips =>
      'J’accepte que femio envoie ces quatre informations générales sur moi (mon étape de vie, la régularité de mon cycle, les types de symptômes que je note et la fréquence à laquelle je note), exactement comme affichées, pour que l’IA cloud de Google ordonne mes conseils. Cela se fait en arrière-plan tant que Cloud boost est activé.';

  @override
  String get boostPurposeQuestions => 'Questions générales';

  @override
  String get boostPurposeTips =>
      'Conseils selon votre étape de vie et votre cycle';

  @override
  String get boostWhoHeading => 'Qui les reçoit, et où';

  @override
  String get boostWho =>
      'Google les traite pour femio via Firebase AI Logic (la Gemini Developer API, offre payante). Google peut les traiter aux États-Unis ou dans d’autres pays où il a des serveurs, selon ses conditions de traitement des données. femio (KM Digital Labs, Le Caire, Égypte) décide de ce qui est envoyé et en est responsable.';

  @override
  String get boostKeptHeading => 'Durée de conservation';

  @override
  String get boostKept =>
      'femio n’a pas de serveur et n’en garde rien. femio utilise l’API Gemini payante de Google ; selon les conditions de Google pour l’usage payant, Google ne se sert pas de ce qui est envoyé pour améliorer ses produits. Google l’enregistre pendant une durée limitée, uniquement pour détecter et prévenir les abus et pour ses obligations légales, et des personnes chez Google peuvent examiner un contenu que ses systèmes signalent comme abusif. Pour faire fonctionner le service, Google enregistre aussi des détails techniques d’utilisation, comme la taille de la demande, les erreurs et des identifiants de l’appareil ou de l’application.';

  @override
  String get boostAlsoSeen =>
      'Comme pour toute connexion à Internet, Google voit aussi l’adresse Internet de votre téléphone, et une vérification de Google Play confirmant que la demande vient de la vraie application femio.';

  @override
  String get boostChoiceHeading => 'Votre choix';

  @override
  String get boostChoice =>
      'Accepter est facultatif, et vous pouvez accepter un usage sans l’autre. Vous pouvez désactiver Cloud boost à tout moment, ici ou dans Réglages › Assistant, aussi facilement que vous l’avez activé. Chaque téléphone redemande : une sauvegarde restaurée ne transporte pas votre accord.';

  @override
  String get boostReadNotice => 'Lire l’avis de confidentialité';

  @override
  String get boostExplicit =>
      'Ces informations et questions concernent votre santé. En cochant une case et en appuyant sur Confirmer mon choix, vous donnez votre consentement explicite à cet usage seulement. femio garde sur ce téléphone une trace datée et scellée de votre choix, que vous pouvez voir dans Mes choix d\'IA.';

  @override
  String get boostAgree => 'J’accepte';

  @override
  String get boostReceiptHeading => 'Votre accord';

  @override
  String boostReceipt(String date, String purposes) {
    return 'Vous avez accepté le $date : $purposes.';
  }

  @override
  String get boostWithdrawEffect =>
      'La désactiver arrête tout nouvel envoi. Cela ne peut pas rappeler ce qui a déjà été envoyé.';

  @override
  String get tip_trackDatesHelps =>
      'Noter les dates de vos règles dans l\'application vous aide à voir votre propre rythme et donne des repères clairs à un professionnel de santé.';

  @override
  String get tip_periodLongerThanSeven =>
      'Des règles qui durent plus de 7 jours méritent d\'être signalées à un professionnel de santé.';

  @override
  String get tip_bleedingBetweenPeriods =>
      'Les saignements entre les règles méritent d\'être signalés à un professionnel de santé, afin d\'en chercher la cause.';

  @override
  String get tip_irregularCheckIn =>
      'Les cycles de moins de 21 jours ou de plus de 35 jours sont dits irréguliers. Parlez-en à un professionnel de santé, qui pourra examiner vos dates avec vous.';

  @override
  String get tip_stoppedThreeMonths =>
      'Des règles qui s\'arrêtent plus de trois mois sans raison claire méritent l\'avis d\'un professionnel de santé, quel que soit votre âge.';

  @override
  String get tip_irregularWithOtherSigns =>
      'Des règles irrégulières associées à d\'autres changements, comme une prise de poids, une pilosité accrue du visage, ou une peau sèche ou grasse, méritent d\'être signalées à un professionnel de santé.';

  @override
  String get tip_periodPainSeeClinician =>
      'Des douleurs de règles qui vous empêchent de faire vos activités habituelles sont une raison de consulter un professionnel de santé.';

  @override
  String get tip_severePainUrgent =>
      'Si la douleur pelvienne ou des règles est forte ou pire que d\'habitude et que les antalgiques n\'ont pas aidé, demandez un avis médical urgent.';

  @override
  String get tip_symptomDiaryBeforeVisit =>
      'Avant une consultation pour des problèmes de règles, un journal de vos symptômes sur tout le cycle donne à un professionnel de santé une image détaillée de ce qui se passe et quand.';

  @override
  String get tip_heavyOrTired =>
      'Des règles qui vous empêchent de mener vos activités, ou vous laissent souvent fatiguée ou essoufflée, peuvent être le signe de règles abondantes. Un professionnel de santé peut vous aider.';

  @override
  String get tip_pmsDiary =>
      'Tenir un journal de vos symptômes pendant au moins deux cycles aide un professionnel de santé à voir s\'ils suivent vos règles.';

  @override
  String get tip_headachesAroundPeriod =>
      'Les migraines qui reviennent régulièrement avant ou pendant vos règles méritent d\'être signalées à un professionnel de santé. Un journal à côté de vos dates de règles aide.';

  @override
  String get tip_urineInfectionSeeClinician =>
      'Si vous pensez avoir une infection urinaire, il est important de consulter un professionnel de santé. Un test d\'urine peut le confirmer.';

  @override
  String get tip_leakingUrineTellClinician =>
      'Si vous avez des fuites urinaires, il vaut la peine d\'en parler à un professionnel de santé, quel qu\'en soit le type ou la cause.';

  @override
  String get tip_cervicalScreeningTip =>
      'L’OMS recommande un dépistage du col de l’utérus tous les 5 à 10 ans à partir de 30 ans ; les programmes varient selon les pays. Demandez à votre cabinet si c’est le moment pour vous.';

  @override
  String get tip_ttcOneYear =>
      'Si cela fait un an que vous essayez sans grossesse, il est conseillé de consulter un professionnel de santé pour vérifier les causes fréquentes.';

  @override
  String get tip_ttcAgeSixMonths =>
      'À partir de 35 ans, il est conseillé de consulter un professionnel de santé après six mois d\'essais, et non douze.';

  @override
  String get tip_ttcIrregularNoWait =>
      'Avec des règles irrégulières ou absentes, il vaut la peine d\'en parler à un professionnel de santé sans attendre une année entière.';

  @override
  String get tip_regularSexTakesTime =>
      'La plupart des couples dont la femme a moins de 40 ans conçoivent en moins d\'un an avec des rapports réguliers tous les 2 à 3 jours. Cela peut prendre du temps.';

  @override
  String get tip_testingTooEarly =>
      'Un test très précoce peut donner un faux négatif. Suivez les instructions du test.';

  @override
  String get tip_folicAcidBeforePregnancy =>
      'L\'acide folique, une vitamine B, est recommandé au moins un mois avant la grossesse. Demandez à un professionnel de santé comment en avoir assez.';

  @override
  String get tip_talkBeforeTrying =>
      'Il est conseillé d\'en parler à un professionnel de santé avant d\'essayer de concevoir. Il peut vous aider à préparer votre corps.';

  @override
  String get tip_tryingIsStressful =>
      'Essayer de concevoir peut être source de stress. Un accompagnement psychologique et des groupes de soutien peuvent aider ; demandez à un professionnel de santé.';

  @override
  String get tip_movementsChangeCallNow =>
      'Si votre bébé bouge moins que d\'habitude ou si son rythme habituel change, appelez tout de suite votre sage-femme ou la maternité, même au milieu de la nuit.';

  @override
  String get tip_firstMovementsBy24 =>
      'Vous devriez commencer à sentir bouger votre bébé entre 16 et 24 semaines. Si vous n\'avez rien senti à 24 semaines, prévenez votre sage-femme.';

  @override
  String get tip_preeclampsiaSigns =>
      'Un mal de tête sévère que les antalgiques ne soulagent pas, des troubles de la vue, une douleur sous les côtes ou un gonflement soudain doivent être vérifiés tout de suite. Appelez la maternité.';

  @override
  String get tip_antenatalChecksMatter =>
      'Les contrôles de tension et d\'urine lors des visites prénatales repèrent des changements que vous ne sentez pas : essayez de ne manquer aucun rendez-vous.';

  @override
  String get tip_screeningVersusDiagnostic =>
      'Deux types de tests sont proposés à toutes les femmes enceintes : des tests de dépistage, qui donnent une probabilité, et des tests de suivi, qui donnent une réponse plus nette. Demandez lesquels vous conviennent.';

  @override
  String get tip_glucoseScreening =>
      'Toutes les femmes enceintes devraient être dépistées pour le diabète gestationnel. Demandez à votre sage-femme ou médecin quand le vôtre est prévu.';

  @override
  String get tip_rhBloodGroup =>
      'Une simple prise de sang indique votre groupe sanguin et votre statut Rhésus, en général à la première visite prénatale. Demandez le vôtre et s\'il compte pour vos soins.';

  @override
  String get tip_mainScanBetween18And21 =>
      'Une échographie détaillée est généralement faite entre 18 et 21 semaines. Elle vérifie la croissance du bébé et recherche certaines anomalies.';

  @override
  String get tip_severeSicknessTellEarly =>
      'Si vous vomissez souvent et ne gardez pas la nourriture, prévenez votre sage-femme ou votre médecin dès que possible, pour qu’ils vous aident à garder les liquides.';

  @override
  String get tip_itchTellMidwife =>
      'Les démangeaisons sont fréquentes pendant la grossesse, mais elles peuvent être le premier signe d’une affection du foie appelée cholestase gravidique. Signalez-les à votre sage-femme ou à votre médecin pour les faire vérifier.';

  @override
  String get tip_pretermLabourSigns =>
      'Les signes d\'un travail prématuré comprennent des contractions toutes les 10 minutes ou plus rapprochées, une perte de liquide ou des saignements, une pression pelvienne et un mal de dos bas et sourd. Contactez votre sage-femme, votre médecin ou la maternité.';

  @override
  String get tip_tirednessInPregnancy =>
      'La fatigue pendant la grossesse a de nombreuses causes, dont l’anémie. Signalez une fatigue persistante à votre sage-femme ou à votre médecin.';

  @override
  String get tip_lowMoodPerinatal =>
      'Se sentir déprimée est fréquent pendant la grossesse et après la naissance, et du soutien existe. Parlez-en à votre sage-femme ou à votre médecin, même si vous n\'avez que quelques signes.';

  @override
  String get tip_anxietyInPregnancy =>
      'L\'anxiété pendant la grossesse peut souvent être soulagée par une thérapie par la parole. Dites à votre sage-femme ou médecin ce que vous ressentez vraiment.';

  @override
  String get tip_warningSignsPregnancyAndYear =>
      'Certains signes d\'alerte exigent des soins immédiats, pendant la grossesse et un an après la naissance : mal de tête persistant, troubles de la vue, fièvre, difficulté à respirer ou douleur abdominale sévère.';

  @override
  String get tip_postnatalCheckSixToEight =>
      'Un bilan postnatal environ 6 à 8 semaines après la naissance vérifie que vous allez bien et récupérez bien. Notez vos questions pour les emporter.';

  @override
  String get tip_painfulFeedsGetHelp =>
      'Si vous repoussez les tétées parce que l\'allaitement fait mal, demandez l\'aide d\'une consultante en lactation.';

  @override
  String get tip_tirednessAfterBirthThyroid =>
      'La fatigue après la naissance a de nombreuses causes. L\'inflammation de la thyroïde touche environ 1 femme sur 20 la première année ; signalez une fatigue persistante à un professionnel de santé.';

  @override
  String get tip_bleedingUpToSixWeeks =>
      'Des pertes ou des saignements comme des règles, par intermittence, peuvent durer jusqu\'à six semaines après la naissance. Parlez-en à un professionnel de santé si vous êtes inquiète.';

  @override
  String get tip_babyBluesPassing =>
      'Se sentir abattue, anxieuse ou irritable quelques jours après la naissance est très fréquent et passe en général en 2 semaines. Si cela dure plus longtemps, parlez-en à un professionnel de santé.';

  @override
  String get tip_periodChangesFirstSign =>
      'Un changement des règles est en général l\'un des premiers signes de la périménopause. Elles peuvent venir plus ou moins souvent, être plus abondantes ou plus légères.';

  @override
  String get tip_twelveMonthsMeansMenopause =>
      'La ménopause correspond à 12 mois sans règles. Dans les années qui précèdent, les cycles varient souvent, avec des intervalles plus longs ou plus courts.';

  @override
  String get tip_bleedingAfterMenopause =>
      'Un saignement après la ménopause, c\'est-à-dire après 12 mois sans règles, est important à signaler à un professionnel de santé afin d\'en trouver la cause.';

  @override
  String get tip_hotFlushesTalkOptions =>
      'Si les changements de mode de vie ne suffisent pas pour les bouffées de chaleur, contactez un professionnel de santé. Il discutera de vos symptômes, de vos antécédents et de vos préférences.';

  @override
  String get tip_boneStrengthMenopause =>
      'La perte de densité osseuse est plus probable autour de la ménopause. Interrogez un professionnel de santé sur la santé des os et ce qui vous convient.';

  @override
  String get tip_drynessManyTreatments =>
      'Il existe de nombreux traitements contre la sécheresse vaginale. Il vaut la peine de demander à un professionnel de santé ce qui peut vous convenir.';

  @override
  String get tip_heartbeatAroundMenopause =>
      'Un cœur qui bat plus vite ou plus fort peut faire partie de la périménopause et de la ménopause. Notez quand cela arrive et parlez-en à un professionnel de santé.';

  @override
  String get tip_lowMoodMenopause =>
      'La baisse de moral et l\'anxiété peuvent faire partie de la transition vers la ménopause. Si elles sont difficiles à gérer, parlez-en à un professionnel de santé.';

  @override
  String get visitQ_periodsStoppedChecks =>
      'Mes règles sont devenues très espacées ou se sont arrêtées. Quels examens pourraient en trouver la raison ?';

  @override
  String get visitQ_irregularCauses =>
      'Qu\'est-ce qui pourrait expliquer mes cycles irréguliers, et des examens ou une échographie seraient-ils utiles ?';

  @override
  String get visitQ_irregularAcneChecks =>
      'J\'ai des règles irrégulières et de l\'acné. Quels examens pourraient en chercher la cause ?';

  @override
  String get visitQ_painCauseChecks =>
      'Mes douleurs de règles perturbent sans cesse mes journées. Quels examens pourraient en trouver la raison ?';

  @override
  String get visitQ_heavyAndTiredBloodTest =>
      'Mes règles sont peut-être abondantes et je suis souvent fatiguée. Dois-je faire des analyses de sang, par exemple pour le fer ?';

  @override
  String get visitQ_diaryReviewCycle =>
      'Pouvons-nous parcourir mon journal de symptômes pour voir s\'ils suivent mon cycle ?';

  @override
  String get visitQ_headacheDiaryReview =>
      'Mes migraines reviennent souvent autour de mes règles. Pouvons-nous regarder mon journal ensemble ?';

  @override
  String get visitQ_cervicalScreeningDue =>
      'Suis-je à jour pour le dépistage du col de l\'utérus, et quel test utilise votre clinique ?';

  @override
  String get visitQ_checksForCouple =>
      'Quels examens de fertilité me conseillez-vous, et pour un partenaire si j\'en ai un ?';

  @override
  String get visitQ_ttcOverThirtyFiveSooner =>
      'J’ai 35 ans ou plus et j’essaie de concevoir depuis environ six mois ou plus. Dois-je commencer les examens de fertilité maintenant ?';

  @override
  String get visitQ_irregularTryingNow =>
      'Mes cycles sont irréguliers et j’essaie de concevoir. Devrions-nous parler d’aide dès maintenant plutôt que d’attendre un an ?';

  @override
  String get visitQ_preconceptionReview =>
      'Nous prévoyons une grossesse. Y a-t-il quelque chose à revoir d\'abord dans ma santé ou mes médicaments ?';

  @override
  String get visitQ_ttcSupportOptions =>
      'Essayer de concevoir me pèse. Où puis-je trouver un accompagnement psychologique ou du soutien ?';

  @override
  String get visitQ_pregnancyTestsOffered =>
      'Quels tests de dépistage et de suivi me sont proposés pendant ma grossesse, et que m’apprend chacun ?';

  @override
  String get visitQ_glucoseTestWhen =>
      'Quand serai-je testée pour le diabète gestationnel, et cela pourrait-il être plus tôt pour moi ?';

  @override
  String get visitQ_movementsCallWho =>
      'Qui dois-je appeler si les mouvements de mon bébé changent, y compris la nuit ?';

  @override
  String get visitQ_sameDayWarningSigns =>
      'Quels signes doivent me faire appeler la maternité le jour même ?';

  @override
  String get visitQ_rhFactorChecked =>
      'Mon groupe sanguin et mon facteur Rhésus ont-ils été vérifiés, et cela change-t-il quelque chose à mes soins ?';

  @override
  String get visitQ_pregnancyLowMoodSupport =>
      'Je me sens déprimée ou très inquiète depuis un moment. Quel soutien existe ?';

  @override
  String get visitQ_severeSicknessHelp =>
      'Mes nausées et vomissements m\'empêchent de garder aliments et boissons. Quelle aide existe ?';

  @override
  String get visitQ_itchBloodTests =>
      'J\'ai des démangeaisons pendant ma grossesse. Dois-je faire des analyses de sang pour vérifier mon foie ?';

  @override
  String get visitQ_pretermSignsPlan =>
      'Quels signes de travail prématuré doivent me faire appeler ou venir, et où aller en dehors des heures d\'ouverture ?';

  @override
  String get visitQ_postnatalCheckTalk =>
      'Pouvons-nous faire le point sur ma récupération, y compris saignements, douleurs, moral et changements de vessie ?';

  @override
  String get visitQ_postnatalMoodHelp =>
      'Je me sens déprimée ou anxieuse depuis la naissance. Quelle aide existe ?';

  @override
  String get visitQ_latchCheck =>
      'Les tétées font mal. Quelqu\'un pourrait-il observer une tétée et vérifier la prise du sein ?';

  @override
  String get visitQ_warningSignsYearAfter =>
      'Quels symptômes, dans l\'année suivant la naissance, doivent me faire consulter tout de suite ?';

  @override
  String get visitQ_thyroidAfterBirth =>
      'Je suis très fatiguée depuis la naissance. Ma thyroïde devrait-elle être vérifiée par une prise de sang ?';

  @override
  String get visitQ_urineLeaksHelp =>
      'J\'ai des fuites urinaires. Qu\'est-ce qui peut aider, et des exercices du plancher pelvien me conviendraient-ils ?';

  @override
  String get visitQ_hotFlushOptions =>
      'Les bouffées de chaleur ou sueurs nocturnes perturbent mes journées. De quelles options pourrions-nous parler ?';

  @override
  String get visitQ_changedBleedingChecks =>
      'Mon schéma de saignements a changé. Quels examens valent la peine d\'être faits ?';

  @override
  String get visitQ_bleedingAfterMenopauseChecks =>
      'J\'ai eu des saignements ou des pertes à ce stade. De quels examens ai-je besoin, et dans quel délai ?';

  @override
  String get visitQ_boneAndHeartHealth =>
      'Que puis-je faire pour protéger la santé de mes os et de mon cœur à ce stade ?';

  @override
  String get visitQ_drynessWhatHelps =>
      'J\'ai une sécheresse ou une gêne vaginale. Qu\'est-ce qui peut aider, et que faut-il vérifier ?';

  @override
  String get visitQ_urineTestAgain =>
      'Mes symptômes urinaires reviennent sans cesse. Dois-je faire un test d\'urine, et comment en trouver la cause ?';

  @override
  String get visitQ_thyroidCheckIrregular =>
      'Mes règles sont irrégulières et mes cheveux s\'éclaircissent. Ma thyroïde devrait-elle être vérifiée par une prise de sang ?';

  @override
  String get tipsTitle => 'Pour vous';

  @override
  String tipsSource(String publisher) {
    return 'Source : $publisher';
  }

  @override
  String get tipsChosenOnPhone =>
      'Choisis sur votre téléphone à partir de votre journal. Chaque conseil est une phrase relue, avec sa source.';

  @override
  String get tipsOrderedCloud =>
      'Mis en ordre avec Cloud boost, à partir d’informations générales seulement.';

  @override
  String get legendPossible => 'Règles possibles (confiance faible)';

  @override
  String get confidenceLowShort => 'Confiance faible';

  @override
  String get upcomingPeriodsTitle => 'Prochaines règles';

  @override
  String get upcomingPeriodsWider =>
      'Chaque période suivante a une fourchette plus large : plus c\'est loin, moins c\'est sûr.';

  @override
  String get upcomingPeriodsOnlyNext =>
      'Seules les prochaines règles sont affichées : vos cycles notés varient trop, ou sont encore trop peu nombreux, pour aller plus loin.';

  @override
  String get todayUrgentBody =>
      'Si quelque chose vous semble grave ou soudain, consultez maintenant. Les numéros d\'urgence de votre pays sont à portée d\'un geste.';

  @override
  String get toolsTitle => 'Calculateurs';

  @override
  String get toolsSub =>
      'Ces calculateurs donnent des estimations générales pour vous informer et planifier, pas un avis médical. Parlez de votre santé avec votre clinicienne.';

  @override
  String get toolDueTitle => 'Calculateur de date d\'accouchement';

  @override
  String get toolDueDesc =>
      'D\'après vos dernières règles, la conception, un transfert de FIV ou une échographie.';

  @override
  String get toolCalTitle => 'Calendrier de grossesse';

  @override
  String get toolCalDesc =>
      'Les dates de chaque semaine de grossesse, avec le guide de la semaine.';

  @override
  String get toolGainTitle => 'Prise de poids pendant la grossesse';

  @override
  String get toolGainDesc =>
      'La fourchette de référence selon votre IMC avant la grossesse.';

  @override
  String get toolDueMethodLabel => 'D\'où vient votre date ?';

  @override
  String get toolDueMethodLmp => 'Dernières règles';

  @override
  String get toolDueMethodConception => 'Conception';

  @override
  String get toolDueMethodTransfer => 'Transfert FIV';

  @override
  String get toolDueMethodScan => 'Échographie de datation';

  @override
  String get toolEmbryoLabel => 'Âge de l\'embryon au transfert';

  @override
  String get toolEmbryo3 => 'Jour 3';

  @override
  String get toolEmbryo5 => 'Jour 5';

  @override
  String get toolPromptLmp => 'Touchez le premier jour de vos dernières règles';

  @override
  String get toolPromptConception => 'Touchez le jour de la conception';

  @override
  String get toolPromptTransfer => 'Touchez le jour du transfert d\'embryon';

  @override
  String get toolPromptScan => 'Touchez le jour de votre échographie';

  @override
  String get toolCycleLabel => 'Durée du cycle';

  @override
  String toolDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get toolScanWeeksLabel => 'Semaines sur le compte rendu';

  @override
  String get toolScanDaysLabel => 'Jours en plus sur le compte rendu';

  @override
  String toolWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$_temp0';
  }

  @override
  String toolTermWindow(String start, String end) {
    return 'La plupart des bébés arrivent entre le $start et le $end.';
  }

  @override
  String get toolScanNote =>
      'Le calcul reprend les semaines et les jours de votre compte rendu tels quels. Si votre soignant vous a donné une date prévue, suivez la sienne.';

  @override
  String get toolEstimateNote =>
      'Ces dates sont des estimations fondées sur la date saisie. Chaque corps est différent.';

  @override
  String get toolClinicianAdjust =>
      'Votre professionnel de santé pourra ajuster la date après une échographie.';

  @override
  String get toolCalMethodLabel => 'Quelle date connaissez-vous ?';

  @override
  String get toolCalMethodEdd => 'Date prévue';

  @override
  String get toolCalMethodLmp => 'Dernières règles';

  @override
  String get toolCalPromptEdd => 'Touchez votre date prévue';

  @override
  String get toolCalEyebrow => 'Votre grossesse, semaine par semaine';

  @override
  String toolCalTrimesterLine(String second, String third) {
    return 'Deuxième trimestre à partir du $second ; troisième trimestre à partir du $third.';
  }

  @override
  String toolCalWeek(String week) {
    return 'Semaine $week';
  }

  @override
  String get toolCalCurrent => 'Cette semaine';

  @override
  String toolCalReadGuide(String week) {
    return 'Lire le guide de la semaine $week';
  }

  @override
  String get toolGainIntro =>
      'Saisissez votre poids avant la grossesse et votre taille pour voir la fourchette de référence de prise de poids totale pendant la grossesse, selon l\'Institute of Medicine (2009). Rien n\'est enregistré.';

  @override
  String get toolGainWeight => 'Poids avant la grossesse (kg)';

  @override
  String get toolGainHeight => 'Taille (cm)';

  @override
  String get toolGainBabiesLabel => 'Combien de bébés ?';

  @override
  String get toolGainBabiesOne => 'Un';

  @override
  String get toolGainBabiesTwo => 'Des jumeaux';

  @override
  String get toolGainBabiesMore => 'Trois ou plus';

  @override
  String toolGainBmiLine(String value, String band) {
    return 'IMC avant la grossesse : $value ($band)';
  }

  @override
  String toolBandUnder(String limit) {
    return 'moins de $limit';
  }

  @override
  String toolBandBetween(String low, String high) {
    return 'de $low à moins de $high';
  }

  @override
  String toolBandFrom(String limit) {
    return '$limit ou plus';
  }

  @override
  String get toolGainEyebrow =>
      'Fourchette de référence pour la prise totale sur toute la grossesse';

  @override
  String toolGainRangeKg(String low, String high) {
    return 'De $low à $high kg';
  }

  @override
  String toolGainRangeLb(String low, String high) {
    return 'De $low à $high lb';
  }

  @override
  String toolGainOtherUnit(String range) {
    return 'Soit $range.';
  }

  @override
  String get toolGainNoRangeTwins =>
      'L\'Institute of Medicine ne donne pas de fourchette pour des jumeaux quand l\'IMC avant la grossesse est inférieur à 18,5. Votre soignant vous conseillera.';

  @override
  String get toolGainNoRangeMultiples =>
      'L\'Institute of Medicine ne donne pas de fourchette pour trois bébés ou plus. Votre soignant vous conseillera.';

  @override
  String get toolGainNote =>
      'C\'est une fourchette de référence pour votre catégorie d\'IMC avant la grossesse, pas un objectif ni un jugement. Votre soignant peut vous proposer une autre fourchette.';

  @override
  String get toolGainSource =>
      'Source : Institute of Medicine (2009), « Weight Gain During Pregnancy » ; les CDC et l\'ACOG utilisent les mêmes fourchettes.';

  @override
  String toolGainOutOfRange(
    String minW,
    String maxW,
    String minH,
    String maxH,
  ) {
    return 'Saisissez un poids de $minW à $maxW kg et une taille de $minH à $maxH cm.';
  }

  @override
  String get toolNothingSaved =>
      'Rien de ce que vous saisissez ici n\'est enregistré.';

  @override
  String get updateBannerBody => 'Une nouvelle version de femio est prête.';

  @override
  String get updateBannerAction => 'Mettre à jour';

  @override
  String get leaveTitle => 'Ce qui peut quitter ce téléphone';

  @override
  String get leaveIntro =>
      'Vos données restent sur ce téléphone : votre journal de cycle et de grossesse, vos notes, votre dossier de santé (rendez-vous, résultats d\'analyses, médicaments, etc.), vos documents et photos, et votre année de naissance. femio demande votre année de naissance pour vérifier que vous avez 18 ans ou plus et adapter à votre âge ce qu\'il attend. Voici toutes les façons dont quelque chose peut quitter ce téléphone.';

  @override
  String get leaveBoostOff => 'Désactivé';

  @override
  String leaveBoostOn(String purposes) {
    return 'Activé pour : $purposes';
  }

  @override
  String get leaveBoostBody =>
      'Seulement si vous l\'acceptez : une question générale que vous approuvez, quatre informations générales (votre étape de vie, votre cycle, les types de symptômes et la fréquence de vos notes), ou (sur un téléphone sans IA intégrée, si vous activez la lecture dans le cloud) un compte rendu ou vos mots que vous approuvez à chaque fois dans un aperçu, est envoyé à l\'IA cloud de Google. Google Play vérifie aussi que la demande vient de la vraie application femio.';

  @override
  String get leaveModelHeading => 'Le modèle d\'IA sur le téléphone';

  @override
  String get leaveModelBody =>
      'Si vous touchez Télécharger, le service d\'IA d\'Android (AICore, géré par Google) télécharge Gemini Nano et le tient à jour. Chaque fois que l\'IA du téléphone fonctionne, le logiciel d\'IA de Google peut envoyer à Google des informations techniques d\'utilisation, comme un identifiant de cette installation, des détails sur l\'appareil et l\'application, les erreurs, la vitesse et la taille d\'une demande. Elles ne contiennent pas vos mots, et femio n\'y ajoute aucune de vos données. Si vous touchez Télécharger sous « Traduire pour l\'IA de ce téléphone », ML Kit de Google télécharge un fichier de langue d\'environ 30 Mo ; la traduction se fait ensuite sur le téléphone, et la paire de langues peut figurer dans ces informations d\'utilisation. La dictée et la traduction se font sur le téléphone : aucun son ni texte n\'est envoyé. Si vous téléchargez une langue de dictée hors ligne, Android la récupère auprès de Google. La lecture de vos documents se fait aussi sur le téléphone, sauf si vous activez la lecture dans le cloud et approuvez l\'envoi d\'une page ou de vos mots (voir Cloud boost). Les bibliothèques Firebase et ML Kit de Google intégrées à femio peuvent aussi envoyer à Google leurs propres rapports techniques, comme les erreurs et des comptages d\'utilisation, jamais vos données. Vérifier Cloud boost envoie une phrase fixe et un jeton de vérification de l\'application, rien sur vous.';

  @override
  String get leavePlayHeading => 'Google Play';

  @override
  String get leavePlayBody =>
      'Google Play installe et met à jour femio, peut afficher sa demande d\'avis et gère les paiements de femio Plus. Il ne nous communique que des totaux, comme les installations et les plantages. femio n\'envoie rien de vos données à Google Play.';

  @override
  String get leaveBackupHeading => 'Votre sauvegarde';

  @override
  String get leaveBackupBody =>
      'Une sauvegarde, avec les documents et photos que vous avez ajoutés, va uniquement là où vous choisissez de l\'enregistrer, chiffrée avec votre phrase secrète.';

  @override
  String get leaveLinksHeading => 'Les liens que vous ouvrez';

  @override
  String get leaveLinksBody =>
      'Les sources et pages que vous ouvrez s\'affichent dans votre navigateur, qui visite ce site.';

  @override
  String get leaveNever =>
      'Rien d\'autre ne sort. femio n\'a ni publicité, ni compte, ni outil de statistiques ou de suivi qui lui soit propre. Sur le téléphone lui-même, les mots que vous écrivez pour un rappel de médicament s\'affichent sur l\'écran verrouillé, et les détails du widget que vous activez s\'affichent sur l\'écran d\'accueil ; femio garde ce court texte non chiffré pour qu\'Android puisse l\'afficher.';

  @override
  String get leaveSettingsSub =>
      'Toutes les façons dont quelque chose atteint Internet';

  @override
  String get assistantMasterTitle => 'Utiliser l\'assistant';

  @override
  String get assistantMasterOff =>
      'Désactivé : femio répond seulement à partir de ses règles et de ses guides. Aucune IA ne fonctionne, ni sur le téléphone ni dans le cloud.';

  @override
  String get assistantMasterOn =>
      'Activé : l\'IA ajoute des explications à côté des réponses de femio. Tout fonctionne sans elle.';

  @override
  String get aiSeesTitle => 'Ce que l\'IA peut voir';

  @override
  String get aiSeesSub =>
      'Chaque fonction d\'IA, où elle s\'exécute et ce qu\'elle reçoit';

  @override
  String get aiSeesIntro =>
      'L\'IA ne voit jamais l\'ensemble de vos données. Chaque fonction reçoit uniquement les éléments listés en dessous, et les règles de sécurité de femio répondent toujours en premier.';

  @override
  String get aiSeesOff =>
      'L\'assistant est désactivé : aucune de ces fonctions ne s\'exécute.';

  @override
  String get aiUseAskInCloud => 'Demander à femio avec Cloud boost';

  @override
  String get aiUseCloudCheck => 'Vérification de Cloud boost';

  @override
  String get aiUseTips => 'Conseils pour vous';

  @override
  String get aiHelpsAsk =>
      'Transforme les sources fiables en une réponse courte et claire à votre question, avec les sources en lien. Sans elle, vous lisez les passages des sources eux-mêmes.';

  @override
  String get aiHelpsAskCloud =>
      'Pour les téléphones sans IA intégrée : une fois votre question approuvée, sans rien de personnel, l\'IA de Google rédige la réponse courte à partir des mêmes sources fiables.';

  @override
  String get aiHelpsSayIt =>
      'Transforme une phrase, comme « crampes depuis ce matin, fatiguée », en suivi du jour ; vous cochez ce que vous gardez. Sans elle, femio reconnaît les mots lui-même.';

  @override
  String get aiHelpsTips =>
      'Place en haut les conseils les plus utiles pour là où vous en êtes. Sans elle, ils gardent l\'ordre de femio.';

  @override
  String get aiHelpsVisit =>
      'Place en haut les questions les plus importantes pour votre prochaine consultation. Sans elle, elles gardent l\'ordre de femio.';

  @override
  String get aiWherePhone => 'S\'exécute uniquement sur ce téléphone';

  @override
  String get aiWhereHybrid =>
      'Sur ce téléphone, ou dans le cloud de Google uniquement si vous avez accepté Cloud boost';

  @override
  String get aiWriteNone => 'Ne modifie jamais vos données';

  @override
  String get aiWriteDraft =>
      'Propose un brouillon ; rien n\'est enregistré tant que vous ne l\'avez pas vérifié et touché Enregistrer';

  @override
  String get aiSeesLabel => 'Ce qu\'elle reçoit';

  @override
  String get aiSeesHerQuestion => 'La question que vous avez saisie';

  @override
  String get aiSeesPassages =>
      'Des extraits des sources fiables de femio (texte public, pas vos données)';

  @override
  String get aiSeesNote => 'La note que vous avez saisie';

  @override
  String get aiSeesBands =>
      'Quatre informations générales : étape de vie, régularité du cycle, types de symptômes, régularité de saisie';

  @override
  String get aiSeesIds =>
      'Les conseils ou questions vérifiés de femio, à mettre dans l\'ordre';

  @override
  String get aiSeesVisitFacts =>
      'Votre résumé de consultation : objectif, cycles comptés, cycle le plus court et le plus long, date des dernières règles, régularité';

  @override
  String get aiSeesApprovedQuestion =>
      'Votre question ; dans le cloud, uniquement la version que vous avez approuvée, sans nombres, adresses e-mail ni liens';

  @override
  String get assistIntroTitle => 'Découvrez l\'assistant de femio';

  @override
  String get assistIntroPhone =>
      'Il fonctionne sur ce téléphone. Il répond à partir des sources fiables de femio, transforme une phrase en notes de suivi et propose des questions pour vos consultations. Vos données restent ici.';

  @override
  String get assistIntroRules =>
      'Il ne vous dit jamais quelle affection vous avez. Les règles de sécurité de femio répondent toujours en premier, et rien n\'est enregistré sans votre accord.';

  @override
  String get assistIntroCloudTitle =>
      'Cloud boost, seulement si vous le choisissez';

  @override
  String get assistIntroCloudBody =>
      'Si l\'IA de ce téléphone n\'est pas prête, vous pouvez laisser une question générale que vous approuvez, votre étape de vie et votre cycle, ou un compte rendu, vos mots après un rendez-vous ou une note « Dites-le » que vous approuvez, partir vers l\'IA cloud de Google. Chacun reste désactivé tant que vous ne l\'activez pas.';

  @override
  String get assistIntroCloudAction => 'Choisir Cloud boost';

  @override
  String get assistIntroContinue => 'Continuer sur ce téléphone';

  @override
  String get assistIntroSettings =>
      'Vous pouvez modifier ce choix, ou désactiver l\'assistant, dans Réglages › Assistant.';

  @override
  String get assistDoorAsk => 'Poser une question';

  @override
  String get assistDoorAskSub =>
      'Des réponses issues de sources fiables, avec les liens';

  @override
  String get assistDoorSayIt => 'Dire comment s\'est passée la journée';

  @override
  String get assistDoorSayItSub =>
      'Une phrase devient le suivi du jour ; vous le vérifiez d\'abord';

  @override
  String get assistDoorVisitSub =>
      'Un résumé de votre suivi et des questions à emporter';

  @override
  String thisWeekTitle(int week) {
    return 'Cette semaine : semaine $week';
  }

  @override
  String weekGuideTitle(int week) {
    return 'Semaine $week';
  }

  @override
  String get weekSecBaby => 'Bébé';

  @override
  String get weekSecBody => 'Votre corps';

  @override
  String get weekSecNotice => 'Ce que vous pourriez remarquer';

  @override
  String get weekSecCare => 'Les soins à cette période';

  @override
  String get weekSecTip => 'Conseil';

  @override
  String weekReadFull(int week) {
    return 'Lire le guide de la semaine $week';
  }

  @override
  String get pregWeeksTitle => 'Votre grossesse semaine par semaine';

  @override
  String get pregWeeksHint =>
      'Calculées à partir de votre date prévue d\'accouchement. Touchez une semaine pour lire son guide.';

  @override
  String pregWeekCurrentLabel(int week) {
    return 'Semaine $week, votre semaine actuelle';
  }

  @override
  String get sectionBleedingPregnant => 'Saignements ou spotting';

  @override
  String get bleedingPregnantNote =>
      'Les saignements pendant la grossesse sont fréquents, mais ils peuvent être le signe d\'un problème grave. Signalez tout saignement à votre sage-femme ou à votre médecin.';

  @override
  String get logAllItems => 'Tous les éléments de suivi';

  @override
  String get logAllItemsSub =>
      'Test d\'ovulation et température, masqués pendant la grossesse';

  @override
  String get sayItHintTtc =>
      'Par exemple : test d\'ovulation positif, petites crampes, ballonnements';

  @override
  String get sayItHintPregnant =>
      'Par exemple : nausées du matin, mal de dos, très fatiguée';

  @override
  String get sayItHintPostpartum =>
      'Par exemple : insomnie, mal de dos, moral en baisse';

  @override
  String get sayItHintMenopause =>
      'Par exemple : bouffées de chaleur, sueurs nocturnes, insomnie';

  @override
  String get askHintTtc => 'Par exemple : quand est ma période fertile ?';

  @override
  String get askHintPregnant =>
      'Par exemple : qu\'est-ce qui soulage les brûlures d\'estomac pendant la grossesse ?';

  @override
  String get askHintPostpartum =>
      'Par exemple : qu\'est-ce qui soulage les mamelons douloureux pendant l\'allaitement ?';

  @override
  String get askHintMenopause =>
      'Par exemple : qu\'est-ce qui soulage les bouffées de chaleur ?';

  @override
  String get calendarHintNoEstimates =>
      'Touchez un jour pour le noter. Les jours notés sont remplis.';

  @override
  String get whyRangeAction => 'Pourquoi cette plage ?';

  @override
  String get whyRangeTitle => 'Pourquoi cette plage';

  @override
  String whyRangeStated(String length, String margin) {
    return 'femio ne peut pas encore mesurer un cycle à partir de votre suivi : il part de la durée de cycle que vous avez indiquée, $length. La plage est de $margin de chaque côté.';
  }

  @override
  String whyRangeCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'femio a mesuré $count cycles à partir des règles que vous avez notées.',
      one: 'femio a mesuré 1 cycle à partir des règles que vous avez notées.',
    );
    return '$_temp0';
  }

  @override
  String whyRangeAverage(String length) {
    return 'Vos derniers cycles durent en moyenne $length : le milieu de la plage tombe $length après le début de vos dernières règles.';
  }

  @override
  String whyRangeSpread(String spread, String margin) {
    return 'Votre cycle le plus court et le plus long ont $spread d\'écart : la plage est de $margin de chaque côté du milieu.';
  }

  @override
  String whyRangeSpreadNone(String margin) {
    return 'Vos cycles ont tous eu la même durée : c\'est la plage la plus étroite que femio affiche, $margin de chaque côté.';
  }

  @override
  String whyRangeIrregular(String limit) {
    return 'Vos cycles varient de plus de $limit : femio n\'affiche que les prochaines règles, sur une plage plus large, et ne compte jamais de jours de retard.';
  }

  @override
  String whyRangeNextMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count cycles notés, aussi réguliers, feraient passer la confiance à moyenne.',
      one: 'Encore 1 cycle noté, aussi régulier, ferait passer la confiance à moyenne.',
    );
    return '$_temp0';
  }

  @override
  String whyRangeNextHigh(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count cycles notés, aussi réguliers, feraient passer la confiance à élevée.',
      one: 'Encore 1 cycle noté, aussi régulier, ferait passer la confiance à élevée.',
    );
    return '$_temp0';
  }

  @override
  String whyRangeHighNeedsSteady(String limit) {
    return 'Une confiance élevée demande des cycles qui varient de $limit ou moins.';
  }

  @override
  String get whyRangeWindowShown =>
      'La fenêtre fertile est comptée à rebours depuis le milieu de cette plage : elle bouge quand la plage bouge.';

  @override
  String get whyRangeWindowIrregular =>
      'Aucune fenêtre fertile n\'est indiquée : vos cycles varient trop pour compter à rebours depuis une seule date.';

  @override
  String get whyRangeWindowLearning =>
      'Pas encore de fenêtre fertile : femio a besoin d\'au moins deux cycles notés pour compter à rebours.';

  @override
  String whyRangeWindowOutside(int min, int max) {
    return 'Aucune fenêtre fertile n\'est indiquée : la durée de votre cycle sort de $min à $max jours, où compter à rebours depuis une date n\'est pas fiable.';
  }

  @override
  String get dayExplainLink => 'Expliquer ce jour';

  @override
  String get dayFactBleed => 'Vous avez noté des saignements ce jour-là.';

  @override
  String get dayFactSpotting => 'Vous avez noté du spotting ce jour-là.';

  @override
  String get dayFactLogged =>
      'Vous avez noté des symptômes ou l\'humeur ce jour-là.';

  @override
  String dayFactNextPeriod(String range) {
    return 'Ce jour est dans la plage où vos prochaines règles peuvent commencer : $range.';
  }

  @override
  String dayFactLaterPeriod(String range) {
    return 'Ce jour est dans la plage de règles plus lointaines : $range. Plus c\'est loin, moins c\'est sûr.';
  }

  @override
  String dayFactFertile(String range) {
    return 'Ce jour est dans votre fenêtre fertile estimée : $range.';
  }

  @override
  String get dayFactOvulation =>
      'femio estime l\'ovulation autour de ce jour, en comptant à rebours depuis vos prochaines règles. Les tests d\'ovulation et la température au réveil peuvent vous aider à savoir si vous avez ovulé.';

  @override
  String get dayFactNothingFuture => 'Rien n\'est estimé pour ce jour.';

  @override
  String get dayFactNothingPast =>
      'Rien n\'est noté pour ce jour. femio n\'affiche pas d\'estimation sur les jours passés.';

  @override
  String get dayLogAction => 'Noter ce jour';

  @override
  String predictionMoved(String after, String before) {
    return 'Prochaines règles maintenant vers $after. C\'était $before.';
  }

  @override
  String predictionNew(String after) {
    return 'Prochaines règles vers $after.';
  }

  @override
  String get predictionWhy => 'Pourquoi ?';

  @override
  String get visitWorryTitle =>
      'Qu\'aimeriez-vous aborder lors de cette consultation ?';

  @override
  String get visitWorryHint =>
      'Avec vos mots, par exemple : mes douleurs de règles sont plus fortes';

  @override
  String get visitWorryFind => 'Trouver des questions';

  @override
  String get visitWorrySuggested =>
      'Des questions qui correspondent à ce que vous avez écrit';

  @override
  String get visitWorryNone =>
      'Aucune question de la liste de femio ne correspond encore. Vos mots seront ajoutés tels que vous les avez écrits.';

  @override
  String get visitWorryOwnWords => 'Ajouter aussi vos propres mots';

  @override
  String get visitWorryAdd => 'Ajouter à votre consultation';

  @override
  String visitWorryAddedTo(String date) {
    return 'Ajouté à vos questions pour le $date.';
  }

  @override
  String get visitWorryAddedNext =>
      'Ajouté à vos questions pour votre prochaine consultation.';

  @override
  String get visitYourQuestions => 'Vos questions';

  @override
  String visitInMyWords(String text) {
    return 'Avec mes mots : $text';
  }

  @override
  String get visitRemoveQuestion => 'Retirer cette question';

  @override
  String get visitSecondLanguage =>
      'Ajouter la page dans une deuxième langue pour le cabinet';

  @override
  String get visitNoSecondLanguage => 'Aucune';

  @override
  String get visitShare => 'Partager';

  @override
  String visitMadeOn(String date) {
    return 'Faite le $date à partir de ce que j\'ai noté dans femio. C\'est mon propre relevé, pour en parler ensemble.';
  }

  @override
  String get askVisitPack => 'Préparer un dossier de consultation';

  @override
  String get tipWhyAction => 'Pourquoi je vois ceci ?';

  @override
  String get tipWhyTitle => 'Pourquoi ce conseil';

  @override
  String tipWhyStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'period': 'Vous suivez vos règles.',
      'ttc': 'Vous essayez de concevoir.',
      'pregnant': 'Vous êtes enceinte.',
      'postpartum': 'Vous avez noté la naissance de votre bébé.',
      'menopause': 'Vous suivez la périménopause ou la ménopause.',
      'other': 'Vous avez choisi cette étape.',
    });
    return '$_temp0';
  }

  @override
  String tipWhyTerm(String term, String days, String window) {
    return 'Vous avez noté « $term » sur $days au cours des $window derniers.';
  }

  @override
  String tipWhyPregnancyWeek(int week) {
    return 'Vous êtes enceinte de $week semaines, d\'après votre date prévue d\'accouchement.';
  }

  @override
  String tipWhyPostpartumWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votre bébé est né il y a $count semaines.',
      one: 'Votre bébé est né il y a 1 semaine.',
      zero: 'Votre bébé est né il y a moins d\'une semaine.',
    );
    return '$_temp0';
  }

  @override
  String tipWhyTryingFor(String label) {
    return 'Depuis combien de temps vous essayez : $label.';
  }

  @override
  String get tipWhyIrregular => 'Vos cycles sont indiqués comme irréguliers.';

  @override
  String get tipWhyRegular =>
      'Vos cycles ne sont pas indiqués comme irréguliers.';

  @override
  String tipWhyAge(int age) {
    return 'Vous avez $age ans ou plus cette année.';
  }

  @override
  String get tipWhyFootnote =>
      'Ces éléments ont été lus sur votre téléphone, dans votre propre journal. Ce sont les seules raisons du choix de ce conseil.';

  @override
  String get aiLedgerTitle => 'Ce qu\'a fait l\'IA';

  @override
  String get aiLedgerSub =>
      'Chaque fois que femio a utilisé un modèle, gardé sur ce téléphone';

  @override
  String get aiLedgerIntro =>
      'Chaque utilisation d\'un modèle par femio apparaît ici, de la plus récente à la plus ancienne. Pour Cloud boost, le texte exact envoyé est gardé comme reçu ; une image de page est mentionnée, pas copiée. Cette liste reste sur ce téléphone : elle n\'est pas dans votre sauvegarde, et « Tout supprimer » l\'efface.';

  @override
  String get aiLedgerEmpty => 'femio n\'a encore utilisé aucun modèle.';

  @override
  String get aiLedgerOnPhone => 'Sur ce téléphone (Gemini Nano)';

  @override
  String get aiLedgerInCloud => 'Envoyé avec Cloud boost';

  @override
  String get aiLedgerNoReply =>
      'Aucune réponse n\'est arrivée à temps : femio a utilisé ses règles.';

  @override
  String get aiLedgerSent => 'Exactement ce qui a été envoyé';

  @override
  String get aiLedgerClear => 'Effacer cette liste';

  @override
  String get aiLedgerClearConfirm =>
      'Effacer cette liste ? Votre journal ne change pas.';

  @override
  String get signsTitle => 'Les signes notés ce cycle';

  @override
  String signsValueOn(String value, String date) {
    return '$value, $date';
  }

  @override
  String signsTempCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesures ce cycle',
      one: '1 mesure ce cycle',
    );
    return '$_temp0';
  }

  @override
  String get signsStripLine =>
      'Un test d\'ovulation montre une poussée hormonale, pas la preuve d\'une ovulation. Une hausse de votre température au réveil ensuite est un meilleur signe.';

  @override
  String get signsNote =>
      'Chaque signe s\'affiche tel que vous l\'avez noté. femio ne dit pas si ni quand vous avez ovulé ; cela se discute avec votre clinicien·ne.';

  @override
  String sayItChipWithSection(String section, String value) {
    return '$section : $value';
  }

  @override
  String get navAdd => 'Ajouter';

  @override
  String get addSheetTitle => 'Ajouter à aujourd\'hui';

  @override
  String get addSayItPrompt =>
      'Dites n\'importe quoi à femio, comme « crampes depuis ce matin »';

  @override
  String get addMoreToLog => 'Symptômes, pertes, tests et plus';

  @override
  String get addAsk => 'Demander à femio';

  @override
  String get addVisit => 'Pour ma consultation';

  @override
  String get addLogWithFemio => 'Noter avec femio';

  @override
  String get addAskSub =>
      'Posez une question, la réponse vient de sources fiables';

  @override
  String get addLogSub => 'Dites comment vous vous sentez, avec vos mots';

  @override
  String get askSaveTitle => 'Enregistrer ceci dans votre dossier ?';

  @override
  String get askSaveIntro =>
      'Rien n’est enregistré tant que vous ne cochez pas et n’appuyez pas sur Enregistrer.';

  @override
  String get askSaveTerms =>
      'Ajouter ce que vous avez mentionné au journal d’aujourd’hui';

  @override
  String get askSaveNote =>
      'Garder cette question et sa réponse pour ma prochaine consultation';

  @override
  String get askSaveNoteSub =>
      'Elle rejoint vos questions de consultation, donc votre fiche de consultation.';

  @override
  String get askSaveAction => 'Enregistrer';

  @override
  String get askSaveNotNow => 'Pas maintenant';

  @override
  String get askSaveDone => 'Enregistré dans votre dossier.';

  @override
  String askSaveNoteLine(String question, String answer) {
    return 'Demandé à femio : « $question » Réponse : $answer';
  }

  @override
  String askSaveNoteLineNoAnswer(String question) {
    return 'Demandé à femio : « $question » (pas encore de réponse sourcée)';
  }

  @override
  String get recTitle => 'Mon dossier santé';

  @override
  String get recIntro =>
      'Votre propre dossier santé, gardé sur ce téléphone. Chaque entrée indique le jour où c\'est arrivé et le jour où vous l\'avez ajoutée, telle que vous l\'avez écrite.';

  @override
  String get recAll => 'Tout';

  @override
  String get recKindVisit => 'Consultation';

  @override
  String get recKindLab => 'Résultat d\'analyse';

  @override
  String get recKindImaging => 'Échographie ou imagerie';

  @override
  String get recKindMedicine => 'Médicament';

  @override
  String get recKindCondition => 'Problème de santé ou antécédent';

  @override
  String get recKindAllergy => 'Allergie';

  @override
  String get recKindProcedure => 'Intervention';

  @override
  String get recKindPregnancy => 'Grossesse';

  @override
  String get recKindDocument => 'Document';

  @override
  String get recKindNote => 'Note';

  @override
  String get recEmptyHeading => 'Rien pour l\'instant';

  @override
  String get recEmptyBody =>
      'Ajoutez une consultation, un résultat d\'analyse, un médicament ou tout ce que vous voulez garder. Les entrées restent sur ce téléphone et vont dans le fichier de sauvegarde que vous enregistrez.';

  @override
  String get recAdd => 'Ajouter une entrée';

  @override
  String get recEdit => 'Modifier l\'entrée';

  @override
  String get recSave => 'Enregistrer dans mon dossier';

  @override
  String get recCancel => 'Annuler';

  @override
  String get recDelete => 'Supprimer';

  @override
  String get recDeleteTitle => 'Supprimer cette entrée ?';

  @override
  String get recDeleteBody =>
      'Elle est retirée de ce téléphone. Un fichier de sauvegarde enregistré plus tôt la contient encore.';

  @override
  String get recFormKind => 'Type';

  @override
  String get recFormTitle => 'Titre';

  @override
  String get recFormTitleHint =>
      'Avec vos mots, comme « TSH » ou « échographie de 12 semaines »';

  @override
  String get recFormHappened => 'Jour où c\'est arrivé';

  @override
  String get recFormHappenedHint =>
      'La date imprimée sur le compte rendu, ou le jour de la consultation.';

  @override
  String get recNeedTitle => 'Ajoutez un titre';

  @override
  String get recNeedDate => 'Choisissez le jour où c\'est arrivé';

  @override
  String get recFieldValue => 'Résultat';

  @override
  String get recFieldUnit => 'Unité';

  @override
  String get recFieldPrintedRange =>
      'Valeurs de référence imprimées sur le compte rendu';

  @override
  String get recFieldDose => 'Dose telle qu\'écrite';

  @override
  String get recFieldFrequency => 'À quelle fréquence';

  @override
  String get recFieldStartedOn => 'Début';

  @override
  String get recFieldEndedOn => 'Fin';

  @override
  String get recFieldPrescriber => 'Prescrit par';

  @override
  String get recFieldPlace => 'Où';

  @override
  String get recFieldDetails => 'Détails';

  @override
  String recRowAdded(String date) {
    return 'Ajouté le $date';
  }

  @override
  String get recEdited => 'Modifiée';

  @override
  String get recSourceTyped => 'Saisie';

  @override
  String get recSourceScanned => 'Scannée';

  @override
  String get recSourceAsk => 'Depuis Demander à femio';

  @override
  String get recSourceSayIt => 'Depuis votre récit du jour';

  @override
  String get recSourceAfterVisit => 'D\'après vos notes après une consultation';

  @override
  String get scanUseName => 'Lire un compte rendu avec l\'IA';

  @override
  String get scanReadWithAi => 'Lire avec l\'IA';

  @override
  String get scanTitle => 'Vérifiez ce que l\'IA a lu';

  @override
  String get scanReading =>
      'Lecture de votre document. Cela peut prendre jusqu\'à une minute.';

  @override
  String get scanIntro =>
      'Comparez chaque ligne avec votre compte rendu. Décochez ou modifiez ce qui est faux. Rien n\'est enregistré avant que vous appuyiez sur Enregistrer.';

  @override
  String get scanNothing =>
      'L\'IA n\'a trouvé ni résultat ni médicament dans ce document. Il est enregistré dans Mes documents, et vous pouvez ajouter les résultats vous-même.';

  @override
  String get scanFailed =>
      'L\'IA n\'a pas pu lire ce document sur ce téléphone. Il est enregistré dans Mes documents, et vous pouvez ajouter les résultats vous-même.';

  @override
  String draftLineDate(String date) {
    return 'daté du $date sur sa page';
  }

  @override
  String scanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pages n\'ont pas pu être lues. Vérifiez-les sur le document et ajoutez vous-même ce qui manque.',
      one: '1 page n\'a pas pu être lue. Vérifiez-la sur le document et ajoutez vous-même ce qui manque.',
    );
    return '$_temp0';
  }

  @override
  String get micDownloadPack => 'Télécharger';

  @override
  String get micDownloadStarted =>
      'Votre téléphone télécharge le pack vocal. Réessayez le micro dans une minute.';

  @override
  String get attachReport => 'Ajouter un compte rendu, une photo ou un PDF';

  @override
  String get attachReportButton =>
      'Ajouter un compte rendu, une photo ou un PDF';

  @override
  String pregOpenWeek(int week) {
    return 'Ce qui se passe en semaine $week';
  }

  @override
  String get pregWeekNow => 'Maintenant';

  @override
  String get askAnswerOnPhoneNano4 =>
      'Résumé sur votre téléphone par Gemini Nano 4, à partir des sources ci-dessous';

  @override
  String get scanDateLabel => 'Date sur le compte rendu';

  @override
  String get scanDateMissing =>
      'Touchez pour choisir la date imprimée sur le compte rendu';

  @override
  String scanSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées enregistrées dans votre dossier',
      one: '1 entrée enregistrée dans votre dossier',
    );
    return '$_temp0';
  }

  @override
  String get scanPrivateNote =>
      'L\'IA a fonctionné sur ce téléphone. Votre document ne l\'a jamais quitté.';

  @override
  String get scanNoAiTitle =>
      'Ce téléphone ne peut pas lire les comptes rendus avec l\'IA';

  @override
  String get scanNoAiBody =>
      'La lecture d\'un compte rendu demande l\'IA intégrée à certains téléphones (Gemini Nano), que ce téléphone n\'a pas ou n\'a pas encore téléchargée. Vous pouvez toujours joindre le compte rendu et saisir les résultats.';

  @override
  String get scanAttachInstead => 'Joindre un compte rendu';

  @override
  String get draftEdit => 'Modifier cette ligne';

  @override
  String get draftResultsHeading => 'Résultats';

  @override
  String get draftMedicinesHeading => 'Médicaments';

  @override
  String draftLabWithRange(String value, String range) {
    return '$value · intervalle sur le compte rendu : $range';
  }

  @override
  String get draftFieldName => 'Nom';

  @override
  String get draftFieldValue => 'Valeur';

  @override
  String get draftFieldUnit => 'Unité';

  @override
  String get draftFieldRange => 'Intervalle imprimé sur le compte rendu';

  @override
  String get draftFieldDose => 'Dose';

  @override
  String get draftFieldFrequency => 'Fréquence';

  @override
  String get afterVisitTitle => 'Après une consultation';

  @override
  String get afterVisitHint =>
      'Dites ou écrivez ce que le médecin vous a dit : médicaments, examens, prochain rendez-vous. femio garde vos mots comme note de consultation.';

  @override
  String get afterVisitExample =>
      'Par exemple : commencer l\'acide folique 5 mg une fois par jour, refaire la TSH dans six semaines, prochain rendez-vous le 10 janvier.';

  @override
  String get afterVisitRead => 'Préparer un brouillon';

  @override
  String get afterVisitReading => 'Lecture…';

  @override
  String get afterVisitCheck =>
      'Vérifiez le brouillon. Décochez ou modifiez ce qui est faux. Vos mots sont enregistrés comme note de consultation.';

  @override
  String get afterVisitNothing =>
      'L\'IA n\'a rien trouvé à ajouter comme entrée. Vos mots seront enregistrés comme note de consultation.';

  @override
  String get afterVisitNoAi =>
      'L\'IA n\'est pas disponible sur ce téléphone : vos mots seront enregistrés comme note de consultation, modifiable plus tard.';

  @override
  String get afterVisitNoteHeading => 'En bref';

  @override
  String afterVisitNext(String date) {
    return 'Ajouter le prochain rendez-vous le $date';
  }

  @override
  String get afterVisitNextNote =>
      'Enregistré à 09:00 dans Rendez-vous ; changez l\'heure là-bas.';

  @override
  String get afterVisitNextType => 'Prochain rendez-vous';

  @override
  String get afterVisitEntryTitle => 'Consultation';

  @override
  String get afterVisitSaved => 'Enregistré dans votre dossier.';

  @override
  String get afterVisitPrivate => 'Vos mots restent sur ce téléphone.';

  @override
  String get aiHelpsScan =>
      'Lit le compte rendu d\'analyses ou l\'ordonnance que vous choisissez et remplit les résultats et les médicaments pour que vous les vérifiiez, sans tout saisir. Sans elle, le compte rendu est enregistré et vous saisissez les résultats.';

  @override
  String get aiHelpsAfterVisit =>
      'Transforme ce que vous dites après une consultation en brouillon de médicaments, de résultats et de prochain rendez-vous à vérifier. Sans elle, vos mots sont enregistrés comme note.';

  @override
  String get aiSeesDocument =>
      'Une page du document choisi, sous forme d\'image';

  @override
  String get aiSeesVisitWords =>
      'Les mots que vous avez écrits ou dits sur votre consultation';

  @override
  String get translateTitle => 'Traduire pour l\'IA de ce téléphone';

  @override
  String get translateNotReady =>
      'Gemini Nano fonctionne mieux en anglais. Téléchargez le fichier de votre langue (environ 30 Mo) et femio traduit votre question et la réponse sur ce téléphone. Vos mots ne sont pas envoyés.';

  @override
  String get translateReady =>
      'Activée. Votre question et la réponse sont traduites sur ce téléphone.';

  @override
  String get translateDownloading => 'Téléchargement du fichier de langue…';

  @override
  String get translateFailed =>
      'Le téléchargement n\'a pas abouti. Vérifiez votre connexion et réessayez.';

  @override
  String get translateDownload => 'Télécharger';

  @override
  String get translateRemove => 'Supprimer';

  @override
  String get askAnswerTranslated =>
      'Gemini Nano l\'a écrit en anglais et votre téléphone l\'a traduit. Une traduction automatique peut manquer des nuances ; les sources ci-dessous font foi.';

  @override
  String get recSourceImported => 'Importée';

  @override
  String get recNoVerdictNote =>
      'femio garde et affiche vos entrées telles que vous les avez écrites. Il ne dit jamais si un résultat est normal : c\'est à voir avec votre soignant.';

  @override
  String get addRecord => 'Mon dossier santé';

  @override
  String get addRecordSub =>
      'Consultations, résultats, médicaments et documents';

  @override
  String get addResultHeading => 'Ajouter un résultat ou un compte rendu';

  @override
  String get addResultHint =>
      'Prenez une photo ou choisissez un fichier : analyses, imagerie, comptes rendus. Tout reste sur ce téléphone, sauf si vous le partagez ou approuvez la lecture dans le cloud.';

  @override
  String get addBrowseGuides => 'Parcourir les guides';

  @override
  String get logNoteSection => 'Note';

  @override
  String get logNoteHint => 'Tout ce que vous voulez retenir de ce jour';

  @override
  String get logNoteSaved =>
      'Enregistrée sur ce téléphone avec le reste de vos données.';

  @override
  String get csvColumnDate => 'Date';

  @override
  String get csvColumnOther => 'Autre';

  @override
  String get exportCsv => 'Exporter en tableur (CSV)';

  @override
  String get csvNotEncrypted =>
      'Contrairement à la sauvegarde, ce fichier n’est pas chiffré : gardez-le dans un endroit privé.';

  @override
  String get csvSaved => 'Tableur enregistré.';

  @override
  String get csvNothingToExport =>
      'Rien n’est encore noté, il n’y a donc rien à exporter.';

  @override
  String get widgetNeutralLine => 'Ouvrir femio';

  @override
  String widgetWeek(int weeks) {
    return 'Semaine $weeks';
  }

  @override
  String widgetNextPeriod(String range) {
    return 'Prochaines règles $range';
  }

  @override
  String get settingsWidgetDetails =>
      'Afficher les détails sur le widget de l\'écran d\'accueil';

  @override
  String get settingsWidgetDetailsNote =>
      'Toute personne qui voit votre téléphone les verra. Tant que vous ne l\'activez pas, le widget n\'affiche que femio.';

  @override
  String get recDocsHeading => 'Documents et photos';

  @override
  String get recDocsAddFile => 'Ajouter un fichier';

  @override
  String get recDocsTakePhoto => 'Prendre une photo';

  @override
  String get recDocsFromMine => 'Depuis mes documents';

  @override
  String get recDocsNote =>
      'Un PDF ou une photo, jusqu\'à 10 Mo chacun. Conservé chiffré sur ce téléphone avec le reste de votre dossier.';

  @override
  String get recDocsTooLarge =>
      'Ce fichier dépasse 10 Mo. Essayez une copie plus légère, ou une photo de la page.';

  @override
  String get recDocsUnsupported =>
      'femio peut conserver les PDF et les photos (JPG, PNG ou WebP).';

  @override
  String recDocsPhotoName(String date) {
    return 'Photo du $date';
  }

  @override
  String get recDocsLibrary => 'Mes documents';

  @override
  String get recDocsLibraryEmpty =>
      'Aucun document pour l\'instant. Ajoutez un PDF ou une photo depuis n\'importe quelle entrée de votre dossier.';

  @override
  String get recDocsChoose => 'Choisir un document';

  @override
  String recDocsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String get recDocRename => 'Renommer';

  @override
  String get recDocRenameLabel => 'Nom';

  @override
  String get recDocShare => 'Partager';

  @override
  String get recDocShareFailed => 'Le menu de partage n\'a pas pu s\'ouvrir.';

  @override
  String get recDocUnlink => 'Retirer de cette entrée';

  @override
  String get recDocDelete => 'Supprimer le document';

  @override
  String get recDocDeleteTitle => 'Supprimer ce document ?';

  @override
  String get recDocDeleteBody =>
      'Il est retiré de femio et de toutes les entrées auxquelles il est joint. C\'est définitif, sauf depuis une sauvegarde enregistrée avant.';

  @override
  String get recDocUnreadable => 'Ce document n\'a pas pu être ouvert.';

  @override
  String get recDocPdfUnreadable =>
      'Ce PDF ne peut pas être affiché ici. Il est peut-être protégé par un mot de passe. Vous pouvez le partager pour l\'ouvrir dans une autre application.';

  @override
  String recDocSizeMb(String size) {
    return '$size Mo';
  }

  @override
  String get recDocPrivate =>
      'Les documents et photos que vous ajoutez restent sur votre téléphone, chiffrés comme le reste de votre dossier. Ils ne le quittent que dans le fichier de sauvegarde que vous enregistrez, quand vous en partagez un, ou quand vous approuvez l\'envoi d\'une page à l\'IA cloud de Google pour la lire.';

  @override
  String get backupTooLarge =>
      'Vos documents dépassent 100 Mo, plus qu\'une sauvegarde ne peut contenir. Supprimez-en quelques gros dans Mes documents, puis enregistrez à nouveau la sauvegarde.';

  @override
  String get leaveShareHeading => 'Ce que vous partagez ou exportez';

  @override
  String get leaveShareBody =>
      'Quand vous partagez un document ou vos notes de rendez-vous, ils vont uniquement à l\'application que vous choisissez dans le menu de partage. Si vous copiez vos notes de rendez-vous, le presse-papiers du téléphone les garde. Un tableur (CSV) que vous exportez va là où vous choisissez de l\'enregistrer, ce qui peut être un stockage en ligne, et il n\'est pas chiffré. Un signalement sur une réponse de l\'IA contient cette réponse et va à l\'application que vous choisissez.';

  @override
  String recDocSizeKb(String size) {
    return '$size Ko';
  }

  @override
  String get medTitle => 'Mes médicaments';

  @override
  String get medIntro =>
      'Vos médicaments tels que vous les avez écrits, les heures où vous les prenez et ce que vous avez noté. femio ne donne aucun conseil de dose et ne vérifie pas les interactions : demandez à votre pharmacien ou à votre médecin.';

  @override
  String get medAdd => 'Ajouter un médicament';

  @override
  String get medEmptyHeading => 'Aucun médicament pour l\'instant';

  @override
  String get medEmptyBody =>
      'Ajoutez-en un depuis une ordonnance ou une boîte. Vous choisissez les heures ; femio peut vous le rappeler.';

  @override
  String get medCurrent => 'En cours';

  @override
  String get medFinished => 'Terminés';

  @override
  String get medToday => 'Aujourd\'hui';

  @override
  String get medAsNeeded => 'Au besoin';

  @override
  String get medLogDose => 'J\'en ai pris un';

  @override
  String medTakenAt(String time) {
    return 'Pris à $time';
  }

  @override
  String medTakenLater(String time) {
    return 'Pris à $time, plus tard que prévu';
  }

  @override
  String get medSkippedAt => 'Non pris';

  @override
  String get medNotMarked => 'Non noté';

  @override
  String get medMarkTaken => 'Pris maintenant';

  @override
  String get medMarkTakenAt => 'Pris à une autre heure';

  @override
  String get medMarkSkipped => 'Pas pris';

  @override
  String get medMarkClear => 'Effacer la note';

  @override
  String medDoseTitle(String name, String time) {
    return '$name à $time';
  }

  @override
  String get medTimes => 'Heures de prise';

  @override
  String get medTimesNone =>
      'Pas d\'heures fixes. Vous pouvez quand même noter une prise quand vous en prenez une.';

  @override
  String get medAddTime => 'Ajouter une heure';

  @override
  String medRemoveTime(String time) {
    return 'Retirer $time';
  }

  @override
  String get medRemind => 'Me le rappeler à ces heures';

  @override
  String get medRemindNote =>
      'Une notification à chaque heure, et une la veille du jour de renouvellement. Elle dit « Ouvrez l\'application », sauf si vous écrivez vos propres mots ci-dessous.';

  @override
  String get medLabel => 'Mots du rappel (facultatif)';

  @override
  String get medLabelNote =>
      'Ces mots s\'affichent dans la notification. Restez vague si d\'autres voient votre téléphone.';

  @override
  String get medRefill => 'À renouveler avant le';

  @override
  String get medRefillNone => 'Non défini';

  @override
  String get medRefillClear => 'Effacer la date de renouvellement';

  @override
  String medRefillSoon(String date) {
    return 'À renouveler avant le $date';
  }

  @override
  String get medHistory => '14 derniers jours';

  @override
  String get medHistoryEmpty => 'Rien de noté pour l\'instant.';

  @override
  String get medEdit => 'Modifier les détails';

  @override
  String get medBlocked =>
      'femio n\'est pas un moyen d\'éviter une grossesse : il ne garde ni heures, ni notes, ni rappels pour ce médicament. Il reste dans votre dossier tel que vous l\'avez écrit.';

  @override
  String medSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String medUntil(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String medEnded(String date) {
    return 'Terminé le $date';
  }

  @override
  String get medNoAdviceNote =>
      'femio garde ce que vous écrivez. Il ne donne aucun conseil de dose, de rattrapage ou d\'interaction : demandez à votre pharmacien ou à votre médecin.';

  @override
  String medTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prises à noter aujourd\'hui',
      one: '1 prise à noter aujourd\'hui',
      zero: 'Tout est noté pour aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get reminderMedicineNote =>
      'Aux heures fixées pour chaque médicament, et la veille d\'un renouvellement.';

  @override
  String get patTitle => 'Tendances';

  @override
  String get patOpen => 'Voir mes tendances';

  @override
  String get patIntro =>
      'Des comptes tirés de ce que vous avez noté. femio montre à quelle fréquence, jamais ce que cela signifie.';

  @override
  String get patCycleLength => 'Durée du cycle';

  @override
  String patNeedCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les durées apparaissent après 2 cycles complets. $count sont complets pour l\'instant.',
      one: 'Les durées apparaissent après 2 cycles complets. 1 est complet pour l\'instant.',
      zero: 'Les durées apparaissent après 2 cycles complets. Aucun n\'est encore complet.',
    );
    return '$_temp0';
  }

  @override
  String patRange(int count, int shortest, int longest) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vos $count derniers cycles : de $shortest à $longest jours',
    );
    return '$_temp0';
  }

  @override
  String patDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get patVaries =>
      'La durée de vos cycles varie de plus de 9 jours, ou l\'un d\'eux a duré moins de 24 ou plus de 38 jours. Cela peut valoir la peine d\'en parler lors de votre prochaine consultation.';

  @override
  String get patVariesSource => 'Limites habituelles : FIGO 2018.';

  @override
  String get patNoticed => 'Ce que vous notez le plus';

  @override
  String get patNeedLogged =>
      'Les comptes apparaissent après 3 cycles complets où vous avez noté quelque chose.';

  @override
  String patSeen(String term, String phase, int seen, int cycles) {
    return '$term $phase : $seen cycles sur $cycles';
  }

  @override
  String get patPhasePeriod => 'pendant les règles';

  @override
  String get patPhaseBefore => 'dans les 5 jours avant les règles';

  @override
  String get patByPhase => 'Par phase';

  @override
  String get patPhasePeriodShort => 'Pendant les règles';

  @override
  String get patPhaseBeforeShort => '5 jours avant';

  @override
  String patOf(int seen, int cycles) {
    return '$seen sur $cycles';
  }

  @override
  String get patEachCycle => 'Chaque cycle';

  @override
  String patCycleFrom(String date) {
    return 'Depuis le $date';
  }

  @override
  String patDaysLogged(int count) {
    return 'Jours notés : $count';
  }

  @override
  String patOpkDays(int count) {
    return 'Test d\'ovulation élevé ou positif : $count';
  }

  @override
  String patTemps(int count) {
    return 'Températures : $count';
  }

  @override
  String get patRecent => '90 derniers jours';

  @override
  String get patEmpty =>
      'Rien de noté pour l\'instant. Les tendances viennent de votre journal.';

  @override
  String get patNoVerdict =>
      'Ce sont des comptes de ce que vous avez noté. Ils ne disent ni la cause ni si quelque chose ne va pas. Montrez-les à votre soignant si cela aide.';

  @override
  String get signsDaysTitle => 'Signes par jour du cycle';

  @override
  String get signsDaysOpen => 'Voir par jour du cycle';

  @override
  String signsDaysCurrent(String date) {
    return 'Ce cycle, depuis le $date';
  }

  @override
  String signsDaysPast(String date, String days) {
    return 'Cycle du $date, $days';
  }

  @override
  String get signsDaysEarlier => 'Cycle précédent';

  @override
  String get signsDaysLater => 'Cycle suivant';

  @override
  String get signsDaysBleeding => 'Saignement';

  @override
  String get signsDaysLogged => 'Noté';

  @override
  String get signsDaysCycleDay => 'Jour du cycle';

  @override
  String signsDaysDay(int day, String date) {
    return 'Jour $day du cycle, $date';
  }

  @override
  String get signsDaysNothing => 'Rien de noté ce jour-là.';

  @override
  String get signsDaysHint =>
      'Touchez un jour pour voir ce que vous avez noté.';

  @override
  String get signsDaysEmpty =>
      'Rien de noté dans ce cycle pour l\'instant. Les températures, tests d\'ovulation et pertes que vous notez s\'affichent ici jour par jour.';

  @override
  String get signsDaysNoCycle =>
      'Notez le premier jour de vos règles et vos signes s\'aligneront ici par jour du cycle.';

  @override
  String get signsDaysFill =>
      'Plus la marque est pleine, plus votre choix est loin dans la liste : de négatif à positif pour les tests, de sec à blanc d\'œuf pour les pertes.';

  @override
  String get listSeparator => ', ';

  @override
  String get ppGuideEyebrow => 'Le guide de récupération de la semaine';

  @override
  String get ppRead => 'Lire le guide';

  @override
  String get ppMoodTitle => 'Comment vous sentez-vous aujourd\'hui ?';

  @override
  String get ppMoodNote =>
      'Avoir les larmes faciles les deux premières semaines est fréquent et passe en général. Une humeur basse, de l\'anxiété ou un engourdissement qui dure plus de deux semaines mérite d\'être signalé à votre soignant, et vous pouvez en parler plus tôt.';

  @override
  String get ppMoodCrisis =>
      'Si vous avez des pensées de vous faire du mal ou de faire du mal à votre bébé, demandez de l’aide maintenant.';

  @override
  String get ppMoodGuide => 'L\'humeur après la naissance';

  @override
  String get ppPeriodBack => 'Vos règles sont-elles revenues ?';

  @override
  String get ppPeriodBackBody =>
      'femio ne devine pas quand les règles reviennent. Quand les vôtres reviennent, indiquez le premier jour à femio et vos fourchettes de cycle repartent de là.';

  @override
  String get ppPeriodBackAction => 'Mes règles sont revenues';

  @override
  String get ppPeriodBackPick => 'Premier jour de vos règles';

  @override
  String get ppNextGoal => 'Sur quoi femio doit-il vous aider maintenant ?';

  @override
  String get ppBleedingSection => 'Saignements après la naissance';

  @override
  String get ppBleedingNote =>
      'C\'est le saignement de cicatrisation après la naissance, pas des règles. femio le garde hors de vos fourchettes de cycle. Un saignement très abondant ou de gros caillots demandent des soins immédiats.';

  @override
  String get ppWarnMore => 'Voir tous les signes d\'alerte après la naissance';

  @override
  String get ppHadBaby => 'J\'ai accouché';

  @override
  String get ppHadBabyNote =>
      'femio garde votre suivi de grossesse et passe à la vue après la naissance.';

  @override
  String menoNextRange(String range) {
    return 'Si d\'autres règles arrivent, elles pourraient commencer vers $range.';
  }

  @override
  String get menoRangeNote =>
      'Les cycles changent souvent dans les années avant la ménopause, cette fourchette est donc large. La ménopause est retenue après 12 mois sans règles.';

  @override
  String get menoBleedHeading => 'Saignement après un an sans règles';

  @override
  String get menoBleedBody =>
      'Vous avez noté un saignement après 12 mois ou plus sans règles. Un saignement après la ménopause doit toujours être examiné par un médecin, même s\'il n\'arrive qu\'une fois. Prenez rendez-vous rapidement.';

  @override
  String get menoBleedLogNote =>
      'Tout saignement après 12 mois sans règles doit toujours être examiné par un médecin, même une seule fois.';

  @override
  String get menoBleedMore => 'Le saignement après la ménopause';

  @override
  String get patMonthly => 'Jours notés chaque mois';

  @override
  String get visitMedicines => 'Médicaments que je prends';

  @override
  String get gapNoPeriodBody =>
      'Quand vos règles commencent, touchez ce jour dans le calendrier pour le noter. femio montre ensuite quand les suivantes pourraient venir.';

  @override
  String get gapNeedLengthBody =>
      'Vous avez choisi « Je ne sais pas » pour la durée de votre cycle : femio n’a donc encore rien à partir de quoi compter. Ajoutez votre durée habituelle, ou notez vos prochaines règles et femio l’apprendra de vos dates.';

  @override
  String get gapNeedAnotherBody =>
      'Vous avez indiqué que vos cycles varient, ou les écarts notés sont trop longs pour être des cycles. Quand vos prochaines règles commencent, notez-les et femio montrera une plage tirée de vos propres dates.';

  @override
  String get gapPassedTitle => 'La plage indiquée par femio est passée';

  @override
  String get gapPassedBody =>
      'Si vos règles ont commencé, notez-les et femio montrera les suivantes. Si elles ne sont pas venues et qu’une grossesse est possible, un test de grossesse peut vous le dire.';

  @override
  String get absentTitle => 'Vos règles ne sont pas venues depuis un moment';

  @override
  String get absentBody =>
      'Si vous pouvez être enceinte, un test de grossesse est la première étape. Après 3 mois sans règles, pensez à consulter un professionnel de santé. Si vos cycles étaient déjà irréguliers, les recommandations parlent de 6 mois. Consultez plus tôt si des symptômes vous inquiètent ou si vous ne vous sentez pas bien.';

  @override
  String get absentSource =>
      'Source : ASRM, Current evaluation of amenorrhea (2024).';

  @override
  String get gapAddLength => 'Ajouter ma durée de cycle habituelle';

  @override
  String get gapSaveLength => 'Enregistrer';

  @override
  String get upcomingPeriodsOnlyNextStated =>
      'Seules les prochaines règles sont affichées, car vous avez indiqué que vos cycles sont irréguliers.';

  @override
  String calendarNextPeriodLink(String range) {
    return 'Prochaines règles : $range';
  }

  @override
  String get aiChipNano => 'Gemini Nano · sur ce téléphone';

  @override
  String get aiChipRules => 'Sur ce téléphone · sans IA';

  @override
  String get aiChipOff => 'IA désactivée · règles et guides actifs';

  @override
  String get aiChipCloud => 'Cloud boost activé';

  @override
  String get aiChipHint =>
      'Comment fonctionne l’IA de femio. Ouvre les réglages de l’assistant.';

  @override
  String get tipsOrderedNano =>
      'Mis en ordre par Gemini Nano sur ce téléphone, à partir de votre journal. Chaque conseil est une phrase relue, avec sa source.';

  @override
  String get sayItCheckedNano =>
      'Gemini Nano, sur ce téléphone, a lu vos mots aussi et n’a rien trouvé à ajouter.';

  @override
  String get visitOrderedNano =>
      'Mises en ordre par Gemini Nano sur ce téléphone.';

  @override
  String get settingsStageTitle => 'Ce que femio suit pour vous';

  @override
  String get settingsStageSub =>
      'Changez d’étape, de date prévue d’accouchement ou vos réponses sur le cycle. Tout ce que vous avez noté est conservé.';

  @override
  String get saveFailedTitle => 'Non enregistré sur ce téléphone';

  @override
  String get saveFailedBody =>
      'Votre dernière modification n\'a pas pu être enregistrée. Vos données précédentes sont intactes. Libérez de l\'espace sur le téléphone, puis réessayez.';

  @override
  String get saveFailedRetry => 'Réessayer';

  @override
  String stageNow(String stage) {
    return 'En ce moment : $stage';
  }

  @override
  String get stageChange => 'Changer';

  @override
  String get stageEditAnswers => 'Modifier mes réponses';

  @override
  String get stageAfterBirth => 'Après la naissance';

  @override
  String stageWithBreastfeeding(String stage) {
    return '$stage · allaitement';
  }

  @override
  String get endedAction => 'Ma grossesse s\'est arrêtée';

  @override
  String get endedTitle => 'Quand votre grossesse s\'est-elle arrêtée ?';

  @override
  String get endedNote =>
      'femio arrêtera les fiches de la semaine, le compte à rebours et vos rappels. Tout ce que vous avez noté reste sur votre téléphone.';

  @override
  String get endedCardTitle => 'Nous sommes vraiment désolés';

  @override
  String get endedCardBody =>
      'femio a arrêté les fiches de la semaine, le compte à rebours et vos rappels de saisie, de règles et de rendez-vous, et a gardé tout ce que vous avez noté. Vous pouvez réactiver les rappels dans les Réglages. Quand vos règles reviennent, notez le premier jour : vos fourchettes repartiront de là. Il peut falloir quelques mois pour que les règles se régularisent.';

  @override
  String get endedUrgentTitle => 'Demandez de l\'aide maintenant si';

  @override
  String get endedUrgentBody =>
      'les saignements sont abondants (une serviette trempée peu après l\'avoir mise), vous avez une douleur intense au ventre ou à l\'épaule, ou vous vous sentez faible ou prise de vertiges.';

  @override
  String get endedSource => 'Source : NHS, Miscarriage (2026).';

  @override
  String get feedingTitle => 'J\'allaite';

  @override
  String get feedingSub =>
      'femio affiche ici les guides sur l\'allaitement. Désactivez-le quand vous voulez ; rien n\'est supprimé.';

  @override
  String get feedingGuideFirst => 'Allaitement : les deux premières semaines';

  @override
  String get feedingGuideHelp => 'Quand l\'allaitement ne fonctionne pas';

  @override
  String get chartTitle => 'Courbes';

  @override
  String get chartIntro =>
      'femio dessine vos propres mesures à partir de votre dossier, aux dates où elles ont eu lieu. Il ne dit jamais ce qu\'un chiffre signifie : c\'est à voir avec votre soignant.';

  @override
  String get chartEmptyHeading => 'Pas encore de courbe';

  @override
  String get chartEmptyBody =>
      'Une courbe apparaît dès que vous avez enregistré au moins deux mesures de la même chose dans la même unité, comme la tension, la glycémie ou une analyse. Ajoutez-les depuis Mon dossier.';

  @override
  String get chartNote =>
      'Les unités sont affichées exactement comme vous les avez saisies et ne sont jamais converties. Touchez une mesure pour la corriger.';

  @override
  String get chartKindBloodPressure => 'Tension artérielle';

  @override
  String get chartKindGlucose => 'Glycémie';

  @override
  String get chartFieldSystolic => 'Chiffre du haut (systolique)';

  @override
  String get chartFieldDiastolic => 'Chiffre du bas (diastolique)';

  @override
  String get chartFieldPulse => 'Pouls, battements par minute (facultatif)';

  @override
  String get chartFieldContext => 'Moment de la mesure';

  @override
  String get chartContextFasting => 'À jeun';

  @override
  String get chartContextAfterMeal => 'Après un repas';

  @override
  String get chartContextOther => 'Autre moment';

  @override
  String get chartNeedNumber => 'Saisissez un nombre.';

  @override
  String get chartNeedUnit => 'Choisissez l\'unité affichée par votre lecteur.';

  @override
  String get chartBpLegend =>
      'Points pleins : chiffre du haut. Anneaux : chiffre du bas.';

  @override
  String get chartBandNote =>
      'La bande claire est la plage imprimée sur votre compte rendu d\'analyse.';

  @override
  String chartReadingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesures',
      one: '1 mesure',
    );
    return '$_temp0';
  }

  @override
  String chartSemantics(String title, int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesures',
      one: '1 mesure',
    );
    return '$title : $_temp0, du $from au $to';
  }

  @override
  String get medMonthHeading => 'Vue du mois';

  @override
  String get medMonthPrevious => 'Mois précédent';

  @override
  String get medMonthNext => 'Mois suivant';

  @override
  String get medMonthTaken => 'Prise';

  @override
  String get medMonthPartly => 'Partiellement prise';

  @override
  String get medMonthNotTaken => 'Non prise';

  @override
  String get medMonthNotMarked => 'Non marquée';

  @override
  String medMonthCellSemantics(String day, String status) {
    return '$day : $status';
  }

  @override
  String medMonthCount(int taken, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$planned jours prévus',
      one: '$planned jour prévu',
    );
    return 'Toutes les doses prévues marquées prises : $taken sur $_temp0.';
  }

  @override
  String get medMonthCountNone =>
      'Aucune dose prévue à compter ce mois-ci pour l\'instant.';

  @override
  String medMonthCountAsNeeded(int taken) {
    String _temp0 = intl.Intl.pluralLogic(
      taken,
      locale: localeName,
      other: 'Vous avez marqué une dose sur $taken jours ce mois-ci.',
      one: 'Vous avez marqué une dose sur 1 jour ce mois-ci.',
      zero: 'Vous n\'avez marqué aucune dose ce mois-ci.',
    );
    return '$_temp0';
  }

  @override
  String get chatAttachKept => 'Conservé dans Mes documents sur ce téléphone';

  @override
  String get chatAttachRemove => 'Retirer';

  @override
  String chatReadMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres',
      one: 'et 1 autre',
    );
    return '$_temp0';
  }

  @override
  String chatReadTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'femio a lu $count éléments de votre fichier',
      one: 'femio a lu 1 élément de votre fichier',
    );
    return '$_temp0';
  }

  @override
  String get chatReadSave => 'Vérifier et enregistrer dans mon dossier';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatAttachTitle =>
      'Ajouter un compte rendu, une ordonnance ou un résultat';

  @override
  String get chatAttachGallery => 'Photothèque';

  @override
  String get chatAttachWhy =>
      'femio lit les comptes rendus, ordonnances et résultats d’analyses, puis répond à partir de sources fiables. Elle n’évalue pas les photos du corps.';

  @override
  String attachUpTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jusqu’à $count à la fois',
      one: 'Un à la fois',
    );
    return '$_temp0';
  }

  @override
  String attachFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous pouvez ajouter jusqu’à $count fichiers à la fois.',
      one: 'Vous pouvez ajouter un fichier à la fois.',
    );
    return '$_temp0';
  }

  @override
  String get chatAboutAttachment => 'Que dit ce document ?';

  @override
  String get chatReading => 'Lecture de votre fichier…';

  @override
  String get chatAttachNoAi =>
      'Ce téléphone n’a pas d’IA capable de lire les images, donc femio n’a pas pu lire votre fichier. Il est conservé dans Mes documents, et vous pouvez saisir les résultats.';

  @override
  String get chatAttachNothing =>
      'femio n’a trouvé aucun compte rendu, ordonnance ou résultat dans ce fichier. Elle n’évalue pas les photos du corps ; votre soignant le peut.';

  @override
  String get chatNew => 'Nouvelle discussion';

  @override
  String get chatFollowUpHint => 'Posez une autre question…';

  @override
  String get chatStarterAttach =>
      'Poser une question sur un compte rendu ou un résultat';

  @override
  String get chatStarterPeriod =>
      'Qu’est-ce qui soulage les crampes de règles ?';

  @override
  String get chatStarterTtc => 'Quand se situe la période fertile ?';

  @override
  String get chatStarterPregnant =>
      'Qu’est-ce qui soulage les brûlures d’estomac pendant la grossesse ?';

  @override
  String get chatStarterPostpartum =>
      'Qu’est-ce qui soulage les mamelons douloureux pendant l’allaitement ?';

  @override
  String get chatStarterMenopause =>
      'Qu’est-ce qui soulage les bouffées de chaleur ?';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get chatUploadButton => 'Ajouter une photo ou un rapport';

  @override
  String get chatLogButton => 'Noter comment je me sens';

  @override
  String get aiModeChipOff => 'IA désactivée';

  @override
  String get aiModeChipPhone => 'IA sur ce téléphone';

  @override
  String get aiModeChipCloud => 'IA + Cloud boost';

  @override
  String get aiModeChipTip =>
      'Choisir : IA désactivée, sur ce téléphone ou avec Cloud boost';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeSystem => 'Automatique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsLicences => 'Licences open source';

  @override
  String get assistantOnDeviceNeedsUpdate =>
      'Ce téléphone prend en charge Gemini Nano, mais le service d\'IA d\'Android doit d\'abord être mis à jour depuis Google Play. En attendant, femio répond à partir de ses sources fiables, et Cloud boost peut les résumer.';

  @override
  String get askNanoNeedsUpdate =>
      'Gemini Nano nécessite une mise à jour du service d\'IA d\'Android sur ce téléphone (Réglages → Assistant → Mettre à jour le service d\'IA). En attendant, femio affiche les sources fiables mot pour mot.';

  @override
  String get aicoreUpdateButton => 'Mettre à jour le service d\'IA';

  @override
  String get chatAskHint => 'Écrivez votre question de santé';

  @override
  String get calendarDayStateToday => 'aujourd\'hui';

  @override
  String get calendarDayStatePeriod => 'règles notées';

  @override
  String get calendarDayStateSpotting => 'spotting noté';

  @override
  String get calendarDayStateFertile => 'fenêtre fertile';

  @override
  String get calendarDayStateOvulation => 'ovulation probable';

  @override
  String get calendarDayStatePredicted => 'règles prévues';

  @override
  String get calendarDayStatePossible => 'règles possibles';

  @override
  String get calendarDayStateLogged => 'symptômes notés';

  @override
  String get learnFilterForYou => 'Pour vous';

  @override
  String get learnFilterTtc => 'Projet de bébé';

  @override
  String get learnFilterPregnancy => 'Grossesse';

  @override
  String get learnFilterCycles => 'Cycles';

  @override
  String get learnFilterConditions => 'Affections';

  @override
  String get learnFilterAfterBirth => 'Après la naissance';

  @override
  String get learnFilterNewborn => 'Nouveau-né';

  @override
  String get learnFilterTeens => 'Adolescentes';

  @override
  String get learnFilterMenopause => 'Ménopause';

  @override
  String get learnFiltersLabel => 'Filtrer les guides par sujet';

  @override
  String get learnSearchClear => 'Effacer la recherche';

  @override
  String learnReadMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min de lecture',
      one: '1 min de lecture',
    );
    return '$_temp0';
  }

  @override
  String get logPickDateHelp => 'Choisissez un jour à noter';

  @override
  String get askStartersTitle => 'Essayez de demander';

  @override
  String get chatStarterPeriod2 =>
      'Combien de temps durent des règles normales ?';

  @override
  String get chatStarterPeriod3 =>
      'Qu’est-ce qui soulage le syndrome prémenstruel ?';

  @override
  String get chatStarterTtc2 =>
      'À quoi sert l’acide folique avant une grossesse ?';

  @override
  String get chatStarterTtc3 => 'Quand faire un test de grossesse ?';

  @override
  String get chatStarterPregnant2 =>
      'Quels aliments éviter pendant la grossesse ?';

  @override
  String get chatStarterPregnant3 =>
      'Quelle activité physique est sûre pendant la grossesse ?';

  @override
  String get chatStarterPostpartum2 =>
      'Comment mieux dormir avec un nouveau-né ?';

  @override
  String get chatStarterPostpartum3 =>
      'Quand les règles reviennent-elles après l’accouchement ?';

  @override
  String get chatStarterMenopause2 =>
      'Qu’est-ce qui aide à dormir pendant la ménopause ?';

  @override
  String get chatStarterMenopause3 => 'Comment garder des os solides ?';

  @override
  String get homeSectionTitle => 'Votre santé, au même endroit';

  @override
  String homeRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments enregistrés',
      one: '1 élément enregistré',
    );
    return '$_temp0';
  }

  @override
  String get homeRecordEmpty =>
      'Visites, résultats, médicaments et documents, gardés sur ce téléphone. Ajoutez le premier.';

  @override
  String homeChartsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count graphiques prêts',
      one: '1 graphique prêt',
    );
    return '$_temp0';
  }

  @override
  String homeChartsEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Un graphique apparaît dès que vous avez $count mesures de la même chose, comme la tension, la glycémie ou le poids.',
      one: 'Un graphique apparaît dès que vous avez une mesure, comme la tension, la glycémie ou le poids.',
    );
    return '$_temp0';
  }

  @override
  String homeMedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
    );
    return '$_temp0';
  }

  @override
  String get homeMedsEmpty =>
      'Ajoutez un médicament pour recevoir des rappels aux heures que vous choisissez.';

  @override
  String homeVisitHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votre résumé, prêt pour votre prochaine visite.',
      one: 'Votre résumé, prêt pour votre prochaine visite.',
      zero: 'Une page avec vos cycles et vos questions, à apporter à votre professionnel de santé.',
    );
    return '$_temp0';
  }

  @override
  String get redFlagsLead => 'Consultez sans attendre en cas de :';

  @override
  String get redFlagsWhere =>
      'Contactez votre maternité ou les services d\'urgence locaux. Si vous ne les joignez pas, rendez-vous aux urgences les plus proches.';
}
