import 'package:flutter/material.dart';

import 'app_strings.dart';

class AppStringsDe extends AppStrings {
  const AppStringsDe() : super(const Locale('de'));

  @override
  String get appTitle => 'Stimmungskalender';
  @override
  String get notificationChannelName => 'Tägliche Stimmungserinnerung';
  @override
  String get notificationChannelDescription =>
      'Tägliche Erinnerung, um deine Stimmung zu erfassen';
  @override
  String get reminderNotificationTitle => 'Wie fühlst du dich heute?';
  @override
  String get reminderNotificationBody =>
      'Tippe, um deine heutige Stimmung zu erfassen.';
  @override
  String get moodLoading => 'Deine Stimmung für diesen Tag wird geladen...';
  @override
  String get moodQuestion => 'Wie fühlst du dich heute?';
  @override
  String selectedMood(String moodLabel, int index, int total) =>
      'Stimmungsoption $moodLabel, ${index + 1} von $total';
  @override
  String get save => 'Speichern';
  @override
  String get saveMoodButtonLabel => 'Stimmungseintrag speichern';
  @override
  String get moodGridButtonLabel => 'Alle Stimmungen anzeigen';
  @override
  String get moodGridTitle => 'Alle Stimmungen';
  @override
  String get previousMoodLabel => 'Vorherige Stimmung';
  @override
  String get nextMoodLabel => 'Nächste Stimmung';
  @override
  String get savingMood => 'Deine Stimmung wird gespeichert...';
  @override
  String get saveMoodError =>
      'Wir konnten deine Stimmung gerade nicht speichern. Bitte versuche es erneut.';
  @override
  String get loadingMonthError =>
      'Wir konnten diesen Monat nicht laden. Bitte versuche es erneut.';
  @override
  String get retry => 'Erneut versuchen';
  @override
  String get summaryLoadError => 'Wir konnten die Monatsübersicht nicht laden.';
  @override
  String get loadingSummary => 'Monatsübersicht wird geladen...';
  @override
  String get emptySummary =>
      'Diesen Monat noch keine Einträge. Beginne mit dem Erfassen, um deine Übersicht zu sehen.';
  @override
  String get monthlyAverage => 'Häufigste Stimmung';
  @override
  String moodRepresentsMonth(String monthName) =>
      'Stimmung, die du im $monthName am häufigsten erfasst hast';
  @override
  String get bestStreak => 'Beste Serie';
  @override
  String streakText(int days) =>
      '$days Tag${days == 1 ? '' : 'e'} in Folge erfasst';
  @override
  String summaryTitle(String monthName) => 'Übersicht für $monthName';
  @override
  String get openCalendarTooltip => 'Kalender öffnen';
  @override
  String get calendarTitle => 'Kalender';
  @override
  String get openMoodPickerTooltip => 'Stimmungsauswahl öffnen';
  @override
  String get previousMonthTooltip => 'Vorheriger Monat';
  @override
  String get nextMonthTooltip => 'Nächster Monat';
  @override
  String get reminderSheetTitle => 'Tägliche Erinnerungen';
  @override
  String get reminderSheetDescription =>
      'Wähle, ob Erinnerungen aktiv sind und welche Uhrzeit am besten zu dir passt.';
  @override
  String get reminderEnabledTitle => 'Tägliche Erinnerungen aktivieren';
  @override
  String get reminderEnabledSubtitle =>
      'Tägliche Benachrichtigung ein- oder ausschalten';
  @override
  String get reminderTimeTitle => 'Erinnerungszeit';
  @override
  String get rateAppTitle => 'Mood Calendar bewerten';
  @override
  String get rateAppSemanticLabel => 'Mood Calendar im App Store bewerten';
  @override
  String get settingsTitle => 'Einstellungen';
  @override
  String get openSettingsTooltip => 'Einstellungen öffnen';
  @override
  String get settingsAboutSection => 'Hilfe & Info';
  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';
  @override
  String get privacyPolicySemanticLabel =>
      'Datenschutzerklärung im Browser öffnen';
  @override
  String get appVersionTitle => 'Version';
  @override
  String get privacyLinkFailed =>
      'Der Link konnte nicht geöffnet werden. Bitte versuche es später erneut.';
  @override
  String get settingsSaveFailed =>
      'Die Einstellungen konnten nicht gespeichert werden. Bitte versuche es erneut.';
  @override
  String get settingsDataSection => 'Deine Daten';
  @override
  String get usageAnalyticsTitle => 'Anonyme Nutzungsdaten teilen';
  @override
  String get usageAnalyticsSubtitle =>
      'Hilft uns zu verstehen, wie viele Menschen die App nutzen. Deine Stimmungen und Notizen sind nie enthalten.';
  @override
  String get exportHistoryTitle => 'Verlauf exportieren';
  @override
  String get exportHistorySemanticLabel =>
      'Exportiere deinen Stimmungsverlauf als Datei';
  @override
  String get exportHistoryEmpty =>
      'Es gibt noch keinen Verlauf zum Exportieren.';
  @override
  String get exportingHistory => 'Dein Verlauf wird exportiert...';
  @override
  String get historyExportFailed =>
      'Wir konnten deinen Verlauf gerade nicht exportieren. Bitte versuche es erneut.';

  @override
  String get importHistoryTitle => 'Verlauf importieren';
  @override
  String get importHistorySemanticLabel =>
      'Eine aus Mood Calendar exportierte Verlaufsdatei importieren';
  @override
  String get importingHistory => 'Dein Verlauf wird importiert...';
  @override
  String get importSummaryTitle => 'Verlauf importieren';
  @override
  String importSummaryNew(int count) => 'Neue Einträge: $count';
  @override
  String importSummaryNotes(int count) => 'Notizen, die ergänzt werden: $count';
  @override
  String importSummaryKept(int count) =>
      'Bleiben auf diesem Gerät unverändert: $count';
  @override
  String importSummarySkipped(int count) => 'Nicht importierbar: $count';
  @override
  String get importConfirmButton => 'Importieren';
  @override
  String importDone(int added, int notes) =>
      'Import abgeschlossen. Neue Einträge: $added. Ergänzte Notizen: $notes.';
  @override
  String get importNothingNew => 'Es gibt nichts Neues zu importieren.';
  @override
  String get importInvalidFile =>
      'Diese Datei ist kein gültiger Mood-Calendar-Verlauf.';
  @override
  String get importNewerVersion =>
      'Diese Datei stammt aus einer neueren Version. Aktualisiere Mood Calendar, um sie zu importieren.';
  @override
  String get importFailed =>
      'Wir konnten deinen Verlauf gerade nicht importieren. Bitte versuche es erneut.';
  @override
  String calendarDayLabel({
    required String formattedDate,
    String? moodLabel,
    required bool isFutureDate,
  }) {
    if (isFutureDate) {
      return '$formattedDate, zukünftiges Datum nicht verfügbar';
    }
    if (moodLabel == null) {
      return '$formattedDate, keine Stimmung erfasst';
    }
    return '$formattedDate, erfasste Stimmung: $moodLabel';
  }

  @override
  String get monthlyChartSemantics => 'Monatliche Stimmungsgrafik';
  @override
  String monthlyAverageSemantics(String moodLabel) =>
      'Häufigste Stimmung: $moodLabel';
  @override
  String bestStreakSemantics(int days) => 'Beste Serie: $days Tage';

  @override
  List<String> get monthNames => const [
        'Januar',
        'Februar',
        'März',
        'April',
        'Mai',
        'Juni',
        'Juli',
        'August',
        'September',
        'Oktober',
        'November',
        'Dezember',
      ];

  @override
  String formatFullDate(DateTime date) =>
      '${date.day}. ${monthNames[date.month - 1]} ${date.year}';

  @override
  List<String> get weekdayInitials => const ['M', 'D', 'M', 'D', 'F', 'S', 'S'];

  @override
  String get noteButtonLabel => 'Notiz';

  @override
  String get noteSheetTitle => 'Tagesnotiz';

  @override
  String get noteSheetDoneButton => 'Fertig';

  @override
  String get noteSheetPlaceholder => 'Erzähl mir von deinem Tag...';

  // Premium (suscripción)
  @override
  String get premiumTitle => 'Premium';
  @override
  String get openPremiumTooltip => 'Premium öffnen';
  @override
  String get premiumHeadline => 'Alle Premium-Stimmungen freischalten';
  @override
  String get premiumSubheadline =>
      'Wähle mit dem ganzen Katalog genau, wie du dich fühlst.';
  @override
  String get premiumMoodsTitle => 'Premium-Stimmungen';
  @override
  String get weeklyPlanLabel => 'Wöchentlich';
  @override
  String get monthlyPlanLabel => 'Monatlich';
  @override
  String get annualPlanLabel => 'Jährlich';
  @override
  String get weekUnit => 'Woche';
  @override
  String get monthUnit => 'Monat';
  @override
  String get yearUnit => 'Jahr';
  @override
  String get bestValueLabel => 'Bestes Angebot';
  @override
  String savePercentLabel(int percent) => 'Spare $percent %';
  @override
  String get startTrialButtonLabel => '3 Tage kostenlos testen';
  @override
  String subscribeButtonLabel(String price) => 'Abonnieren · $price';
  @override
  String subscriptionLegalTrial(String price, String unit, String store) =>
      '3 Tage kostenlos, danach $price pro $unit. Verlängert sich automatisch, wenn du nicht mindestens 24 Stunden vor Ende des Zeitraums kündigst. Verwalte oder kündige jederzeit in den Abo-Einstellungen von $store.';
  @override
  String subscriptionLegalPaid(String price, String unit, String store) =>
      '$price pro $unit. Verlängert sich automatisch, wenn du nicht mindestens 24 Stunden vor Ende des Zeitraums kündigst. Verwalte oder kündige jederzeit in den Abo-Einstellungen von $store.';
  @override
  String get termsLinkLabel => 'Nutzungsbedingungen';
  @override
  String get privacyLinkLabel => 'Datenschutzerklärung';
  @override
  String get premiumActiveTitle => 'Premium ist aktiv';
  @override
  String premiumPlanLine(String plan) => 'Abo: $plan';
  @override
  String premiumRenewsOn(String date) => 'Verlängert sich am $date';
  @override
  String premiumTrialEndsOn(String date) =>
      'Die kostenlose Testphase endet am $date';
  @override
  String premiumEndsOn(String date) => 'Endet am $date';
  @override
  String get manageSubscriptionButtonLabel => 'Abo verwalten';
  @override
  String get closeLabel => 'Schließen';
  @override
  String planCardSemanticLabel(String plan, String priceLine) =>
      'Abo $plan, $priceLine';

  // Shop / Paywall
  @override
  String get storeLoading => 'Shop wird geladen...';
  @override
  String get storeLoadError =>
      'Wir konnten den Shop gerade nicht laden. Bitte versuche es erneut.';
  @override
  String get storeRetry => 'Erneut versuchen';
  @override
  String get moodUnlockedLabel => 'Freigeschaltet';
  @override
  String get restorePurchasesButtonLabel => 'Käufe wiederherstellen';
  @override
  String get restoringPurchases => 'Deine Käufe werden wiederhergestellt...';
  @override
  String get restoreSuccessMessage => 'Deine Käufe wurden wiederhergestellt.';
  @override
  String get purchaseSuccessMessage => 'Kauf abgeschlossen. Viel Spaß!';
  @override
  String get purchaseCancelledMessage => 'Kauf abgebrochen.';
  @override
  String get purchaseNetworkErrorMessage =>
      'Keine Internetverbindung. Bitte versuche es erneut.';
  @override
  String get purchaseProductUnavailableMessage =>
      'Dieser Artikel ist gerade nicht verfügbar.';
  @override
  String get purchaseUnknownErrorMessage =>
      'Bei deinem Kauf ist etwas schiefgelaufen. Bitte versuche es erneut.';
  @override
  String get continueLabel => 'Weiter';
  @override
  String get cancelLabel => 'Abbrechen';

  @override
  Map<String, String> get moodNames => const {
        'happy': 'Glücklich',
        'calm': 'Ruhig',
        'neutral': 'Neutral',
        'sad': 'Traurig',
        'angry': 'Wütend',
        'anxious': 'Ängstlich',
        'brave': 'Mutig',
        'confident': 'Selbstbewusst',
        'romantic': 'Romantisch',
        'shy': 'Schüchtern',
        'affectionate': 'Zärtlich',
        'hugging': 'Umarmend',
        'laughing': 'Lachend',
        'sleepy': 'Schläfrig',
        'sick': 'Krank',
        'hurt': 'Verletzt',
        'crying': 'Weinend',
        'scared': 'Verängstigt',
        'stressed': 'Gestresst',
      };

  @override
  String get categoryPositive => 'Positiv';
  @override
  String get categoryPeaceful => 'Friedlich';
  @override
  String get categoryNeutral => 'Neutral';
  @override
  String get categoryHard => 'Schwer';
  @override
  String get notePromptPositive => 'Was hat deinen Tag gut gemacht?';
  @override
  String get notePromptNeutral => 'Etwas zum Erinnern';
  @override
  String get notePromptHard => 'Was bereitet dir Sorgen?';
  @override
  String get notePromptEmpty => 'Notiz hinzufügen (optional)';
  @override
  String get noteExistsSemantics => 'Notiz vorhanden';
  @override
  String get greetingMorning => 'Guten Morgen';
  @override
  String get greetingAfternoon => 'Guten Tag';
  @override
  String get greetingEvening => 'Guten Abend';
  @override
  String get remindersBellLabel => 'Erinnerungen';
  @override
  String get moodQuestionPast => 'Wie hast du dich an diesem Tag gefühlt?';
  @override
  String get savedLabel => 'Gespeichert';
  @override
  String savedStreak(int days) =>
      days == 1 ? '1 Tag in Folge' : '$days Tage in Folge';
  @override
  String get todayYouFeel => 'Heute fühlst du dich';
  @override
  String get pastYouFelt => 'An diesem Tag hast du dich gefühlt';
  @override
  String get noNoteYet => 'Noch keine Notiz.';
  @override
  String get editEntryButton => 'Bearbeiten';
  @override
  String get forgotYesterdayPrefix => 'Gestern vergessen?';
  @override
  String get forgotYesterdayAction => 'Jetzt eintragen';
  @override
  String categorySectionSemantics(String category) => 'Stimmungen: $category';
  @override
  String moodCellSemantics(String mood, String category) => '$mood, $category';
  @override
  String lockedMoodSemantics(String mood, String category) =>
      '$mood, $category, gesperrt, Premium';
  @override
  String get tabCalendar => 'Kalender';
  @override
  String get tabInsights => 'Insights';
  @override
  String get tabLog => 'Eintrag';
  @override
  String get tabSettings => 'Einstellungen';
  @override
  String get insightsEmptyTitle => 'Hier erscheinen deine Insights';
  @override
  String get insightsEmptyBody =>
      'Trage ein paar Tage ein, und wir zeigen dir, wie es dir ging.';

  @override
  String get sectionPremium => 'Premium';
  @override
  String get sectionReminders => 'Erinnerungen';
  @override
  String get sectionPrivacyData => 'Datenschutz und Daten';
  @override
  String get sectionAppearance => 'Darstellung';
  @override
  String get sectionHelp => 'Hilfe';
  @override
  String get getPremiumTitle => 'Premium holen';
  @override
  String get getPremiumDetail =>
      'Insights, geschützte Notizen und ausdrucksstarke Stimmungen';
  @override
  String get premiumActiveRowTitle => 'Premium · Aktiv';
  @override
  String get themeTitle => 'Design';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Hell';
  @override
  String get themeDark => 'Dunkel';
  @override
  String themeRowSemantics(String current) => 'Design, $current';
  @override
  String get sendFeedbackTitle => 'Feedback senden';
  @override
  String get sendFeedbackSemanticLabel => 'Feedback per E-Mail senden';
  @override
  String get termsTitle => 'Nutzungsbedingungen';
  @override
  String get termsSemanticLabel => 'Nutzungsbedingungen im Browser öffnen';
  @override
  String get restorePurchasesRowSemantics => 'Käufe wiederherstellen';

  @override
  String get paywallTitle => 'Verstehe, wie du dich fühlst';
  @override
  String get paywallBenefitInsights =>
      'Insights und Year in Pixels mit 90- und 365-Tage-Trends';
  @override
  String get paywallBenefitNotes => 'Notizen mit Biometrie geschützt';
  @override
  String paywallBenefitMoods(String a, String b, String c) =>
      'Ausdrucksstarke Stimmungen: $a, $b, $c und mehr';
  @override
  String get trialFreeLabel => '3 Tage gratis';
  @override
  String get trialTimelineToday => 'Heute · Voller Premium-Zugang';
  @override
  String trialTimelineCharge(String date, String price) =>
      '$date · Erste Abbuchung von $price';

  @override
  String get calendarViewYearTooltip => 'Jahr ansehen';
  @override
  String get chooseMonthYearLabel => 'Monat und Jahr wählen';
  @override
  String get previousYearTooltip => 'Vorheriges Jahr';
  @override
  String get nextYearTooltip => 'Nächstes Jahr';
  @override
  String get monthSoFarTitle => 'Dein Monat bis jetzt';
  @override
  String categoryShareLabel(String category, int percent) =>
      '$category $percent %';
  @override
  String categoryDistributionSemantics(String shares) =>
      'Stimmungskategorien in diesem Monat: $shares';
  @override
  String get currentStreakTitle => 'Aktuelle Serie';
  @override
  String streakDaysUnit(int days) => days == 1 ? 'Tag' : 'Tage';
  @override
  String currentStreakSemantics(int days) =>
      "Aktuelle Serie: $days ${days == 1 ? 'Tag' : 'Tage'}";
  @override
  String dayDetailCategoryAndTime(String category, String time) =>
      '$category · eingetragen um $time';
  @override
  String get dayDetailNoteTitle => 'Notiz';
  @override
  String dayDetailSemantics(String date) => 'Details für $date';

  @override
  String insightsMonthTitle(String monthName) => 'Zusammenfassung $monthName';
  @override
  String insightsEntriesCount(int count) =>
      "$count ${count == 1 ? 'Eintrag' : 'Einträge'}";
  @override
  String get trendTitle => 'Verlauf';
  @override
  String trendRangeChip(int days) => '$days T';
  @override
  String trendRangeLabel(int days) => 'Letzte $days Tage';
  @override
  String trendChartSemantics(int days, int entries, String category) =>
      'Stimmungsverlauf, letzte $days Tage, $entries Einträge, meist $category';
  @override
  String get insightsNotEnoughTitle => 'Noch nicht genug Daten';
  @override
  String get insightsNotEnoughBody =>
      'Trage noch ein paar Tage ein, um das zu sehen.';
  @override
  String get weekdayTitle => 'Stimmung nach Wochentag';
  @override
  List<String> get weekdayLongNames => const [
        'Montag',
        'Dienstag',
        'Mittwoch',
        'Donnerstag',
        'Freitag',
        'Samstag',
        'Sonntag'
      ];
  @override
  String weekdayBarSemantics(String weekday, String category) =>
      '$weekday: meist $category';
  @override
  String weekdayNoDataSemantics(String weekday) =>
      '$weekday: zu wenige Einträge';
  @override
  String yearInPixelsTitle(int year) => 'Jahr in Pixeln · $year';
  @override
  String yearInPixelsSemantics(int year, int logged) =>
      "Jahr in Pixeln $year: $logged ${logged == 1 ? 'Tag' : 'Tage'} eingetragen";
  @override
  String get seeWithPremium => 'Mit Premium ansehen';
  @override
  String lockedCardSemantics(String title) =>
      '$title. Gesperrt. Mit Premium ansehen';
  @override
  String get tagMoodTitle => 'Tags und Stimmung';
  @override
  String tagMoodHeading(String tag, int days) =>
      "$tag · $days ${days == 1 ? 'Tag' : 'Tage'}";
  @override
  String get tagMoodWithLabel => 'Tage mit';
  @override
  String get tagMoodWithoutLabel => 'Tage ohne';
  @override
  String tagMoodSemantics(
    String tag,
    int days,
    String withShares,
    String withoutShares,
  ) =>
      "$tag, $days ${days == 1 ? 'Tag' : 'Tage'}. "
      '$tagMoodWithLabel: $withShares. $tagMoodWithoutLabel: $withoutShares';
  @override
  String get tagMoodNotEnoughBody =>
      'Trage mehr Tage mit Tags ein, um sie zu vergleichen.';
  @override
  String get tagMoodLockedSemantics =>
      '$tagMoodTitle. $tagsLockedLabel. Doppeltippen zum Entsperren';

  @override
  String get onboardingSkip => 'Überspringen';
  @override
  String onboardingStepLabel(int step) => "Schritt $step von 4";
  @override
  String get onboardingWelcomeTitle =>
      'Halte in 5 Sekunden am Tag fest, wie du dich fühlst';
  @override
  String get onboardingWelcomeBody =>
      'Ein Tipp pro Tag, und mit der Zeit siehst du, was dir guttut.';
  @override
  String get onboardingGetStarted => 'Los geht’s';
  @override
  String get onboardingTimeTitle => 'Wann möchtest du einchecken?';
  @override
  String get onboardingTimeBody =>
      'Die meisten tun es abends, wenn der Tag ausklingt.';
  @override
  String get onboardingMorning => 'Morgens';
  @override
  String get onboardingAfternoon => 'Nachmittags';
  @override
  String get onboardingNight => 'Abends';
  @override
  String onboardingTimeSuggestionSemantics(String name, String time) =>
      "$name, $time";
  @override
  String onboardingTimePickerSemantics(String time) =>
      "Uhrzeit der Erinnerung: $time";
  @override
  String get onboardingReminderTitle => 'Eine Erinnerung am Tag, mehr nicht';
  @override
  String get onboardingReminderBody =>
      'Tippe auf die Mitteilung, um deine Stimmung in Sekunden festzuhalten.';
  @override
  String get onboardingTurnOnReminder => 'Erinnerung aktivieren';
  @override
  String get onboardingNotNow => 'Nicht jetzt';
  @override
  String get onboardingLogTitle => 'Wie fühlst du dich gerade?';
  @override
  String get onboardingLogBody =>
      'Wähle das Passendste. Du kannst es später ändern.';
  @override
  String get onboardingSaveFirstDay => 'Meinen ersten Tag speichern';
  @override
  String get onboardingDayOneTitle => 'Tag 1 deines Kalenders';
  @override
  String onboardingDayOneToday(String mood) => "Heute: $mood";
  @override
  String get onboardingCalendarPreviewSemantics =>
      'Vorschau eines Kalenders voller Stimmungen';
  @override
  String get reminderPermissionDenied =>
      'Mitteilungen sind für Mood Calendar ausgeschaltet. Aktiviere sie in den Geräteeinstellungen, um die Erinnerung zu erhalten.';
  @override
  String get noteLockTitle => 'Notizen sperren';
  @override
  String get noteLockSubtitle => 'Biometrie oder Gerätecode';
  @override
  String get noteLockNeedsPasscodeSubtitle =>
      'Richte einen Code auf deinem Gerät ein, um die Sperre zu nutzen';
  @override
  String get noteLockNeedsPasscodeMessage =>
      'Richte zuerst einen Code oder Biometrie auf deinem Gerät ein, um deine Notizen zu sperren.';
  @override
  String get noteLockProBadge => 'Pro';
  @override
  String get noteLockedLabel => 'Notiz gesperrt';
  @override
  String get tagsPill => 'Tags';
  @override
  String tagsPillWithCount(int count) => 'Tags · $count';

  @override
  String tagsUsage(int day, int limit) =>
      '$day von $limit Tags für diesen Tag';

  @override
  String tagsDayFullNotice(int limit) =>
      'Dieser Tag hat schon $limit Tags. Entferne einen, um einen neuen hinzuzufügen.';

  @override
  String get tagsUnsavedHint =>
      'Tags werden mit dem Tag gespeichert. Tippe auf Speichern, um sie zu behalten.';
  @override
  String get tagsSheetTitle => 'Tags für diesen Tag';
  @override
  String get tagsNewHint => 'Neuer Tag';
  @override
  String get tagsSuggestions => 'Vorschläge';
  @override
  String get tagsDone => 'Fertig';
  @override
  String get tagsEdit => 'Bearbeiten';
  @override
  String get tagsRename => 'Umbenennen';
  @override
  String get tagsDelete => 'Löschen';
  @override
  String get tagsRenameTitle => 'Tag umbenennen';
  @override
  String get tagsMergeAction => 'Zusammenführen';
  @override
  String tagsDays(int count) => count == 1 ? '1 Tag' : '$count Tagen';
  @override
  String tagsDeleteConfirm(String name, int days) =>
      '„$name“ aus ${tagsDays(days)} entfernen? Deine Einträge bleiben erhalten.';
  @override
  String tagsMergeConfirm(String name) =>
      '„$name“ gibt es schon. Zusammenführen?';
  @override
  String get tagsLockedLabel => 'Tags gesperrt';
  @override
  String get tagsPremiumCapsule => 'Mehr Tags mit Premium';
  @override
  String get tagsReasonUnlock => 'Entsperre, um deine Tags zu sehen';
  @override
  List<String> get tagSuggestions => const [
        'Sport',
        'Arbeit',
        'Schlaf',
        'Freunde',
        'Familie',
        'Partner',
        'Kaffee',
        'Draußen',
        'Lernen',
        'Erholung'
      ];
  @override
  String get noteLockedUnlockAction => 'Entsperren';
  @override
  String get noteLockedSemantics =>
      'Notiz gesperrt. Doppeltippen zum Entsperren';
  @override
  String get noteLockReasonUnlock => 'Entsperre deine Notizen';
  @override
  String get noteLockReasonEnable => 'Notizensperre aktivieren';
  @override
  String get noteLockReasonDisable => 'Notizensperre deaktivieren';
  @override
  String get noteLockReasonExport =>
      'Entsperre deine Notizen, um deinen Verlauf zu exportieren';
}
