import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// The name of this language, written in this language. Shown in the language picker.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNativeName;

  /// App name. Not translated.
  ///
  /// In en, this message translates to:
  /// **'Dayleaf'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @categoryEnglishWords.
  ///
  /// In en, this message translates to:
  /// **'English word'**
  String get categoryEnglishWords;

  /// No description provided for @categorySoftwareTips.
  ///
  /// In en, this message translates to:
  /// **'Software tip'**
  String get categorySoftwareTips;

  /// No description provided for @categoryMotivation.
  ///
  /// In en, this message translates to:
  /// **'Motivation'**
  String get categoryMotivation;

  /// No description provided for @categoryGeneralKnowledge.
  ///
  /// In en, this message translates to:
  /// **'General knowledge'**
  String get categoryGeneralKnowledge;

  /// No description provided for @categoryEnglishWordsDescription.
  ///
  /// In en, this message translates to:
  /// **'A new word with its meaning and an example'**
  String get categoryEnglishWordsDescription;

  /// No description provided for @categorySoftwareTipsDescription.
  ///
  /// In en, this message translates to:
  /// **'Practical tips for writing better code'**
  String get categorySoftwareTipsDescription;

  /// No description provided for @categoryMotivationDescription.
  ///
  /// In en, this message translates to:
  /// **'A short thought to start your day'**
  String get categoryMotivationDescription;

  /// No description provided for @categoryGeneralKnowledgeDescription.
  ///
  /// In en, this message translates to:
  /// **'A surprising, checked fact'**
  String get categoryGeneralKnowledgeDescription;

  /// No description provided for @categoryEnglishIdioms.
  ///
  /// In en, this message translates to:
  /// **'English idiom'**
  String get categoryEnglishIdioms;

  /// No description provided for @categoryGermanWords.
  ///
  /// In en, this message translates to:
  /// **'German word'**
  String get categoryGermanWords;

  /// No description provided for @categorySpanishWords.
  ///
  /// In en, this message translates to:
  /// **'Spanish word'**
  String get categorySpanishWords;

  /// No description provided for @categoryFrenchWords.
  ///
  /// In en, this message translates to:
  /// **'French word'**
  String get categoryFrenchWords;

  /// No description provided for @categoryGitCommands.
  ///
  /// In en, this message translates to:
  /// **'Git command'**
  String get categoryGitCommands;

  /// No description provided for @categoryLinuxCommands.
  ///
  /// In en, this message translates to:
  /// **'Linux command'**
  String get categoryLinuxCommands;

  /// No description provided for @categorySqlTips.
  ///
  /// In en, this message translates to:
  /// **'SQL tip'**
  String get categorySqlTips;

  /// No description provided for @categoryKeyboardShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcut'**
  String get categoryKeyboardShortcuts;

  /// No description provided for @categoryScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get categoryScience;

  /// No description provided for @categorySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get categorySpace;

  /// No description provided for @categoryGeography.
  ///
  /// In en, this message translates to:
  /// **'Geography'**
  String get categoryGeography;

  /// No description provided for @categoryMathFormulas.
  ///
  /// In en, this message translates to:
  /// **'Math formula'**
  String get categoryMathFormulas;

  /// No description provided for @categoryProverbs.
  ///
  /// In en, this message translates to:
  /// **'Turkish proverb'**
  String get categoryProverbs;

  /// No description provided for @categoryPhilosophyConcepts.
  ///
  /// In en, this message translates to:
  /// **'Philosophy'**
  String get categoryPhilosophyConcepts;

  /// No description provided for @categoryPsychologyConcepts.
  ///
  /// In en, this message translates to:
  /// **'Psychology'**
  String get categoryPsychologyConcepts;

  /// No description provided for @categoryEtymology.
  ///
  /// In en, this message translates to:
  /// **'Word origins'**
  String get categoryEtymology;

  /// No description provided for @categoryEnglishIdiomsDescription.
  ///
  /// In en, this message translates to:
  /// **'An everyday idiom, its meaning and an example'**
  String get categoryEnglishIdiomsDescription;

  /// No description provided for @categoryGermanWordsDescription.
  ///
  /// In en, this message translates to:
  /// **'A German word with its article and an example'**
  String get categoryGermanWordsDescription;

  /// No description provided for @categorySpanishWordsDescription.
  ///
  /// In en, this message translates to:
  /// **'A Spanish word with its article and an example'**
  String get categorySpanishWordsDescription;

  /// No description provided for @categoryFrenchWordsDescription.
  ///
  /// In en, this message translates to:
  /// **'A French word with its article and an example'**
  String get categoryFrenchWordsDescription;

  /// No description provided for @categoryGitCommandsDescription.
  ///
  /// In en, this message translates to:
  /// **'One Git command and what it does'**
  String get categoryGitCommandsDescription;

  /// No description provided for @categoryLinuxCommandsDescription.
  ///
  /// In en, this message translates to:
  /// **'A Linux terminal command'**
  String get categoryLinuxCommandsDescription;

  /// No description provided for @categorySqlTipsDescription.
  ///
  /// In en, this message translates to:
  /// **'A query pattern that works in most databases'**
  String get categorySqlTipsDescription;

  /// No description provided for @categoryKeyboardShortcutsDescription.
  ///
  /// In en, this message translates to:
  /// **'A shortcut that saves you time'**
  String get categoryKeyboardShortcutsDescription;

  /// No description provided for @categoryScienceDescription.
  ///
  /// In en, this message translates to:
  /// **'A checked fact from physics, chemistry or biology'**
  String get categoryScienceDescription;

  /// No description provided for @categorySpaceDescription.
  ///
  /// In en, this message translates to:
  /// **'Planets, stars and space exploration'**
  String get categorySpaceDescription;

  /// No description provided for @categoryGeographyDescription.
  ///
  /// In en, this message translates to:
  /// **'A country, its capital and a short fact'**
  String get categoryGeographyDescription;

  /// No description provided for @categoryMathFormulasDescription.
  ///
  /// In en, this message translates to:
  /// **'A formula and what it tells you'**
  String get categoryMathFormulasDescription;

  /// No description provided for @categoryProverbsDescription.
  ///
  /// In en, this message translates to:
  /// **'A Turkish proverb and its meaning'**
  String get categoryProverbsDescription;

  /// No description provided for @categoryPhilosophyConceptsDescription.
  ///
  /// In en, this message translates to:
  /// **'A philosophical idea in plain words'**
  String get categoryPhilosophyConceptsDescription;

  /// No description provided for @categoryPsychologyConceptsDescription.
  ///
  /// In en, this message translates to:
  /// **'A concept about how we think and behave'**
  String get categoryPsychologyConceptsDescription;

  /// No description provided for @categoryEtymologyDescription.
  ///
  /// In en, this message translates to:
  /// **'Where an everyday word comes from'**
  String get categoryEtymologyDescription;

  /// No description provided for @groupLanguages.
  ///
  /// In en, this message translates to:
  /// **'Learn a language'**
  String get groupLanguages;

  /// No description provided for @groupSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get groupSoftware;

  /// No description provided for @groupKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get groupKnowledge;

  /// No description provided for @groupMind.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get groupMind;

  /// No description provided for @genderMasculine.
  ///
  /// In en, this message translates to:
  /// **'masculine'**
  String get genderMasculine;

  /// No description provided for @genderFeminine.
  ///
  /// In en, this message translates to:
  /// **'feminine'**
  String get genderFeminine;

  /// No description provided for @genderNeuter.
  ///
  /// In en, this message translates to:
  /// **'neuter'**
  String get genderNeuter;

  /// No description provided for @wordLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get wordLanguageEn;

  /// No description provided for @wordLanguageDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get wordLanguageDe;

  /// No description provided for @wordLanguageEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get wordLanguageEs;

  /// No description provided for @wordLanguageFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get wordLanguageFr;

  /// No description provided for @levelA1.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelA1;

  /// No description provided for @levelA2.
  ///
  /// In en, this message translates to:
  /// **'Elementary'**
  String get levelA2;

  /// No description provided for @levelB1.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelB1;

  /// No description provided for @levelB2.
  ///
  /// In en, this message translates to:
  /// **'Upper intermediate'**
  String get levelB2;

  /// No description provided for @levelC1.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelC1;

  /// No description provided for @targetLock.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get targetLock;

  /// No description provided for @targetHome.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get targetHome;

  /// No description provided for @targetBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get targetBoth;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @selectAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Select at least one'**
  String get selectAtLeastOne;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'The app and your daily content will use this language.'**
  String get onboardingLanguageBody;

  /// No description provided for @onboardingInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to learn?'**
  String get onboardingInterestsTitle;

  /// No description provided for @onboardingInterestsBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more. They take turns day by day.'**
  String get onboardingInterestsBody;

  /// No description provided for @onboardingLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Your language level'**
  String get onboardingLevelTitle;

  /// No description provided for @onboardingLevelBody.
  ///
  /// In en, this message translates to:
  /// **'Words are chosen for your level in each language. You can change it later.'**
  String get onboardingLevelBody;

  /// No description provided for @onboardingTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should it appear?'**
  String get onboardingTargetTitle;

  /// No description provided for @onboardingTargetBody.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get onboardingTargetBody;

  /// No description provided for @onboardingTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Which styles?'**
  String get onboardingTemplateTitle;

  /// No description provided for @onboardingTemplateBody.
  ///
  /// In en, this message translates to:
  /// **'Pick the style families you like, or turn off the surprise and choose one style.'**
  String get onboardingTemplateBody;

  /// No description provided for @onboardingApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'All set'**
  String get onboardingApplyTitle;

  /// No description provided for @onboardingApplyBody.
  ///
  /// In en, this message translates to:
  /// **'Dayleaf creates today\'s wallpaper on your phone and changes it every day. Setting a wallpaper needs no extra permission, and nothing leaves your device.'**
  String get onboardingApplyBody;

  /// No description provided for @onboardingApplyButton.
  ///
  /// In en, this message translates to:
  /// **'Set my wallpaper'**
  String get onboardingApplyButton;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get applyNow;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper updated'**
  String get applied;

  /// No description provided for @applyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set the wallpaper'**
  String get applyFailed;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @unfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get unfavorite;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @iKnowThis.
  ///
  /// In en, this message translates to:
  /// **'I know this'**
  String get iKnowThis;

  /// No description provided for @showAgain.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get showAgain;

  /// No description provided for @knownMarked.
  ///
  /// In en, this message translates to:
  /// **'This word won\'t be shown again'**
  String get knownMarked;

  /// No description provided for @repeatMarked.
  ///
  /// In en, this message translates to:
  /// **'This word will come back in 2 days'**
  String get repeatMarked;

  /// No description provided for @reviewBadge.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewBadge;

  /// No description provided for @noContent.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one interest in Settings.'**
  String get noContent;

  /// No description provided for @previewLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview of today\'s wallpaper'**
  String get previewLabel;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Content from previous days will appear here.'**
  String get historyEmpty;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No leaves yet'**
  String get historyEmptyTitle;

  /// No description provided for @historySample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get historySample;

  /// No description provided for @tryAnotherStyle.
  ///
  /// In en, this message translates to:
  /// **'Try another style'**
  String get tryAnotherStyle;

  /// No description provided for @tryAnotherStyleDone.
  ///
  /// In en, this message translates to:
  /// **'Just for today. Your style settings stay the same.'**
  String get tryAnotherStyleDone;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a wallpaper to keep it here.'**
  String get favoritesEmpty;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @meaningLanguage.
  ///
  /// In en, this message translates to:
  /// **'Meaning language'**
  String get meaningLanguage;

  /// No description provided for @meaningLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Meanings and translations appear in this language.'**
  String get meaningLanguageHint;

  /// No description provided for @settingsInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get settingsInterests;

  /// No description provided for @settingsLevel.
  ///
  /// In en, this message translates to:
  /// **'{language} level'**
  String settingsLevel(String language);

  /// No description provided for @settingsTarget.
  ///
  /// In en, this message translates to:
  /// **'Apply to'**
  String get settingsTarget;

  /// No description provided for @settingsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get settingsTemplate;

  /// No description provided for @settingsDailyChange.
  ///
  /// In en, this message translates to:
  /// **'Change every day'**
  String get settingsDailyChange;

  /// No description provided for @settingsDailyChangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A new wallpaper is set automatically each day.'**
  String get settingsDailyChangeSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily wallpapers created on your device from your interests. Works fully offline.'**
  String get aboutDescription;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code on GitHub'**
  String get aboutSourceCode;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get aboutLicenses;

  /// No description provided for @logoLabel.
  ///
  /// In en, this message translates to:
  /// **'Yusuf Ayçiçek\'s logo'**
  String get logoLabel;

  /// Month names, comma-separated, January first. Used on wallpapers.
  ///
  /// In en, this message translates to:
  /// **'January,February,March,April,May,June,July,August,September,October,November,December'**
  String get wpMonths;

  /// Weekday names, comma-separated, Monday first.
  ///
  /// In en, this message translates to:
  /// **'Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday'**
  String get wpWeekdays;

  /// No description provided for @wpLongDate.
  ///
  /// In en, this message translates to:
  /// **'{month} {day}, {year}'**
  String wpLongDate(int day, String month, int year);

  /// No description provided for @wpDayOfYear.
  ///
  /// In en, this message translates to:
  /// **'Day {n} of the year'**
  String wpDayOfYear(int n);

  /// No description provided for @wpDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} days left'**
  String wpDaysLeft(int n);

  /// No description provided for @wpWordOfDay.
  ///
  /// In en, this message translates to:
  /// **'Word of the day'**
  String get wpWordOfDay;

  /// No description provided for @wpKeyLevel.
  ///
  /// In en, this message translates to:
  /// **'level'**
  String get wpKeyLevel;

  /// No description provided for @wpKeyType.
  ///
  /// In en, this message translates to:
  /// **'type'**
  String get wpKeyType;

  /// No description provided for @wpKeyMeaning.
  ///
  /// In en, this message translates to:
  /// **'meaning'**
  String get wpKeyMeaning;

  /// No description provided for @wpKeyCategory.
  ///
  /// In en, this message translates to:
  /// **'category'**
  String get wpKeyCategory;

  /// No description provided for @posNoun.
  ///
  /// In en, this message translates to:
  /// **'noun'**
  String get posNoun;

  /// No description provided for @posVerb.
  ///
  /// In en, this message translates to:
  /// **'verb'**
  String get posVerb;

  /// No description provided for @posAdj.
  ///
  /// In en, this message translates to:
  /// **'adjective'**
  String get posAdj;

  /// No description provided for @posAdv.
  ///
  /// In en, this message translates to:
  /// **'adverb'**
  String get posAdv;

  /// No description provided for @posPhrase.
  ///
  /// In en, this message translates to:
  /// **'phrase'**
  String get posPhrase;

  /// No description provided for @styleSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise me every day'**
  String get styleSurprise;

  /// No description provided for @styleSurpriseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A different style every day from the families you pick'**
  String get styleSurpriseSubtitle;

  /// No description provided for @styleFamilies.
  ///
  /// In en, this message translates to:
  /// **'Style families'**
  String get styleFamilies;

  /// No description provided for @styleFamiliesHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the families you like. Each day one style from them is chosen.'**
  String get styleFamiliesHint;

  /// No description provided for @styleChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a style to use it every day.'**
  String get styleChooseHint;

  /// No description provided for @styleKeepOne.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one family.'**
  String get styleKeepOne;

  /// No description provided for @styleSummarySurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise · {n} families'**
  String styleSummarySurprise(int n);

  /// No description provided for @styleSummaryAll.
  ///
  /// In en, this message translates to:
  /// **'Surprise · all families'**
  String get styleSummaryAll;

  /// No description provided for @styleNamed.
  ///
  /// In en, this message translates to:
  /// **'{family} · {variant}'**
  String styleNamed(String family, String variant);

  /// The colour or variant part of a style name; the key is the end of the recipe name.
  ///
  /// In en, this message translates to:
  /// **'{variant, select, amber{Amber} blue{Blue} blue_pink{Blue & pink} board{Chalkboard} charcoal{Charcoal} classic{Classic} cream{Cream} dark{Dark} desert{Desert} dracula{Midnight violet} earth{Earth} forest{Forest} green_red{Green & red} grid{Grid} grid_green{Green grid} ink{Ink} ivory{Ivory} lined{Lined} mint{Mint} mustard{Mustard} navy{Navy} night{Night} ocean{Ocean} olive{Olive} orange_teal{Orange & teal} paper{Paper} pastel{Pastel} phosphor{Phosphor} pink_blue{Pink & blue} plum{Plum} red{Red} rose{Rose} sage{Sage} sea{Sea} sepia{Sepia} slate{Slate} solar{Solar} sunset{Sunset} teal{Teal} walnut{Walnut} yellow{Yellow} yellow_violet{Yellow & violet} other{{variant}}}'**
  String styleVariant(String variant);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A new leaf on your screen every day.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Each morning Dayleaf turns a word, a tip or an idea into your wallpaper. Everything stays on your phone.'**
  String get welcomeBody;

  /// No description provided for @pillNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get pillNoInternet;

  /// No description provided for @pillNoTracking.
  ///
  /// In en, this message translates to:
  /// **'No tracking'**
  String get pillNoTracking;

  /// No description provided for @pillNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get pillNoAds;

  /// No description provided for @welcomeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get welcomeLanguage;

  /// No description provided for @letsStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get letsStart;

  /// No description provided for @continueSelected.
  ///
  /// In en, this message translates to:
  /// **'Continue · {count} selected'**
  String continueSelected(int count);

  /// No description provided for @levelFor.
  ///
  /// In en, this message translates to:
  /// **'{language} level'**
  String levelFor(String language);

  /// No description provided for @surpriseBadge.
  ///
  /// In en, this message translates to:
  /// **'Surprise'**
  String get surpriseBadge;

  /// No description provided for @todayStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get todayStyle;

  /// No description provided for @todayScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get todayScreen;

  /// No description provided for @todayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get todayTomorrow;

  /// No description provided for @tomorrowNewLeaf.
  ///
  /// In en, this message translates to:
  /// **'A new leaf'**
  String get tomorrowNewLeaf;

  /// No description provided for @tomorrowOff.
  ///
  /// In en, this message translates to:
  /// **'Daily change is off'**
  String get tomorrowOff;

  /// No description provided for @settingsGroupContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get settingsGroupContent;

  /// No description provided for @settingsGroupLook.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsGroupLook;

  /// No description provided for @settingsGroupScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get settingsGroupScreen;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String stepOf(int current, int total);

  /// No description provided for @categoryMyList.
  ///
  /// In en, this message translates to:
  /// **'My list'**
  String get categoryMyList;

  /// No description provided for @categoryMyListDescription.
  ///
  /// In en, this message translates to:
  /// **'Your own words, quotes and notes'**
  String get categoryMyListDescription;

  /// No description provided for @myListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a word, a quote or a note. It takes its turn on your wallpaper.'**
  String get myListEmpty;

  /// No description provided for @myListAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get myListAdd;

  /// No description provided for @myListEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get myListEdit;

  /// No description provided for @myListDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get myListDelete;

  /// No description provided for @myListDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get myListDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @myListText.
  ///
  /// In en, this message translates to:
  /// **'Word, quote or note'**
  String get myListText;

  /// No description provided for @myListDetail.
  ///
  /// In en, this message translates to:
  /// **'Meaning or detail (optional)'**
  String get myListDetail;

  /// No description provided for @myListUse.
  ///
  /// In en, this message translates to:
  /// **'Show on the wallpaper'**
  String get myListUse;

  /// No description provided for @myListImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get myListImport;

  /// No description provided for @myListExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get myListExport;

  /// No description provided for @myListFormat.
  ///
  /// In en, this message translates to:
  /// **'Text or CSV file: one item per line, as “text,detail”.'**
  String get myListFormat;

  /// No description provided for @myListImported.
  ///
  /// In en, this message translates to:
  /// **'Added: {added} · Skipped: {skipped}'**
  String myListImported(int added, int skipped);

  /// No description provided for @myListImportFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read'**
  String get myListImportFailed;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @progressStreak.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{day in a row} other{days in a row}}'**
  String progressStreak(int n);

  /// No description provided for @progressShown.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{leaf shown} other{leaves shown}}'**
  String progressShown(int n);

  /// No description provided for @progressLearned.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{word learned} other{words learned}}'**
  String progressLearned(int n);

  /// No description provided for @progressWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 12 weeks'**
  String get progressWeeks;

  /// No description provided for @progressWeeksSummary.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day with a leaf} other{{n} days with a leaf}}'**
  String progressWeeksSummary(int n);

  /// No description provided for @progressLegendNone.
  ///
  /// In en, this message translates to:
  /// **'No leaf'**
  String get progressLegendNone;

  /// No description provided for @progressLegendLeaf.
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get progressLegendLeaf;

  /// No description provided for @progressLegendMark.
  ///
  /// In en, this message translates to:
  /// **'You marked an item'**
  String get progressLegendMark;

  /// No description provided for @progressHint.
  ///
  /// In en, this message translates to:
  /// **'Mark items with “{know}” or “{again}” on the Today screen to fill in the darker squares.'**
  String progressHint(String know, String again);

  /// No description provided for @settingsShowProgress.
  ///
  /// In en, this message translates to:
  /// **'Show progress'**
  String get settingsShowProgress;

  /// No description provided for @settingsTwiceDaily.
  ///
  /// In en, this message translates to:
  /// **'Two leaves a day'**
  String get settingsTwiceDaily;

  /// No description provided for @settingsTwiceDailySubtitle.
  ///
  /// In en, this message translates to:
  /// **'One in the morning and another from 6 pm. The evening one may take a few hours to appear; opening the app brings it at once.'**
  String get settingsTwiceDailySubtitle;

  /// No description provided for @slotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get slotMorning;

  /// No description provided for @slotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get slotEvening;

  /// No description provided for @settingsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your own photo'**
  String get settingsPhoto;

  /// No description provided for @photoOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get photoOn;

  /// No description provided for @photoOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get photoOff;

  /// No description provided for @photoHint.
  ///
  /// In en, this message translates to:
  /// **'Used as a blurred, darkened background behind the text. The photo is copied into the app and never leaves your phone.'**
  String get photoHint;

  /// No description provided for @photoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get photoChoose;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change the photo'**
  String get photoChange;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get photoRemove;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be opened'**
  String get photoFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
