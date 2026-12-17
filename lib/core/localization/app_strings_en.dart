import 'package:flutter/material.dart';

import 'app_strings.dart';

class AppStringsEn extends AppStrings {
  const AppStringsEn() : super(const Locale('en'));

  @override
  String get appTitle => 'Mood Calendar';
  @override
  String get notificationChannelName => 'Daily Mood Reminder';
  @override
  String get notificationChannelDescription =>
      'Daily reminder to log how you feel';
  @override
  String get reminderNotificationTitle => 'How are you feeling today?';
  @override
  String get reminderNotificationBody => 'Tap to record your mood for today.';
  @override
  String get moodLoading => 'Loading your mood for this day...';
  @override
  String get moodQuestion => 'How are you feeling today?';
  @override
  String selectedMood(String moodLabel, int index, int total) =>
      '$moodLabel mood option, ${index + 1} of $total';
  @override
  String get save => 'Save';
  @override
  String get saveMoodButtonLabel => 'Save mood entry';
  @override
  String get moodGridButtonLabel => 'View all moods';
  @override
  String get moodGridTitle => 'All moods';
  @override
  String get previousMoodLabel => 'Previous mood';
  @override
  String get nextMoodLabel => 'Next mood';
  @override
  String get savingMood => 'Saving your mood...';
  @override
  String get saveMoodError =>
      'We could not save your mood right now. Please try again.';
  @override
  String get loadingMonthError =>
      'We could not load this month. Please try again.';
  @override
  String get retry => 'Retry';
  @override
  String get summaryLoadError => 'We could not load the monthly summary.';
  @override
  String get loadingSummary => 'Loading monthly summary...';
  @override
  String get emptySummary =>
      'No entries this month yet. Start recording to see your summary.';
  @override
  String get monthlyAverage => 'Most frequent mood';
  @override
  String moodRepresentsMonth(String monthName) =>
      'Mood you logged most often in $monthName';
  @override
  String get bestStreak => 'Best streak';
  @override
  String streakText(int days) =>
      '$days day${days == 1 ? '' : 's'} in a row recording your mood';
  @override
  String summaryTitle(String monthName) => '$monthName Summary';
  @override
  String get openCalendarTooltip => 'Open calendar';
  @override
  String get calendarTitle => 'Calendar';
  @override
  String get openMoodPickerTooltip => 'Open mood selection';
  @override
  String get previousMonthTooltip => 'Previous month';
  @override
  String get nextMonthTooltip => 'Next month';
  @override
  String get reminderSheetTitle => 'Daily reminders';
  @override
  String get reminderSheetDescription =>
      'Choose whether reminders are active and what time works best for you.';
  @override
  String get reminderEnabledTitle => 'Enable daily reminders';
  @override
  String get reminderEnabledSubtitle => 'Turn the daily notification on or off';
  @override
  String get reminderTimeTitle => 'Reminder time';
  @override
  String get rateAppTitle => 'Rate Mood Calendar';
  @override
  String get rateAppSemanticLabel => 'Rate Mood Calendar on the App Store';
  @override
  String get settingsTitle => 'Settings';
  @override
  String get openSettingsTooltip => 'Open settings';
  @override
  String get settingsAboutSection => 'Help & About';
  @override
  String get privacyPolicyTitle => 'Privacy policy';
  @override
  String get privacyPolicySemanticLabel =>
      'Open the privacy policy in your browser';
  @override
  String get appVersionTitle => 'Version';
  @override
  String get privacyLinkFailed =>
      'Couldn\'t open the link. Please try again later.';
  @override
  String get settingsSaveFailed =>
      'Couldn\'t save your settings. Please try again.';
  @override
  String get settingsDataSection => 'Your data';
  @override
  String get usageAnalyticsTitle => 'Share anonymous usage data';
  @override
  String get usageAnalyticsSubtitle =>
      'Helps us understand how many people use the app. Your moods and notes are never included.';
  @override
  String get exportHistoryTitle => 'Export history';
  @override
  String get exportHistorySemanticLabel => 'Export your mood history as a file';
  @override
  String get exportHistoryEmpty => 'There\'s no history to export yet.';
  @override
  String get exportingHistory => 'Exporting your history...';
  @override
  String get historyExportFailed =>
      'We could not export your history right now. Please try again.';

  @override
  String get importHistoryTitle => 'Import history';
  @override
  String get importHistorySemanticLabel =>
      'Import a mood history file exported from Mood Calendar';
  @override
  String get importingHistory => 'Importing your history...';
  @override
  String get importSummaryTitle => 'Import history';
  @override
  String importSummaryNew(int count) => 'New entries: $count';
  @override
  String importSummaryNotes(int count) => 'Notes to add: $count';
  @override
  String importSummaryKept(int count) =>
      'Kept as they are on this device: $count';
  @override
  String importSummarySkipped(int count) => 'Can\'t be imported: $count';
  @override
  String get importConfirmButton => 'Import';
  @override
  String importDone(int added, int notes) =>
      'Import complete. New entries: $added. Notes added: $notes.';
  @override
  String get importNothingNew => 'There\'s nothing new to import.';
  @override
  String get importInvalidFile =>
      'That file isn\'t a valid Mood Calendar history.';
  @override
  String get importNewerVersion =>
      'This file comes from a newer version. Update Mood Calendar to import it.';
  @override
  String get importFailed =>
      'We could not import your history right now. Please try again.';
  @override
  String calendarDayLabel({
    required String formattedDate,
    String? moodLabel,
    required bool isFutureDate,
  }) {
    if (isFutureDate) {
      return '$formattedDate, future date unavailable';
    }
    if (moodLabel == null) {
      return '$formattedDate, no mood recorded';
    }
    return '$formattedDate, recorded mood: $moodLabel';
  }

  @override
  String get monthlyChartSemantics => 'Monthly mood chart';
  @override
  String monthlyAverageSemantics(String moodLabel) =>
      'Most frequent mood: $moodLabel';
  @override
  String bestStreakSemantics(int days) => 'Best streak: $days days';

  @override
  List<String> get monthNames => const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];

  @override
  String formatFullDate(DateTime date) =>
      '${monthNames[date.month - 1]} ${date.day}, ${date.year}';

  @override
  List<String> get weekdayInitials => const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  String get noteButtonLabel => 'Note';

  @override
  String get noteSheetTitle => 'Daily note';

  @override
  String get noteSheetDoneButton => 'Done';

  @override
  String get noteSheetPlaceholder => 'Tell me about your day...';

  // Premium (suscripción)
  @override
  String get premiumTitle => 'Premium';
  @override
  String get openPremiumTooltip => 'Open Premium';
  @override
  String get premiumHeadline => 'Unlock every premium mood';
  @override
  String get premiumSubheadline =>
      'Pick exactly how you feel with the full catalog.';
  @override
  String get premiumMoodsTitle => 'Premium moods';
  @override
  String get weeklyPlanLabel => 'Weekly';
  @override
  String get monthlyPlanLabel => 'Monthly';
  @override
  String get annualPlanLabel => 'Annual';
  @override
  String get weekUnit => 'week';
  @override
  String get monthUnit => 'month';
  @override
  String get yearUnit => 'year';
  @override
  String get bestValueLabel => 'Best value';
  @override
  String savePercentLabel(int percent) => 'Save $percent%';
  @override
  String get startTrialButtonLabel => 'Try 3 days free';
  @override
  String subscribeButtonLabel(String price) => 'Subscribe · $price';
  @override
  String subscriptionLegalTrial(String price, String unit, String store) =>
      'Free for 3 days, then $price per $unit. Renews automatically unless you cancel at least 24 hours before the period ends. Manage or cancel any time in your $store subscription settings.';
  @override
  String subscriptionLegalPaid(String price, String unit, String store) =>
      '$price per $unit. Renews automatically unless you cancel at least 24 hours before the period ends. Manage or cancel any time in your $store subscription settings.';
  @override
  String get termsLinkLabel => 'Terms of Use';
  @override
  String get privacyLinkLabel => 'Privacy Policy';
  @override
  String get premiumActiveTitle => 'Premium is active';
  @override
  String premiumPlanLine(String plan) => '$plan plan';
  @override
  String premiumRenewsOn(String date) => 'Renews on $date';
  @override
  String premiumTrialEndsOn(String date) => 'Free trial ends on $date';
  @override
  String premiumEndsOn(String date) => 'Ends on $date';
  @override
  String get manageSubscriptionButtonLabel => 'Manage subscription';
  @override
  String get closeLabel => 'Close';
  @override
  String planCardSemanticLabel(String plan, String priceLine) =>
      '$plan plan, $priceLine';

  // Store / paywall
  @override
  String get storeLoading => 'Loading the store...';
  @override
  String get storeLoadError =>
      'We could not load the store right now. Please try again.';
  @override
  String get storeRetry => 'Try again';
  @override
  String get moodUnlockedLabel => 'Unlocked';
  @override
  String get restorePurchasesButtonLabel => 'Restore purchases';
  @override
  String get restoringPurchases => 'Restoring your purchases...';
  @override
  String get restoreSuccessMessage => 'Your purchases were restored.';
  @override
  String get purchaseSuccessMessage => 'Purchase complete. Enjoy!';
  @override
  String get purchaseCancelledMessage => 'Purchase cancelled.';
  @override
  String get purchaseNetworkErrorMessage =>
      'No internet connection. Please try again.';
  @override
  String get purchaseProductUnavailableMessage =>
      'This item is not available right now.';
  @override
  String get purchaseUnknownErrorMessage =>
      'Something went wrong with your purchase. Please try again.';
  @override
  String get continueLabel => 'Continue';
  @override
  String get cancelLabel => 'Cancel';

  @override
  Map<String, String> get moodNames => const {
        'happy': 'Happy',
        'calm': 'Calm',
        'neutral': 'Neutral',
        'sad': 'Sad',
        'angry': 'Angry',
        'anxious': 'Anxious',
        'brave': 'Brave',
        'confident': 'Confident',
        'romantic': 'Romantic',
        'shy': 'Shy',
        'affectionate': 'Affectionate',
        'hugging': 'Hugging',
        'laughing': 'Laughing',
        'sleepy': 'Sleepy',
        'sick': 'Sick',
        'hurt': 'Hurt',
        'crying': 'Crying',
        'scared': 'Scared',
        'stressed': 'Stressed',
      };

  @override
  String get categoryPositive => 'Positive';
  @override
  String get categoryPeaceful => 'Peaceful';
  @override
  String get categoryNeutral => 'Neutral';
  @override
  String get categoryHard => 'Hard';
  @override
  String get notePromptPositive => 'What made your day good?';
  @override
  String get notePromptNeutral => 'Something to remember';
  @override
  String get notePromptHard => 'What is worrying you?';
  @override
  String get notePromptEmpty => 'Add a note (optional)';
  @override
  String get noteExistsSemantics => 'Note added';
  @override
  String get greetingMorning => 'Good morning';
  @override
  String get greetingAfternoon => 'Good afternoon';
  @override
  String get greetingEvening => 'Good evening';
  @override
  String get remindersBellLabel => 'Reminders';
  @override
  String get moodQuestionPast => 'How did you feel this day?';
  @override
  String get savedLabel => 'Saved';
  @override
  String savedStreak(int days) =>
      days == 1 ? '1 day in a row' : '$days days in a row';
  @override
  String get todayYouFeel => 'Today you feel';
  @override
  String get pastYouFelt => 'That day you felt';
  @override
  String get noNoteYet => 'No note yet.';
  @override
  String get editEntryButton => 'Edit';
  @override
  String get forgotYesterdayPrefix => 'Forgot yesterday?';
  @override
  String get forgotYesterdayAction => 'Log it';
  @override
  String categorySectionSemantics(String category) => '$category moods';
  @override
  String moodCellSemantics(String mood, String category) => '$mood, $category';
  @override
  String lockedMoodSemantics(String mood, String category) =>
      '$mood, $category, locked, Premium';
  @override
  String get tabCalendar => 'Calendar';
  @override
  String get tabInsights => 'Insights';
  @override
  String get tabLog => 'Log';
  @override
  String get tabSettings => 'Settings';
  @override
  String get insightsEmptyTitle => 'Your insights will live here';
  @override
  String get insightsEmptyBody =>
      'Log a few days and we will show you how you have been feeling.';

  @override
  String get sectionPremium => 'Premium';
  @override
  String get sectionReminders => 'Reminders';
  @override
  String get sectionPrivacyData => 'Privacy and data';
  @override
  String get sectionAppearance => 'Appearance';
  @override
  String get sectionHelp => 'Help';
  @override
  String get getPremiumTitle => 'Get Premium';
  @override
  String get getPremiumDetail =>
      'Insights, protected notes and expressive moods';
  @override
  String get premiumActiveRowTitle => 'Premium · Active';
  @override
  String get themeTitle => 'Theme';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String themeRowSemantics(String current) => 'Theme, $current';
  @override
  String get sendFeedbackTitle => 'Send feedback';
  @override
  String get sendFeedbackSemanticLabel => 'Send feedback by email';
  @override
  String get termsTitle => 'Terms';
  @override
  String get termsSemanticLabel => 'Open the terms of use in the browser';
  @override
  String get restorePurchasesRowSemantics => 'Restore purchases';

  @override
  String get paywallTitle => 'Understand how you feel';
  @override
  String get paywallBenefitInsights =>
      'Insights and Year in Pixels, with 90 and 365-day trends';
  @override
  String get paywallBenefitNotes => 'Notes protected with biometrics';
  @override
  String paywallBenefitMoods(String a, String b, String c) =>
      'Expressive moods: $a, $b, $c and more';
  @override
  String get trialFreeLabel => '3 days free';
  @override
  String get trialTimelineToday => 'Today · Full Premium access';
  @override
  String trialTimelineCharge(String date, String price) =>
      '$date · First charge of $price';

  @override
  String get calendarViewYearTooltip => 'View year';
  @override
  String get chooseMonthYearLabel => 'Choose month and year';
  @override
  String get previousYearTooltip => 'Previous year';
  @override
  String get nextYearTooltip => 'Next year';
  @override
  String get monthSoFarTitle => 'Your month so far';
  @override
  String categoryShareLabel(String category, int percent) =>
      '$category $percent%';
  @override
  String categoryDistributionSemantics(String shares) =>
      'Mood categories this month: $shares';
  @override
  String get currentStreakTitle => 'Current streak';
  @override
  String streakDaysUnit(int days) => days == 1 ? 'day' : 'days';
  @override
  String currentStreakSemantics(int days) =>
      "Current streak: $days ${days == 1 ? 'day' : 'days'}";
  @override
  String dayDetailCategoryAndTime(String category, String time) =>
      '$category · logged at $time';
  @override
  String get dayDetailNoteTitle => 'Note';
  @override
  String dayDetailSemantics(String date) => 'Details for $date';

  @override
  String insightsMonthTitle(String monthName) => '$monthName summary';
  @override
  String insightsEntriesCount(int count) =>
      "$count ${count == 1 ? 'entry' : 'entries'}";
  @override
  String get trendTitle => 'Trend';
  @override
  String trendRangeChip(int days) => '$days d';
  @override
  String trendRangeLabel(int days) => 'Last $days days';
  @override
  String trendChartSemantics(int days, int entries, String category) =>
      'Mood trend, last $days days, $entries entries, mostly $category';
  @override
  String get insightsNotEnoughTitle => 'Not enough data yet';
  @override
  String get insightsNotEnoughBody => 'Log a few more days to see this.';
  @override
  String get weekdayTitle => 'Mood by day of the week';
  @override
  List<String> get weekdayLongNames => const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday'
      ];
  @override
  String weekdayBarSemantics(String weekday, String category) =>
      '$weekday: mostly $category';
  @override
  String weekdayNoDataSemantics(String weekday) =>
      '$weekday: not enough entries';
  @override
  String yearInPixelsTitle(int year) => 'Year in Pixels · $year';
  @override
  String yearInPixelsSemantics(int year, int logged) =>
      "Year in Pixels $year: $logged ${logged == 1 ? 'day' : 'days'} logged";
  @override
  String get seeWithPremium => 'See with Premium';
  @override
  String lockedCardSemantics(String title) =>
      '$title. Locked. See with Premium';
  @override
  String get tagMoodTitle => 'Tags and mood';
  @override
  String tagMoodHeading(String tag, int days) =>
      "$tag · $days ${days == 1 ? 'day' : 'days'}";
  @override
  String get tagMoodWithLabel => 'Days with';
  @override
  String get tagMoodWithoutLabel => 'Days without';
  @override
  String tagMoodSemantics(
    String tag,
    int days,
    String withShares,
    String withoutShares,
  ) =>
      "$tag, $days ${days == 1 ? 'day' : 'days'}. "
      '$tagMoodWithLabel: $withShares. $tagMoodWithoutLabel: $withoutShares';
  @override
  String get tagMoodNotEnoughBody =>
      'Log and tag more days to see how they compare.';
  @override
  String get tagMoodLockedSemantics =>
      '$tagMoodTitle. $tagsLockedLabel. Double tap to unlock';

  @override
  String get onboardingSkip => 'Skip';
  @override
  String onboardingStepLabel(int step) => "Step $step of 4";
  @override
  String get onboardingWelcomeTitle => 'Track how you feel in 5 seconds a day';
  @override
  String get onboardingWelcomeBody =>
      'One tap a day, and over time you will see what makes you feel better.';
  @override
  String get onboardingGetStarted => 'Get started';
  @override
  String get onboardingTimeTitle => 'When do you want to check in?';
  @override
  String get onboardingTimeBody =>
      'Most people do it at night, as the day winds down.';
  @override
  String get onboardingMorning => 'Morning';
  @override
  String get onboardingAfternoon => 'Afternoon';
  @override
  String get onboardingNight => 'Night';
  @override
  String onboardingTimeSuggestionSemantics(String name, String time) =>
      "$name, $time";
  @override
  String onboardingTimePickerSemantics(String time) => "Reminder time: $time";
  @override
  String get onboardingReminderTitle => 'One reminder a day, that’s it';
  @override
  String get onboardingReminderBody =>
      'Tap the notification to log your mood in seconds.';
  @override
  String get onboardingTurnOnReminder => 'Turn on reminder';
  @override
  String get onboardingNotNow => 'Not now';
  @override
  String get onboardingLogTitle => 'How are you feeling right now?';
  @override
  String get onboardingLogBody =>
      'Pick the closest one. You can change it later.';
  @override
  String get onboardingSaveFirstDay => 'Save my first day';
  @override
  String get onboardingDayOneTitle => 'Day 1 of your calendar';
  @override
  String onboardingDayOneToday(String mood) => "Today: $mood";
  @override
  String get onboardingCalendarPreviewSemantics =>
      'Preview of a calendar filled with moods';
  @override
  String get reminderPermissionDenied =>
      'Notifications are off for Mood Calendar. Turn them on in your device settings to get the reminder.';
  @override
  String get noteLockTitle => 'Lock notes';
  @override
  String get noteLockSubtitle => 'Biometrics or device passcode';
  @override
  String get noteLockNeedsPasscodeSubtitle =>
      'Set a passcode on your device to use the lock';
  @override
  String get noteLockNeedsPasscodeMessage =>
      'Set a passcode or biometrics on your device first to lock your notes.';
  @override
  String get noteLockProBadge => 'Pro';
  @override
  String get noteLockedLabel => 'Note locked';
  @override
  String get tagsPill => 'Tags';
  @override
  String tagsPillWithCount(int count) => 'Tags · $count';

  @override
  String tagsUsage(int day, int limit) =>
      '$day of $limit tags for this day';

  @override
  String tagsDayFullNotice(int limit) =>
      'This day already has $limit tags. Remove one to add another.';

  @override
  String get tagsUnsavedHint =>
      'Tags are saved with the day. Tap Save to keep them.';
  @override
  String get tagsSheetTitle => 'Tags for this day';
  @override
  String get tagsNewHint => 'New tag';
  @override
  String get tagsSuggestions => 'Suggestions';
  @override
  String get tagsDone => 'Done';
  @override
  String get tagsEdit => 'Edit';
  @override
  String get tagsRename => 'Rename';
  @override
  String get tagsDelete => 'Delete';
  @override
  String get tagsRenameTitle => 'Rename tag';
  @override
  String get tagsMergeAction => 'Merge';
  @override
  String tagsDays(int count) => count == 1 ? '1 day' : '$count days';
  @override
  String tagsDeleteConfirm(String name, int days) =>
      'Remove "$name" from ${tagsDays(days)}? Your entries stay.';
  @override
  String tagsMergeConfirm(String name) => '"$name" already exists. Merge them?';
  @override
  String get tagsLockedLabel => 'Tags locked';
  @override
  String get tagsPremiumCapsule => 'More tags with Premium';
  @override
  String get tagsReasonUnlock => 'Unlock to see your tags';
  @override
  List<String> get tagSuggestions => const [
        'Exercise',
        'Work',
        'Sleep',
        'Friends',
        'Family',
        'Partner',
        'Coffee',
        'Outdoors',
        'Study',
        'Rest'
      ];
  @override
  String get noteLockedUnlockAction => 'Unlock';
  @override
  String get noteLockedSemantics => 'Note locked. Double tap to unlock';
  @override
  String get noteLockReasonUnlock => 'Unlock your notes';
  @override
  String get noteLockReasonEnable => 'Turn on the notes lock';
  @override
  String get noteLockReasonDisable => 'Turn off the notes lock';
  @override
  String get noteLockReasonExport => 'Unlock your notes to export your history';
}
