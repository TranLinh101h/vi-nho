import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'TinyWallet'**
  String get brandName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @bookName.
  ///
  /// In en, this message translates to:
  /// **'Wallet name'**
  String get bookName;

  /// No description provided for @bookNameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to use the default name.'**
  String get bookNameHint;

  /// No description provided for @saveName.
  ///
  /// In en, this message translates to:
  /// **'Save wallet name'**
  String get saveName;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & 12 Zodiac Animals'**
  String get appearance;

  /// No description provided for @zodiacPicker.
  ///
  /// In en, this message translates to:
  /// **'Choose a zodiac animal'**
  String get zodiacPicker;

  /// No description provided for @livePreview.
  ///
  /// In en, this message translates to:
  /// **'Theme preview'**
  String get livePreview;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @sick.
  ///
  /// In en, this message translates to:
  /// **'Sick and muddy'**
  String get sick;

  /// No description provided for @panic.
  ///
  /// In en, this message translates to:
  /// **'Panicked'**
  String get panic;

  /// No description provided for @happy.
  ///
  /// In en, this message translates to:
  /// **'Delighted'**
  String get happy;

  /// No description provided for @calm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get calm;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @selectMonthYear.
  ///
  /// In en, this message translates to:
  /// **'Choose month and year'**
  String get selectMonthYear;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Choose a year'**
  String get selectYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @summaryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the spending summary.'**
  String get summaryError;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @noBudget.
  ///
  /// In en, this message translates to:
  /// **'No budget set'**
  String get noBudget;

  /// No description provided for @categoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category breakdown'**
  String get categoryBreakdown;

  /// No description provided for @emptySummary.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get emptySummary;

  /// No description provided for @categoryError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load expenses for this category.'**
  String get categoryError;

  /// No description provided for @categoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this category during the selected period.'**
  String get categoryEmpty;

  /// No description provided for @notificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for this app in Android settings.'**
  String get notificationPermission;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save settings.'**
  String get settingsSaveError;

  /// No description provided for @restoreQuestion.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get restoreQuestion;

  /// No description provided for @restoreWarning.
  ///
  /// In en, this message translates to:
  /// **'This will replace your current expenses, receipt photos, reminders, and settings.'**
  String get restoreWarning;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get restoreSuccess;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The backup exceeds 128 MB.'**
  String get backupTooLarge;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'TinyWallet backup saved.'**
  String get backupSaved;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'The backup is invalid or exceeds 128 MB.'**
  String get backupInvalid;

  /// No description provided for @restoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore the backup.'**
  String get restoreError;

  /// No description provided for @backupError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the backup.'**
  String get backupError;

  /// No description provided for @pinHelp.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the home screen, choose Widgets, then find the app.'**
  String get pinHelp;

  /// No description provided for @settingsReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load settings.'**
  String get settingsReadError;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily spending reminder'**
  String get dailyReminder;

  /// No description provided for @widgetPreview.
  ///
  /// In en, this message translates to:
  /// **'Home screen widget preview (4×2)'**
  String get widgetPreview;

  /// No description provided for @pinWidget.
  ///
  /// In en, this message translates to:
  /// **'Pin widget'**
  String get pinWidget;

  /// No description provided for @backups.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backups;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'The JSON file contains your data and receipt photos.'**
  String get backupDescription;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backup;

  /// No description provided for @tipSupporter.
  ///
  /// In en, this message translates to:
  /// **'Support TinyWallet & the developer • Thank you!'**
  String get tipSupporter;

  /// No description provided for @tipTitle.
  ///
  /// In en, this message translates to:
  /// **'Support TinyWallet & the developer'**
  String get tipTitle;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy;

  /// No description provided for @spendingGoals.
  ///
  /// In en, this message translates to:
  /// **'Spending goals'**
  String get spendingGoals;

  /// No description provided for @dailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit'**
  String get dailyLimit;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @budgetHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 for no limit. Your mascot reacts when you go over budget and recovers when a new month starts.'**
  String get budgetHelp;

  /// No description provided for @saveBudget.
  ///
  /// In en, this message translates to:
  /// **'Save budget'**
  String get saveBudget;

  /// No description provided for @invalidBudget.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid budget'**
  String get invalidBudget;

  /// No description provided for @widgetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses logged today!'**
  String get widgetEmpty;

  /// No description provided for @widgetUrgent.
  ///
  /// In en, this message translates to:
  /// **'Time to log your spending! You haven\'t logged any expenses today.'**
  String get widgetUrgent;

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Log now'**
  String get widgetAdd;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get unlimited;

  /// No description provided for @expenseReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load expenses.'**
  String get expenseReadError;

  /// No description provided for @selectedDaySpent.
  ///
  /// In en, this message translates to:
  /// **'Selected day'**
  String get selectedDaySpent;

  /// No description provided for @selectedMonthSpent.
  ///
  /// In en, this message translates to:
  /// **'Selected month'**
  String get selectedMonthSpent;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @emptyDay.
  ///
  /// In en, this message translates to:
  /// **'No expenses on this day'**
  String get emptyDay;

  /// No description provided for @firstExpense.
  ///
  /// In en, this message translates to:
  /// **'+ Add your first expense'**
  String get firstExpense;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events & reminders'**
  String get events;

  /// No description provided for @emptyEvents.
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get emptyEvents;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @remindersError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reminders.'**
  String get remindersError;

  /// No description provided for @reminderUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the reminder.'**
  String get reminderUpdateError;

  /// No description provided for @reminderIntro.
  ///
  /// In en, this message translates to:
  /// **'Keep track of bills and special days'**
  String get reminderIntro;

  /// No description provided for @myReminders.
  ///
  /// In en, this message translates to:
  /// **'My reminders'**
  String get myReminders;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @emptyReminders.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created any reminders yet.'**
  String get emptyReminders;

  /// No description provided for @specialDays.
  ///
  /// In en, this message translates to:
  /// **'Special days'**
  String get specialDays;

  /// No description provided for @lunarSolar.
  ///
  /// In en, this message translates to:
  /// **'Lunar & solar calendars'**
  String get lunarSolar;

  /// No description provided for @pastReminder.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get pastReminder;

  /// No description provided for @futureReminder.
  ///
  /// In en, this message translates to:
  /// **'Choose a reminder time in the future.'**
  String get futureReminder;

  /// No description provided for @saveReminderError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the reminder.'**
  String get saveReminderError;

  /// No description provided for @newReminder.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get newReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @reminderName.
  ///
  /// In en, this message translates to:
  /// **'Reminder name'**
  String get reminderName;

  /// No description provided for @requireReminderName.
  ///
  /// In en, this message translates to:
  /// **'Enter a reminder name'**
  String get requireReminderName;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @saveReminder.
  ///
  /// In en, this message translates to:
  /// **'Save reminder'**
  String get saveReminder;

  /// No description provided for @deleteReminderQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this reminder?'**
  String get deleteReminderQuestion;

  /// No description provided for @deleteReminderInfo.
  ///
  /// In en, this message translates to:
  /// **'The app will stop sending notifications for this reminder.'**
  String get deleteReminderInfo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteReminderError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the reminder.'**
  String get deleteReminderError;

  /// No description provided for @deleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get deleteReminder;

  /// No description provided for @tipThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your support!'**
  String get tipThanks;

  /// No description provided for @tipWish.
  ///
  /// In en, this message translates to:
  /// **'Wishing you a happy wallet this month!'**
  String get tipWish;

  /// No description provided for @tipFree.
  ///
  /// In en, this message translates to:
  /// **'TinyWallet is free and ad-free'**
  String get tipFree;

  /// No description provided for @tipIntro.
  ///
  /// In en, this message translates to:
  /// **'If TinyWallet makes expense tracking easier, you can leave a tip for the developer.'**
  String get tipIntro;

  /// No description provided for @testTip.
  ///
  /// In en, this message translates to:
  /// **'Test mode • No charge'**
  String get testTip;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get later;

  /// No description provided for @receiptTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Receipt photos must be smaller than 20 MB.'**
  String get receiptTooLarge;

  /// No description provided for @receiptReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the photo. Try again or enter the details manually.'**
  String get receiptReadError;

  /// No description provided for @expenseSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the expense. Try again.'**
  String get expenseSaveError;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @manualEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get manualEntry;

  /// No description provided for @takeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takeReceipt;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @scannedReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanned'**
  String get scannedReceipt;

  /// No description provided for @receiptPhoto.
  ///
  /// In en, this message translates to:
  /// **'Receipt photo'**
  String get receiptPhoto;

  /// No description provided for @reviewReceipt.
  ///
  /// In en, this message translates to:
  /// **'Review before saving'**
  String get reviewReceipt;

  /// No description provided for @reviewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Review the photo before saving'**
  String get reviewPhoto;

  /// No description provided for @missingTotal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find the total. Enter the amount manually.'**
  String get missingTotal;

  /// No description provided for @removeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Remove receipt photo'**
  String get removeReceipt;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount greater than 0'**
  String get invalidAmount;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get saveExpense;

  /// No description provided for @expenseDetail.
  ///
  /// In en, this message translates to:
  /// **'Expense details'**
  String get expenseDetail;

  /// No description provided for @amountSpent.
  ///
  /// In en, this message translates to:
  /// **'Amount spent'**
  String get amountSpent;

  /// No description provided for @savedReceipt.
  ///
  /// In en, this message translates to:
  /// **'Saved receipt photo'**
  String get savedReceipt;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deleteExpenseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get deleteExpenseQuestion;

  /// No description provided for @deleteExpenseInfo.
  ///
  /// In en, this message translates to:
  /// **'Your daily and monthly totals will update immediately.'**
  String get deleteExpenseInfo;

  /// No description provided for @deleteExpenseError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the expense. Try again.'**
  String get deleteExpenseError;

  /// No description provided for @deleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get deleteExpense;

  /// No description provided for @catRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get catRent;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get catFood;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get catBills;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catEntertainment;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNone;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @fullMoon.
  ///
  /// In en, this message translates to:
  /// **'Full moon (lunar day 15)'**
  String get fullMoon;

  /// No description provided for @christmas.
  ///
  /// In en, this message translates to:
  /// **'Christmas (December 25)'**
  String get christmas;

  /// No description provided for @tet.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese Lunar New Year'**
  String get tet;

  /// No description provided for @fullMoonSchedule.
  ///
  /// In en, this message translates to:
  /// **'Reminds 1 day early • Monthly'**
  String get fullMoonSchedule;

  /// No description provided for @christmasSchedule.
  ///
  /// In en, this message translates to:
  /// **'December 25 • Yearly'**
  String get christmasSchedule;

  /// No description provided for @tetSchedule.
  ///
  /// In en, this message translates to:
  /// **'First day of the lunar year • Yearly'**
  String get tetSchedule;

  /// No description provided for @personalAlert.
  ///
  /// In en, this message translates to:
  /// **'It\'s time for your reminder.'**
  String get personalAlert;

  /// No description provided for @fullMoonAlert.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is the full moon 🌕'**
  String get fullMoonAlert;

  /// No description provided for @holidayAlert.
  ///
  /// In en, this message translates to:
  /// **'Have a wonderful day!'**
  String get holidayAlert;

  /// No description provided for @channelDescription.
  ///
  /// In en, this message translates to:
  /// **'Spending, personal, and special-day reminders'**
  String get channelDescription;

  /// No description provided for @tipCoffee.
  ///
  /// In en, this message translates to:
  /// **'Buy the developer a coffee'**
  String get tipCoffee;

  /// No description provided for @tipCoffeeDetail.
  ///
  /// In en, this message translates to:
  /// **'Fuel a late-night coding session'**
  String get tipCoffeeDetail;

  /// No description provided for @tipPate.
  ///
  /// In en, this message translates to:
  /// **'Treat your mascot'**
  String get tipPate;

  /// No description provided for @tipPateDetail.
  ///
  /// In en, this message translates to:
  /// **'A tasty meal for your little companion'**
  String get tipPateDetail;

  /// No description provided for @tipPack.
  ///
  /// In en, this message translates to:
  /// **'Sponsor a bag of treats'**
  String get tipPack;

  /// No description provided for @tipPackDetail.
  ///
  /// In en, this message translates to:
  /// **'A month\'s worth of snacks'**
  String get tipPackDetail;

  /// No description provided for @tipStreamError.
  ///
  /// In en, this message translates to:
  /// **'Google Play couldn\'t process the tip.'**
  String get tipStreamError;

  /// No description provided for @tipUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play is currently unavailable.'**
  String get tipUnavailable;

  /// No description provided for @tipProductsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the tip options.'**
  String get tipProductsError;

  /// No description provided for @tipConnectError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to Google Play.'**
  String get tipConnectError;

  /// No description provided for @tipTestError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the test tip.'**
  String get tipTestError;

  /// No description provided for @tipCheckoutError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Google Play checkout.'**
  String get tipCheckoutError;

  /// No description provided for @tipVerifyError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm the payment with Google Play.'**
  String get tipVerifyError;

  /// No description provided for @tipPaymentError.
  ///
  /// In en, this message translates to:
  /// **'Google Play reported a payment error.'**
  String get tipPaymentError;

  /// No description provided for @tipRecordError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm the tip.'**
  String get tipRecordError;

  /// No description provided for @mascotStatus.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mood'**
  String get mascotStatus;

  /// No description provided for @monthlyTotal.
  ///
  /// In en, this message translates to:
  /// **'Total spent in {date}'**
  String monthlyTotal(String date);

  /// No description provided for @dailyTotal.
  ///
  /// In en, this message translates to:
  /// **'Total spent on {date}'**
  String dailyTotal(String date);

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left in your budget'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String budgetOver(String amount);

  /// No description provided for @categoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 category} other{{count} categories}}'**
  String categoryCount(int count);

  /// No description provided for @expenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 expense} other{{count} expenses}}'**
  String expenseCount(int count);

  /// No description provided for @daySpending.
  ///
  /// In en, this message translates to:
  /// **'Spending on {date}'**
  String daySpending(String date);

  /// No description provided for @reminderTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder to log spending every day at {time}.'**
  String reminderTimeHint(String time);

  /// No description provided for @alertTime.
  ///
  /// In en, this message translates to:
  /// **'It’s {time}! Have you logged today\'s expenses?'**
  String alertTime(String time);

  /// No description provided for @privacyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String privacyUpdated(String date);

  /// No description provided for @notificationFor.
  ///
  /// In en, this message translates to:
  /// **'Notification for {title}'**
  String notificationFor(String title);

  /// No description provided for @fullMoonMonth.
  ///
  /// In en, this message translates to:
  /// **'Full moon of lunar month {month}'**
  String fullMoonMonth(int month);

  /// No description provided for @ratName.
  ///
  /// In en, this message translates to:
  /// **'Rat'**
  String get ratName;

  /// No description provided for @ratSick.
  ///
  /// In en, this message translates to:
  /// **'Rat\'s nest is a mess. We\'ll tidy up next month!'**
  String get ratSick;

  /// No description provided for @ratPanic.
  ///
  /// In en, this message translates to:
  /// **'Eek! Today\'s stash of seeds is gone!'**
  String get ratPanic;

  /// No description provided for @ratHappy.
  ///
  /// In en, this message translates to:
  /// **'Squeak! Let\'s tuck each expense away in the nest.'**
  String get ratHappy;

  /// No description provided for @ratCalm.
  ///
  /// In en, this message translates to:
  /// **'The seed stash is looking good today.'**
  String get ratCalm;

  /// No description provided for @oxName.
  ///
  /// In en, this message translates to:
  /// **'Water Buffalo'**
  String get oxName;

  /// No description provided for @oxSick.
  ///
  /// In en, this message translates to:
  /// **'Buffalo needs a rest. We\'ll be back in the field next month.'**
  String get oxSick;

  /// No description provided for @oxPanic.
  ///
  /// In en, this message translates to:
  /// **'Whoa! We\'ve crossed today\'s spending line.'**
  String get oxPanic;

  /// No description provided for @oxHappy.
  ///
  /// In en, this message translates to:
  /// **'Buffalo says hello! One steady step and one entry at a time.'**
  String get oxHappy;

  /// No description provided for @oxCalm.
  ///
  /// In en, this message translates to:
  /// **'Steady steps. Today\'s spending is right on track.'**
  String get oxCalm;

  /// No description provided for @tigerName.
  ///
  /// In en, this message translates to:
  /// **'Tiger'**
  String get tigerName;

  /// No description provided for @tigerSick.
  ///
  /// In en, this message translates to:
  /// **'Little Tiger is muddy. Fresh paws next month!'**
  String get tigerSick;

  /// No description provided for @tigerPanic.
  ///
  /// In en, this message translates to:
  /// **'A little roar: we\'re over today\'s limit!'**
  String get tigerPanic;

  /// No description provided for @tigerHappy.
  ///
  /// In en, this message translates to:
  /// **'A friendly growl! Let\'s track today\'s expenses.'**
  String get tigerHappy;

  /// No description provided for @tigerCalm.
  ///
  /// In en, this message translates to:
  /// **'Claws tucked in. Today\'s budget is looking good.'**
  String get tigerCalm;

  /// No description provided for @catName.
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get catName;

  /// No description provided for @catSick.
  ///
  /// In en, this message translates to:
  /// **'Cat tangled the yarn. We\'ll untangle it next month.'**
  String get catSick;

  /// No description provided for @catPanic.
  ///
  /// In en, this message translates to:
  /// **'Meow! Today\'s limit rolled right past my paws!'**
  String get catPanic;

  /// No description provided for @catHappy.
  ///
  /// In en, this message translates to:
  /// **'Meow, hello! Let\'s log expenses and find a sunny spot.'**
  String get catHappy;

  /// No description provided for @catCalm.
  ///
  /// In en, this message translates to:
  /// **'Purr. Today\'s spending is neatly in order.'**
  String get catCalm;

  /// No description provided for @dragonName.
  ///
  /// In en, this message translates to:
  /// **'Dragon'**
  String get dragonName;

  /// No description provided for @dragonSick.
  ///
  /// In en, this message translates to:
  /// **'Dragon\'s flame is low. We\'ll fly again next month!'**
  String get dragonSick;

  /// No description provided for @dragonPanic.
  ///
  /// In en, this message translates to:
  /// **'Oops! We flew right past today\'s spending limit!'**
  String get dragonPanic;

  /// No description provided for @dragonHappy.
  ///
  /// In en, this message translates to:
  /// **'Dragon waves a wing. Let\'s record each expense!'**
  String get dragonHappy;

  /// No description provided for @dragonCalm.
  ///
  /// In en, this message translates to:
  /// **'Smooth flying! Today\'s spending is within range.'**
  String get dragonCalm;

  /// No description provided for @snakeName.
  ///
  /// In en, this message translates to:
  /// **'Snake'**
  String get snakeName;

  /// No description provided for @snakeSick.
  ///
  /// In en, this message translates to:
  /// **'Snake is curled up for a rest. We\'ll slither on next month.'**
  String get snakeSick;

  /// No description provided for @snakePanic.
  ///
  /// In en, this message translates to:
  /// **'Hiss! We slithered past today\'s limit!'**
  String get snakePanic;

  /// No description provided for @snakeHappy.
  ///
  /// In en, this message translates to:
  /// **'A friendly hiss! Let\'s put our expenses in order.'**
  String get snakeHappy;

  /// No description provided for @snakeCalm.
  ///
  /// In en, this message translates to:
  /// **'Snake is basking. Today\'s spending is nicely on track.'**
  String get snakeCalm;

  /// No description provided for @horseName.
  ///
  /// In en, this message translates to:
  /// **'Horse'**
  String get horseName;

  /// No description provided for @horseSick.
  ///
  /// In en, this message translates to:
  /// **'Horse got muddy. We\'ll be back on dry ground next month.'**
  String get horseSick;

  /// No description provided for @horsePanic.
  ///
  /// In en, this message translates to:
  /// **'Neigh! We galloped past today\'s budget!'**
  String get horsePanic;

  /// No description provided for @horseHappy.
  ///
  /// In en, this message translates to:
  /// **'Hello from Horse! Let\'s start with one expense.'**
  String get horseHappy;

  /// No description provided for @horseCalm.
  ///
  /// In en, this message translates to:
  /// **'An easy trot. Today\'s spending is in rhythm.'**
  String get horseCalm;

  /// No description provided for @goatName.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get goatName;

  /// No description provided for @goatSick.
  ///
  /// In en, this message translates to:
  /// **'Goat needs a rest on the hillside. We\'ll climb again next month.'**
  String get goatSick;

  /// No description provided for @goatPanic.
  ///
  /// In en, this message translates to:
  /// **'Baa! We hopped over today\'s spending limit!'**
  String get goatPanic;

  /// No description provided for @goatHappy.
  ///
  /// In en, this message translates to:
  /// **'Goat nods hello. Let\'s log one expense at a time.'**
  String get goatHappy;

  /// No description provided for @goatCalm.
  ///
  /// In en, this message translates to:
  /// **'Goat grazes happily. Today\'s spending is within budget.'**
  String get goatCalm;

  /// No description provided for @monkeyName.
  ///
  /// In en, this message translates to:
  /// **'Monkey'**
  String get monkeyName;

  /// No description provided for @monkeySick.
  ///
  /// In en, this message translates to:
  /// **'Monkey got muddy. We\'ll swing again next month.'**
  String get monkeySick;

  /// No description provided for @monkeyPanic.
  ///
  /// In en, this message translates to:
  /// **'Eek! We swung right past today\'s limit!'**
  String get monkeyPanic;

  /// No description provided for @monkeyHappy.
  ///
  /// In en, this message translates to:
  /// **'Monkey swings by to say hi! Let\'s log our spending.'**
  String get monkeyHappy;

  /// No description provided for @monkeyCalm.
  ///
  /// In en, this message translates to:
  /// **'Monkey portioned the bananas perfectly. Spending is on track!'**
  String get monkeyCalm;

  /// No description provided for @roosterName.
  ///
  /// In en, this message translates to:
  /// **'Rooster'**
  String get roosterName;

  /// No description provided for @roosterSick.
  ///
  /// In en, this message translates to:
  /// **'Rooster\'s feathers are ruffled. We\'ll crow again next month.'**
  String get roosterSick;

  /// No description provided for @roosterPanic.
  ///
  /// In en, this message translates to:
  /// **'Cock-a-doodle-doo! We\'re over today\'s budget!'**
  String get roosterPanic;

  /// No description provided for @roosterHappy.
  ///
  /// In en, this message translates to:
  /// **'Cock-a-doodle-doo, hello! Let\'s open the wallet and log an expense.'**
  String get roosterHappy;

  /// No description provided for @roosterCalm.
  ///
  /// In en, this message translates to:
  /// **'Rooster can preen in peace. Today\'s spending is on track.'**
  String get roosterCalm;

  /// No description provided for @dogName.
  ///
  /// In en, this message translates to:
  /// **'Dog'**
  String get dogName;

  /// No description provided for @dogSick.
  ///
  /// In en, this message translates to:
  /// **'Pup feels sick and muddy. I\'ll be better next month!'**
  String get dogSick;

  /// No description provided for @dogPanic.
  ///
  /// In en, this message translates to:
  /// **'Woof! We\'re over today\'s spending limit!'**
  String get dogPanic;

  /// No description provided for @dogHappy.
  ///
  /// In en, this message translates to:
  /// **'A tail-wagging hello! Let\'s log today\'s spending together.'**
  String get dogHappy;

  /// No description provided for @dogCalm.
  ///
  /// In en, this message translates to:
  /// **'Pup is resting happily. Today\'s spending is right on track!'**
  String get dogCalm;

  /// No description provided for @pigName.
  ///
  /// In en, this message translates to:
  /// **'Pig'**
  String get pigName;

  /// No description provided for @pigSick.
  ///
  /// In en, this message translates to:
  /// **'Pig is muddy. We\'ll start saving again next month.'**
  String get pigSick;

  /// No description provided for @pigPanic.
  ///
  /// In en, this message translates to:
  /// **'Oink! We went over today\'s spending limit!'**
  String get pigPanic;

  /// No description provided for @pigHappy.
  ///
  /// In en, this message translates to:
  /// **'Oink, hello! Let\'s write down a little expense.'**
  String get pigHappy;

  /// No description provided for @pigCalm.
  ///
  /// In en, this message translates to:
  /// **'Pig can snooze. Today\'s spending is within budget.'**
  String get pigCalm;

  /// No description provided for @privacySection1Title.
  ///
  /// In en, this message translates to:
  /// **'Data stored on your device'**
  String get privacySection1Title;

  /// No description provided for @privacySection1Body.
  ///
  /// In en, this message translates to:
  /// **'TinyWallet (com.tlmobile.socun) helps you log and review expenses. You can use it without an account. Expenses, notes, dates, categories, receipt photos, limits, reminders, wallet preferences, and your supporter status are stored on your device. TinyWallet has no server for collecting or syncing this data, shows no ads, and does not use spending data to track you.'**
  String get privacySection1Body;

  /// No description provided for @privacySection2Title.
  ///
  /// In en, this message translates to:
  /// **'Receipt photos and permissions'**
  String get privacySection2Title;

  /// No description provided for @privacySection2Body.
  ///
  /// In en, this message translates to:
  /// **'When you choose Take photo or Gallery, Android opens the camera or photo picker for the image you select. ML Kit recognizes text on your device. TinyWallet does not send the photo or the recognized text to a server. If you save a receipt with an expense, the app keeps a copy in its private storage. If you grant notification permission, the app uses it for the reminders you enable. If you pin the widget, your wallet name, today’s spending, and the daily limit may appear on your home screen.'**
  String get privacySection2Body;

  /// No description provided for @privacySection3Title.
  ///
  /// In en, this message translates to:
  /// **'Backups, retention, and deletion'**
  String get privacySection3Title;

  /// No description provided for @privacySection3Body.
  ///
  /// In en, this message translates to:
  /// **'Data stays in the app until you delete individual items, restore a backup, clear the app’s data in Android settings, or uninstall it. JSON backups may contain notes, receipt photos, and settings. The app creates or reads a backup when you request it and choose a location. If you use a cloud storage service, its policy applies. You can separately delete exported backups and the original photos in your gallery.'**
  String get privacySection3Body;

  /// No description provided for @privacySection4Title.
  ///
  /// In en, this message translates to:
  /// **'Tips through Google Play'**
  String get privacySection4Title;

  /// No description provided for @privacySection4Body.
  ///
  /// In en, this message translates to:
  /// **'Tipping is optional. If you leave a tip, Google Play processes the payment and supplies the transaction status so the app can confirm it and record your supporter status on your device. TinyWallet does not receive or store your card number. Google handles account and payment data under its own privacy policy.'**
  String get privacySection4Body;

  /// No description provided for @privacySection5Title.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacySection5Title;

  /// No description provided for @privacySection5Body.
  ///
  /// In en, this message translates to:
  /// **'For privacy questions or help deleting data, email the address below. We use the message and email address you provide to respond and handle your request.'**
  String get privacySection5Body;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @dataAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Data & support'**
  String get dataAndSupport;

  /// No description provided for @zodiacCompanion.
  ///
  /// In en, this message translates to:
  /// **'Choose your companion'**
  String get zodiacCompanion;

  /// No description provided for @zodiacThemeColors.
  ///
  /// In en, this message translates to:
  /// **'Theme colors'**
  String get zodiacThemeColors;

  /// No description provided for @supportOptions.
  ///
  /// In en, this message translates to:
  /// **'View tip options'**
  String get supportOptions;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
