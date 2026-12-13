import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'hamza_app'**
  String get appName;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your manager account'**
  String get signInSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @secureAndTrusted.
  ///
  /// In en, this message translates to:
  /// **'Secure & Trusted'**
  String get secureAndTrusted;

  /// No description provided for @optionLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get optionLight;

  /// No description provided for @optionDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get optionDark;

  /// No description provided for @optionSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get optionSystem;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app language. The layout direction follows it.'**
  String get languageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some of the entered data is invalid.'**
  String get errorValidation;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'A server error occurred. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorManagerOnly.
  ///
  /// In en, this message translates to:
  /// **'This app is for managers only.'**
  String get errorManagerOnly;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'Your account is inactive or your company is suspended.'**
  String get errorAccountDisabled;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register your company to get started'**
  String get createAccountSubtitle;

  /// No description provided for @managerName.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get managerName;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyName;

  /// No description provided for @companyNameEn.
  ///
  /// In en, this message translates to:
  /// **'Company name in English (optional)'**
  String get companyNameEn;

  /// No description provided for @teamSize.
  ///
  /// In en, this message translates to:
  /// **'Team size'**
  String get teamSize;

  /// No description provided for @teamSize1to5.
  ///
  /// In en, this message translates to:
  /// **'1–5 people'**
  String get teamSize1to5;

  /// No description provided for @teamSize6to20.
  ///
  /// In en, this message translates to:
  /// **'6–20 people'**
  String get teamSize6to20;

  /// No description provided for @teamSize21to50.
  ///
  /// In en, this message translates to:
  /// **'21–50 people'**
  String get teamSize21to50;

  /// No description provided for @teamSize51to100.
  ///
  /// In en, this message translates to:
  /// **'51–100 people'**
  String get teamSize51to100;

  /// No description provided for @teamSize101plus.
  ///
  /// In en, this message translates to:
  /// **'More than 100 people'**
  String get teamSize101plus;

  /// No description provided for @verifyVia.
  ///
  /// In en, this message translates to:
  /// **'Verify using'**
  String get verifyVia;

  /// No description provided for @channelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get channelEmail;

  /// No description provided for @channelWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get channelWhatsapp;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number with country code'**
  String get phoneNumber;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsMismatch;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number, e.g. +9639XXXXXXXX.'**
  String get invalidPhone;

  /// No description provided for @fieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please check this field.'**
  String get fieldInvalid;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountYet;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your account'**
  String get verifyTitle;

  /// No description provided for @verifySubtitleEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}.'**
  String verifySubtitleEmail(String email);

  /// No description provided for @verifySubtitleWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {phone} on WhatsApp.'**
  String verifySubtitleWhatsapp(String phone);

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent.'**
  String get codeResent;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect or has expired.'**
  String get errorInvalidCode;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddTitle;

  /// No description provided for @quickAddTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get quickAddTask;

  /// No description provided for @quickAddProject.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get quickAddProject;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'re working on this feature. It will be available soon.'**
  String get comingSoonSubtitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @featureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This section is not available for your company.'**
  String get featureUnavailable;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name} 👋'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get more done today'**
  String get homeGreetingSubtitle;

  /// No description provided for @statEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get statEmployees;

  /// No description provided for @statOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statOverdue;

  /// No description provided for @statCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statCompleted;

  /// No description provided for @statProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get statProjects;

  /// No description provided for @completionTitle.
  ///
  /// In en, this message translates to:
  /// **'Task completion'**
  String get completionTitle;

  /// No description provided for @completionOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} tasks completed'**
  String completionOfTotal(int completed, int total);

  /// No description provided for @completionNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get completionNoTasks;

  /// No description provided for @overdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String overdueCount(int count);

  /// No description provided for @unassignedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unassigned'**
  String unassignedCount(int count);

  /// No description provided for @upcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming tasks'**
  String get upcomingTasks;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @noUpcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'No upcoming tasks.'**
  String get noUpcomingTasks;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @tasksSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksSectionTitle;

  /// No description provided for @projectsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsSectionTitle;

  /// No description provided for @ticketRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee requests'**
  String get ticketRequestsTitle;

  /// No description provided for @byStatus.
  ///
  /// In en, this message translates to:
  /// **'By status'**
  String get byStatus;

  /// No description provided for @allTasksOnTime.
  ///
  /// In en, this message translates to:
  /// **'All tasks are on schedule'**
  String get allTasksOnTime;

  /// No description provided for @overdueTasksBanner.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue tasks'**
  String overdueTasksBanner(int count);

  /// No description provided for @statusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get statusNotStarted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusBlocked.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get statusBlocked;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @ticketPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ticketPending;

  /// No description provided for @ticketApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get ticketApproved;

  /// No description provided for @ticketRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ticketRejected;

  /// No description provided for @ticketInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get ticketInProgress;

  /// No description provided for @ticketCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ticketCompleted;

  /// No description provided for @workReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Work reports'**
  String get workReportsTitle;

  /// No description provided for @reportsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get reportsToday;

  /// No description provided for @reportsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get reportsThisWeek;

  /// No description provided for @reportsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get reportsThisMonth;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {time}'**
  String lastUpdated(String time);

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get sectionSections;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use the app.'**
  String get signOutConfirmBody;

  /// No description provided for @moreTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get moreTeam;

  /// No description provided for @moreTicketRequests.
  ///
  /// In en, this message translates to:
  /// **'Employee requests'**
  String get moreTicketRequests;

  /// No description provided for @moreAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get moreAnnouncements;

  /// No description provided for @moreSharedFiles.
  ///
  /// In en, this message translates to:
  /// **'Shared files'**
  String get moreSharedFiles;

  /// No description provided for @moreWorkReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get moreWorkReports;

  /// No description provided for @morePlatforms.
  ///
  /// In en, this message translates to:
  /// **'Accounts & platforms'**
  String get morePlatforms;

  /// No description provided for @moreAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get moreAuditLogs;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersTitle;

  /// No description provided for @membersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your team and send join invitations'**
  String get membersSubtitle;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMember;

  /// No description provided for @addPosition.
  ///
  /// In en, this message translates to:
  /// **'Add job title'**
  String get addPosition;

  /// No description provided for @tabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get tabMembers;

  /// No description provided for @tabPositions.
  ///
  /// In en, this message translates to:
  /// **'Job titles'**
  String get tabPositions;

  /// No description provided for @tabInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get tabInvitations;

  /// No description provided for @searchMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email...'**
  String get searchMembersHint;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter members'**
  String get filterTitle;

  /// No description provided for @filterRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get filterRole;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @noPosition.
  ///
  /// In en, this message translates to:
  /// **'No job title'**
  String get noPosition;

  /// No description provided for @membersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get membersEmpty;

  /// No description provided for @membersNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching results.'**
  String get membersNoResults;

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @actionChangePosition.
  ///
  /// In en, this message translates to:
  /// **'Change job title'**
  String get actionChangePosition;

  /// No description provided for @actionActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate account'**
  String get actionActivate;

  /// No description provided for @actionDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate account'**
  String get actionDeactivate;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete member'**
  String get actionDelete;

  /// No description provided for @choosePosition.
  ///
  /// In en, this message translates to:
  /// **'Choose job title'**
  String get choosePosition;

  /// No description provided for @removePosition.
  ///
  /// In en, this message translates to:
  /// **'Remove job title'**
  String get removePosition;

  /// No description provided for @deleteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete member?'**
  String get deleteMemberTitle;

  /// No description provided for @deleteMemberBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from the company.'**
  String deleteMemberBody(String name);

  /// No description provided for @deactivateMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate account?'**
  String get deactivateMemberTitle;

  /// No description provided for @deactivateMemberBody.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be able to sign in until you reactivate the account.'**
  String deactivateMemberBody(String name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get changesSaved;

  /// No description provided for @memberDeleted.
  ///
  /// In en, this message translates to:
  /// **'Member deleted.'**
  String get memberDeleted;

  /// No description provided for @positionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No job titles yet.'**
  String get positionsEmpty;

  /// No description provided for @positionNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Job title name'**
  String get positionNameLabel;

  /// No description provided for @positionActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get positionActiveLabel;

  /// No description provided for @newPositionTitle.
  ///
  /// In en, this message translates to:
  /// **'New job title'**
  String get newPositionTitle;

  /// No description provided for @editPositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit job title'**
  String get editPositionTitle;

  /// No description provided for @positionCreated.
  ///
  /// In en, this message translates to:
  /// **'Job title added.'**
  String get positionCreated;

  /// No description provided for @invitationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No invitations.'**
  String get invitationsEmpty;

  /// No description provided for @inviteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a new member'**
  String get inviteMemberTitle;

  /// No description provided for @inviteMemberHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email an invitation so the member can create an account and join your team.'**
  String get inviteMemberHint;

  /// No description provided for @positionFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get positionFieldLabel;

  /// No description provided for @sendInvitation.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get sendInvitation;

  /// No description provided for @invitationSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent.'**
  String get invitationSent;

  /// No description provided for @noActivePositions.
  ///
  /// In en, this message translates to:
  /// **'Add an active job title first so you can send invitations.'**
  String get noActivePositions;

  /// No description provided for @invitationPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get invitationPending;

  /// No description provided for @invitationAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get invitationAccepted;

  /// No description provided for @invitationExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get invitationExpired;

  /// No description provided for @invitationRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get invitationRevoked;

  /// No description provided for @revokeInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke invitation?'**
  String get revokeInvitationTitle;

  /// No description provided for @revokeInvitationBody.
  ///
  /// In en, this message translates to:
  /// **'{email} won\'t be able to join with this invitation.'**
  String revokeInvitationBody(String email);

  /// No description provided for @revokeInvitation.
  ///
  /// In en, this message translates to:
  /// **'Revoke invitation'**
  String get revokeInvitation;

  /// No description provided for @invitationRevokedDone.
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked.'**
  String get invitationRevokedDone;

  /// No description provided for @timeAgoNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeAgoNow;

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeAgoHours(int count);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeAgoDays(int count);

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @projectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse all your company\'s projects and keep an eye on deadlines.'**
  String get projectsSubtitle;

  /// No description provided for @searchProjectsHint.
  ///
  /// In en, this message translates to:
  /// **'Search projects...'**
  String get searchProjectsHint;

  /// No description provided for @newProject.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get newProject;

  /// No description provided for @projectsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total projects'**
  String get projectsTotal;

  /// No description provided for @projectsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No projects yet.'**
  String get projectsEmpty;

  /// No description provided for @projectsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No projects match your search or filters.'**
  String get projectsNoResults;

  /// No description provided for @filterProjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter projects'**
  String get filterProjectsTitle;

  /// No description provided for @filterPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get filterPriority;

  /// No description provided for @filterDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get filterDateRange;

  /// No description provided for @filterFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get filterFrom;

  /// No description provided for @filterTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get filterTo;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Due today} =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @daysOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day overdue} other{{count} days overdue}}'**
  String daysOverdue(int count);

  /// No description provided for @projectDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Project details'**
  String get projectDetailsTitle;

  /// No description provided for @projectDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get projectDurationTitle;

  /// No description provided for @projectStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get projectStart;

  /// No description provided for @projectEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get projectEnd;

  /// No description provided for @projectDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get projectDescriptionTitle;

  /// No description provided for @projectTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get projectTeamTitle;

  /// No description provided for @projectCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get projectCreatedBy;

  /// No description provided for @projectDevelopers.
  ///
  /// In en, this message translates to:
  /// **'Assigned developers'**
  String get projectDevelopers;

  /// No description provided for @projectNoTeam.
  ///
  /// In en, this message translates to:
  /// **'No developers assigned yet.'**
  String get projectNoTeam;

  /// No description provided for @projectAttachmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get projectAttachmentsTitle;

  /// No description provided for @projectNoAttachments.
  ///
  /// In en, this message translates to:
  /// **'No attachments.'**
  String get projectNoAttachments;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @projectTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Project tasks'**
  String get projectTasksTitle;

  /// No description provided for @projectNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this project yet.'**
  String get projectNoTasks;

  /// No description provided for @projectTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get projectTabDetails;

  /// No description provided for @projectTabTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get projectTabTasks;

  /// No description provided for @projectTabComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get projectTabComments;

  /// No description provided for @projectTabMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get projectTabMedia;

  /// No description provided for @projectTimeCaption.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get projectTimeCaption;

  /// No description provided for @projectPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get projectPriorityLabel;

  /// No description provided for @projectStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get projectStatusLabel;

  /// No description provided for @projectCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get projectCompletionTitle;

  /// No description provided for @projectViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get projectViewDetails;

  /// No description provided for @projectTasksInProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} in progress'**
  String projectTasksInProgress(int count);

  /// No description provided for @projectTasksRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String projectTasksRemaining(int count);

  /// No description provided for @projectManageTasks.
  ///
  /// In en, this message translates to:
  /// **'Manage tasks'**
  String get projectManageTasks;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @projectMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos & videos'**
  String get projectMediaTitle;

  /// No description provided for @projectFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get projectFilesTitle;

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file. Check your connection and try again.'**
  String get fileOpenFailed;

  /// No description provided for @fileNoApp.
  ///
  /// In en, this message translates to:
  /// **'No app on this device can open this file.'**
  String get fileNoApp;

  /// No description provided for @commentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get commentsEmpty;

  /// No description provided for @commentsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Start the conversation with your team.'**
  String get commentsEmptyHint;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get commentHint;

  /// No description provided for @commentReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get commentReplyHint;

  /// No description provided for @commentReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String commentReplyingTo(String name);

  /// No description provided for @commentEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing comment'**
  String get commentEditing;

  /// No description provided for @commentReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get commentReply;

  /// No description provided for @commentLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get commentLike;

  /// No description provided for @commentEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get commentEdited;

  /// No description provided for @commentNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get commentNew;

  /// No description provided for @commentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get commentDeleteTitle;

  /// No description provided for @commentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This comment will be deleted permanently.'**
  String get commentDeleteBody;

  /// No description provided for @commentViewReplies.
  ///
  /// In en, this message translates to:
  /// **'View replies ({count})'**
  String commentViewReplies(int count);

  /// No description provided for @commentLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more comments'**
  String get commentLoadMore;

  /// No description provided for @commentAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach files'**
  String get commentAttach;

  /// No description provided for @commentSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commentSend;

  /// No description provided for @commentMaxFiles.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {count} files.'**
  String commentMaxFiles(int count);

  /// No description provided for @commentFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{name} is larger than 10 MB.'**
  String commentFileTooLarge(String name);

  /// No description provided for @projectFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get projectFormEditTitle;

  /// No description provided for @projectFormPreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get projectFormPreview;

  /// No description provided for @projectFormPreviewName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectFormPreviewName;

  /// No description provided for @projectFormBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get projectFormBasics;

  /// No description provided for @projectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectNameLabel;

  /// No description provided for @projectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Customer mobile app'**
  String get projectNameHint;

  /// No description provided for @projectNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a project name.'**
  String get projectNameRequired;

  /// No description provided for @projectNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The name can\'t exceed 255 characters.'**
  String get projectNameTooLong;

  /// No description provided for @projectDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What is this project about? (optional)'**
  String get projectDescriptionHint;

  /// No description provided for @projectFormSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get projectFormSchedule;

  /// No description provided for @projectDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String projectDurationDays(int count);

  /// No description provided for @projectPresetWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get projectPresetWeek;

  /// No description provided for @projectPresetTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get projectPresetTwoWeeks;

  /// No description provided for @projectPresetMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get projectPresetMonth;

  /// No description provided for @projectPresetThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get projectPresetThreeMonths;

  /// No description provided for @projectPresetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick duration'**
  String get projectPresetsLabel;

  /// No description provided for @projectFormStatusPriority.
  ///
  /// In en, this message translates to:
  /// **'Status & priority'**
  String get projectFormStatusPriority;

  /// No description provided for @projectFormTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get projectFormTeam;

  /// No description provided for @projectFormAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get projectFormAddMember;

  /// No description provided for @projectFormPickMembers.
  ///
  /// In en, this message translates to:
  /// **'Choose team members'**
  String get projectFormPickMembers;

  /// No description provided for @projectFormSearchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get projectFormSearchMembers;

  /// No description provided for @projectFormNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members found.'**
  String get projectFormNoMembers;

  /// No description provided for @projectFormMembersSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String projectFormMembersSelected(int count);

  /// No description provided for @projectFormDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get projectFormDone;

  /// No description provided for @projectFormNoTeamSelected.
  ///
  /// In en, this message translates to:
  /// **'No one assigned yet.'**
  String get projectFormNoTeamSelected;

  /// No description provided for @projectFormAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get projectFormAttachments;

  /// No description provided for @projectFormAddFiles.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get projectFormAddFiles;

  /// No description provided for @projectFormFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} files, 10 MB each'**
  String projectFormFilesHint(int max);

  /// No description provided for @projectFormNewFile.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get projectFormNewFile;

  /// No description provided for @projectFormMaxFiles.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {max} files.'**
  String projectFormMaxFiles(int max);

  /// No description provided for @projectFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get projectFormCreate;

  /// No description provided for @projectFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get projectFormSave;

  /// No description provided for @projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created.'**
  String get projectCreated;

  /// No description provided for @projectUpdated.
  ///
  /// In en, this message translates to:
  /// **'Project updated.'**
  String get projectUpdated;

  /// No description provided for @projectDeleted.
  ///
  /// In en, this message translates to:
  /// **'Project deleted.'**
  String get projectDeleted;

  /// No description provided for @projectDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete project?'**
  String get projectDeleteTitle;

  /// No description provided for @projectDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its data will be deleted. This can\'t be undone.'**
  String projectDeleteBody(String name);

  /// No description provided for @projectDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get projectDiscardTitle;

  /// No description provided for @projectDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get projectDiscardBody;

  /// No description provided for @projectDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get projectDiscardConfirm;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @tasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Standalone tasks that are not part of a project.'**
  String get tasksSubtitle;

  /// No description provided for @searchTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks...'**
  String get searchTasksHint;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @tasksTotal.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get tasksTotal;

  /// No description provided for @tasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No standalone tasks yet.'**
  String get tasksEmpty;

  /// No description provided for @tasksNoResults.
  ///
  /// In en, this message translates to:
  /// **'No tasks match your search or filters.'**
  String get tasksNoResults;

  /// No description provided for @filterTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter tasks'**
  String get filterTasksTitle;

  /// No description provided for @taskAssigneesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String taskAssigneesDone(int done, int total);

  /// No description provided for @taskFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskFormEditTitle;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Review the monthly report'**
  String get taskTitleHint;

  /// No description provided for @taskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the task title.'**
  String get taskTitleRequired;

  /// No description provided for @taskTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'The title must be 255 characters or fewer.'**
  String get taskTitleTooLong;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done? (optional)'**
  String get taskDescriptionHint;

  /// No description provided for @taskFormPreviewName.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskFormPreviewName;

  /// No description provided for @taskFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get taskFormCreate;

  /// No description provided for @taskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created.'**
  String get taskCreated;

  /// No description provided for @taskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task updated.'**
  String get taskUpdated;

  /// No description provided for @taskTeamRequired.
  ///
  /// In en, this message translates to:
  /// **'Assign at least one team member.'**
  String get taskTeamRequired;

  /// No description provided for @taskFormInProject.
  ///
  /// In en, this message translates to:
  /// **'In project: {name}'**
  String taskFormInProject(String name);

  /// No description provided for @taskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetailsTitle;

  /// No description provided for @taskProgressCaption.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskProgressCaption;

  /// No description provided for @taskAssigneesTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get taskAssigneesTitle;

  /// No description provided for @taskNoAssignees.
  ///
  /// In en, this message translates to:
  /// **'No one is assigned to this task.'**
  String get taskNoAssignees;

  /// No description provided for @taskAssigneeDoneOn.
  ///
  /// In en, this message translates to:
  /// **'Finished on {date}'**
  String taskAssigneeDoneOn(String date);

  /// No description provided for @taskDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete task?'**
  String get taskDeleteTitle;

  /// No description provided for @taskDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” and its comments and attachments will be permanently deleted.'**
  String taskDeleteBody(String title);

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted.'**
  String get taskDeleted;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeAgoMinutes(int count);

  /// No description provided for @notifTabUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifTabUnread;

  /// No description provided for @notifTabRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notifTabRead;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifMarkAllRead;

  /// No description provided for @notifAllMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get notifAllMarkedRead;

  /// No description provided for @notifEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notifEmptyAll;

  /// No description provided for @notifEmptyUnread.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notifEmptyUnread;

  /// No description provided for @notifEmptyRead.
  ///
  /// In en, this message translates to:
  /// **'No read notifications yet'**
  String get notifEmptyRead;

  /// No description provided for @notifTitleTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task Completed'**
  String get notifTitleTaskCompleted;

  /// No description provided for @notifTitleTaskAssigned.
  ///
  /// In en, this message translates to:
  /// **'Task Assigned'**
  String get notifTitleTaskAssigned;

  /// No description provided for @notifTitleTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get notifTitleTaskCreated;

  /// No description provided for @notifTitleTaskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task Updated'**
  String get notifTitleTaskUpdated;

  /// No description provided for @notifTitleTaskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task Deleted'**
  String get notifTitleTaskDeleted;

  /// No description provided for @notifTitleProjectCreated.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get notifTitleProjectCreated;

  /// No description provided for @notifTitleProjectUpdated.
  ///
  /// In en, this message translates to:
  /// **'Project Updated'**
  String get notifTitleProjectUpdated;

  /// No description provided for @notifTitleProjectDeleted.
  ///
  /// In en, this message translates to:
  /// **'Project Deleted'**
  String get notifTitleProjectDeleted;

  /// No description provided for @notifTitleComment.
  ///
  /// In en, this message translates to:
  /// **'New Comment'**
  String get notifTitleComment;

  /// No description provided for @notifTitleMember.
  ///
  /// In en, this message translates to:
  /// **'Team Update'**
  String get notifTitleMember;

  /// No description provided for @notifTitleTicket.
  ///
  /// In en, this message translates to:
  /// **'Employee Request'**
  String get notifTitleTicket;

  /// No description provided for @notifTitleAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get notifTitleAnnouncement;

  /// No description provided for @notifTitleWorkReport.
  ///
  /// In en, this message translates to:
  /// **'Work Report'**
  String get notifTitleWorkReport;

  /// No description provided for @notifTitleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notifTitleGeneric;

  /// No description provided for @permRolesView.
  ///
  /// In en, this message translates to:
  /// **'View roles & permissions'**
  String get permRolesView;

  /// No description provided for @permRolesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage sub-roles'**
  String get permRolesManage;

  /// No description provided for @permRolesAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign roles & permissions to subordinates'**
  String get permRolesAssign;

  /// No description provided for @permProjectsViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all projects'**
  String get permProjectsViewAll;

  /// No description provided for @permProjectsViewSubordinates.
  ///
  /// In en, this message translates to:
  /// **'View subordinates\' projects'**
  String get permProjectsViewSubordinates;

  /// No description provided for @permProjectsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create projects'**
  String get permProjectsCreate;

  /// No description provided for @permProjectsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Edit projects'**
  String get permProjectsUpdate;

  /// No description provided for @permProjectsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete projects'**
  String get permProjectsDelete;

  /// No description provided for @permTasksViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all tasks'**
  String get permTasksViewAll;

  /// No description provided for @permTasksViewSubordinates.
  ///
  /// In en, this message translates to:
  /// **'View subordinates\' tasks'**
  String get permTasksViewSubordinates;

  /// No description provided for @permTasksCreate.
  ///
  /// In en, this message translates to:
  /// **'Create tasks'**
  String get permTasksCreate;

  /// No description provided for @permTasksUpdate.
  ///
  /// In en, this message translates to:
  /// **'Edit tasks'**
  String get permTasksUpdate;

  /// No description provided for @permTasksDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete tasks'**
  String get permTasksDelete;

  /// No description provided for @permTasksChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change task status'**
  String get permTasksChangeStatus;

  /// No description provided for @permWorkReportsViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all work reports'**
  String get permWorkReportsViewAll;

  /// No description provided for @permWorkReportsViewSubordinates.
  ///
  /// In en, this message translates to:
  /// **'View subordinates\' work reports'**
  String get permWorkReportsViewSubordinates;

  /// No description provided for @permTicketRequestsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage employee requests'**
  String get permTicketRequestsManage;

  /// No description provided for @permTicketRequestsViewSubordinates.
  ///
  /// In en, this message translates to:
  /// **'View subordinates\' requests'**
  String get permTicketRequestsViewSubordinates;

  /// No description provided for @permAnnouncementsManage.
  ///
  /// In en, this message translates to:
  /// **'Publish and manage announcements'**
  String get permAnnouncementsManage;

  /// No description provided for @permSharedDocumentsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage shared documents'**
  String get permSharedDocumentsManage;

  /// No description provided for @permArchiveView.
  ///
  /// In en, this message translates to:
  /// **'View the electronic archive'**
  String get permArchiveView;

  /// No description provided for @permArchiveDownload.
  ///
  /// In en, this message translates to:
  /// **'Download archive documents'**
  String get permArchiveDownload;

  /// No description provided for @permArchiveCreate.
  ///
  /// In en, this message translates to:
  /// **'Add archive documents'**
  String get permArchiveCreate;

  /// No description provided for @permArchiveUpdate.
  ///
  /// In en, this message translates to:
  /// **'Edit archive documents'**
  String get permArchiveUpdate;

  /// No description provided for @permArchiveDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete archive documents'**
  String get permArchiveDelete;

  /// No description provided for @permArchiveCategoriesManage.
  ///
  /// In en, this message translates to:
  /// **'Manage archive categories'**
  String get permArchiveCategoriesManage;

  /// No description provided for @permArchiveRemindersReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive archive reminders'**
  String get permArchiveRemindersReceive;

  /// No description provided for @permPlatformsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage platforms and their accounts'**
  String get permPlatformsManage;

  /// No description provided for @permUsersView.
  ///
  /// In en, this message translates to:
  /// **'View company members'**
  String get permUsersView;

  /// No description provided for @permUsersManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subordinates (activate, job title, delete)'**
  String get permUsersManage;

  /// No description provided for @permUsersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite new members'**
  String get permUsersInvite;

  /// No description provided for @permPositionsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage job titles'**
  String get permPositionsManage;

  /// No description provided for @permDashboardView.
  ///
  /// In en, this message translates to:
  /// **'View the statistics dashboard'**
  String get permDashboardView;

  /// No description provided for @permAuditLogsView.
  ///
  /// In en, this message translates to:
  /// **'View the audit log'**
  String get permAuditLogsView;

  /// No description provided for @permCommentsModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate others\' comments'**
  String get permCommentsModerate;

  /// No description provided for @permGroupGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get permGroupGeneral;

  /// No description provided for @permGroupProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get permGroupProjects;

  /// No description provided for @permGroupTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get permGroupTasks;

  /// No description provided for @permGroupWorkReports.
  ///
  /// In en, this message translates to:
  /// **'Work reports'**
  String get permGroupWorkReports;

  /// No description provided for @permGroupTicketRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get permGroupTicketRequests;

  /// No description provided for @permGroupAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get permGroupAnnouncements;

  /// No description provided for @permGroupSharedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Shared documents'**
  String get permGroupSharedDocuments;

  /// No description provided for @permGroupArchive.
  ///
  /// In en, this message translates to:
  /// **'Electronic archive'**
  String get permGroupArchive;

  /// No description provided for @permGroupPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get permGroupPlatforms;

  /// No description provided for @permGroupDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get permGroupDashboard;

  /// No description provided for @permGroupAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get permGroupAuditLogs;

  /// No description provided for @moreRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles & permissions'**
  String get moreRoles;

  /// No description provided for @rolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Roles & permissions'**
  String get rolesTitle;

  /// No description provided for @rolesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your team hierarchy and set what each role can do.'**
  String get rolesSubtitle;

  /// No description provided for @searchRolesHint.
  ///
  /// In en, this message translates to:
  /// **'Search roles…'**
  String get searchRolesHint;

  /// No description provided for @rolesCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get rolesCompany;

  /// No description provided for @rolesCompanyTopLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level in the system'**
  String get rolesCompanyTopLevel;

  /// No description provided for @rolesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No roles yet. Create the first one.'**
  String get rolesEmpty;

  /// No description provided for @rolesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No roles match your search.'**
  String get rolesNoResults;

  /// No description provided for @newRole.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get newRole;

  /// No description provided for @roleNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get roleNoDescription;

  /// No description provided for @rolePermissionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 permission} other{{count} permissions}}'**
  String rolePermissionsCount(int count);

  /// No description provided for @roleMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String roleMembersCount(int count);

  /// No description provided for @roleChildrenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sub-role} other{{count} sub-roles}}'**
  String roleChildrenCount(int count);

  /// No description provided for @roleDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Role details'**
  String get roleDetailsTitle;

  /// No description provided for @roleGrantedPermissions.
  ///
  /// In en, this message translates to:
  /// **'Granted permissions'**
  String get roleGrantedPermissions;

  /// No description provided for @roleAssignedMembers.
  ///
  /// In en, this message translates to:
  /// **'Assigned members'**
  String get roleAssignedMembers;

  /// No description provided for @roleChildRoles.
  ///
  /// In en, this message translates to:
  /// **'Direct sub-roles'**
  String get roleChildRoles;

  /// No description provided for @roleNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members are assigned to this role.'**
  String get roleNoMembers;

  /// No description provided for @roleNoChildren.
  ///
  /// In en, this message translates to:
  /// **'No sub-roles under this role.'**
  String get roleNoChildren;

  /// No description provided for @roleNoPermissions.
  ///
  /// In en, this message translates to:
  /// **'This role has no permissions yet.'**
  String get roleNoPermissions;

  /// No description provided for @roleShowPermissions.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get roleShowPermissions;

  /// No description provided for @roleHidePermissions.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get roleHidePermissions;

  /// No description provided for @roleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit role'**
  String get roleEdit;

  /// No description provided for @roleAssignMembers.
  ///
  /// In en, this message translates to:
  /// **'Assign members'**
  String get roleAssignMembers;

  /// No description provided for @roleAddChild.
  ///
  /// In en, this message translates to:
  /// **'Add sub-role'**
  String get roleAddChild;

  /// No description provided for @roleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get roleDelete;

  /// No description provided for @roleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this role?'**
  String get roleDeleteTitle;

  /// No description provided for @roleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The role “{name}” will be deleted permanently.'**
  String roleDeleteBody(String name);

  /// No description provided for @roleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Role deleted'**
  String get roleDeleted;

  /// No description provided for @roleDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'This role can\'t be deleted while it has sub-roles or active members.'**
  String get roleDeleteBlocked;

  /// No description provided for @roleFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new role'**
  String get roleFormNewTitle;

  /// No description provided for @roleFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit role'**
  String get roleFormEditTitle;

  /// No description provided for @roleStepInfo.
  ///
  /// In en, this message translates to:
  /// **'Role details'**
  String get roleStepInfo;

  /// No description provided for @roleStepPlace.
  ///
  /// In en, this message translates to:
  /// **'Position in tree'**
  String get roleStepPlace;

  /// No description provided for @roleStepPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get roleStepPermissions;

  /// No description provided for @roleStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review & save'**
  String get roleStepReview;

  /// No description provided for @roleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get roleNameLabel;

  /// No description provided for @roleNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the role name'**
  String get roleNameHint;

  /// No description provided for @roleNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the role name'**
  String get roleNameRequired;

  /// No description provided for @roleNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The name can\'t exceed 100 characters'**
  String get roleNameTooLong;

  /// No description provided for @roleDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get roleDescriptionLabel;

  /// No description provided for @roleDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'A short description of this role\'s responsibilities…'**
  String get roleDescriptionHint;

  /// No description provided for @rolePickParent.
  ///
  /// In en, this message translates to:
  /// **'Choose the parent role'**
  String get rolePickParent;

  /// No description provided for @roleParentHint.
  ///
  /// In en, this message translates to:
  /// **'The role you pick will sit directly above this one.'**
  String get roleParentHint;

  /// No description provided for @roleResultingPath.
  ///
  /// In en, this message translates to:
  /// **'Resulting path'**
  String get roleResultingPath;

  /// No description provided for @roleParentLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get roleParentLabel;

  /// No description provided for @roleLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String roleLevel(int level);

  /// No description provided for @rolePermissionsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search permissions…'**
  String get rolePermissionsSearchHint;

  /// No description provided for @rolePermissionsSelected.
  ///
  /// In en, this message translates to:
  /// **'{selected} / {total}'**
  String rolePermissionsSelected(int selected, int total);

  /// No description provided for @roleSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get roleSelectAll;

  /// No description provided for @roleClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get roleClearAll;

  /// No description provided for @roleAllFeatures.
  ///
  /// In en, this message translates to:
  /// **'All features'**
  String get roleAllFeatures;

  /// No description provided for @roleRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires: {names}'**
  String roleRequires(String names);

  /// No description provided for @roleDependenciesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 required permission was added} other{{count} required permissions were added}}'**
  String roleDependenciesAdded(int count);

  /// No description provided for @roleDependentsRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dependent permission was removed} other{{count} dependent permissions were removed}}'**
  String roleDependentsRemoved(int count);

  /// No description provided for @rolePermissionsNone.
  ///
  /// In en, this message translates to:
  /// **'No permissions selected'**
  String get rolePermissionsNone;

  /// No description provided for @roleReviewGroups.
  ///
  /// In en, this message translates to:
  /// **'Included permissions'**
  String get roleReviewGroups;

  /// No description provided for @roleFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create role'**
  String get roleFormCreate;

  /// No description provided for @roleFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get roleFormSave;

  /// No description provided for @roleCreated.
  ///
  /// In en, this message translates to:
  /// **'Role created'**
  String get roleCreated;

  /// No description provided for @roleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role updated'**
  String get roleUpdated;

  /// No description provided for @roleStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get roleStepDone;

  /// No description provided for @roleAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign members — {name}'**
  String roleAssignTitle(String name);

  /// No description provided for @roleAssignSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add or remove the members linked directly to this role. A member can hold more than one role.'**
  String get roleAssignSubtitle;

  /// No description provided for @roleAssignTabAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String roleAssignTabAll(int count);

  /// No description provided for @roleAssignTabAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned ({count})'**
  String roleAssignTabAssigned(int count);

  /// No description provided for @roleAssignSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by member name or email…'**
  String get roleAssignSearchHint;

  /// No description provided for @roleAssignAction.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get roleAssignAction;

  /// No description provided for @roleUnassignAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roleUnassignAction;

  /// No description provided for @roleAssignNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No employees to show.'**
  String get roleAssignNoMembers;

  /// No description provided for @roleAssignSavedInstantly.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved instantly'**
  String get roleAssignSavedInstantly;

  /// No description provided for @roleClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get roleClose;

  /// No description provided for @actionAssignRoles.
  ///
  /// In en, this message translates to:
  /// **'Manage roles'**
  String get actionAssignRoles;

  /// No description provided for @memberRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Member roles'**
  String get memberRolesTitle;

  /// No description provided for @memberRolesHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the roles this member holds.'**
  String get memberRolesHint;

  /// No description provided for @announcementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementsTitle;

  /// No description provided for @announcementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Publish announcements to all employees or selected ones.'**
  String get announcementsSubtitle;

  /// No description provided for @searchAnnouncementsHint.
  ///
  /// In en, this message translates to:
  /// **'Search announcements…'**
  String get searchAnnouncementsHint;

  /// No description provided for @newAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get newAnnouncement;

  /// No description provided for @announcementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet. Publish the first one.'**
  String get announcementsEmpty;

  /// No description provided for @announcementsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No announcements match your search.'**
  String get announcementsNoResults;

  /// No description provided for @announcementAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'All employees'**
  String get announcementAudienceAll;

  /// No description provided for @announcementAudienceSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected employees'**
  String get announcementAudienceSelected;

  /// No description provided for @announcementAudienceAllHint.
  ///
  /// In en, this message translates to:
  /// **'All active company employees'**
  String get announcementAudienceAllHint;

  /// No description provided for @announcementAudienceSelectedHint.
  ///
  /// In en, this message translates to:
  /// **'Pick specific members by name'**
  String get announcementAudienceSelectedHint;

  /// No description provided for @announcementRecipientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 employee} other{{count} employees}}'**
  String announcementRecipientsCount(int count);

  /// No description provided for @announcementViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get announcementViewDetails;

  /// No description provided for @announcementDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcement details'**
  String get announcementDetailsTitle;

  /// No description provided for @announcementReadProgress.
  ///
  /// In en, this message translates to:
  /// **'{read} of {total} read'**
  String announcementReadProgress(int read, int total);

  /// No description provided for @announcementRecipientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get announcementRecipientsTitle;

  /// No description provided for @announcementTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get announcementTabAll;

  /// No description provided for @announcementTabRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get announcementTabRead;

  /// No description provided for @announcementTabUnread.
  ///
  /// In en, this message translates to:
  /// **'Not read'**
  String get announcementTabUnread;

  /// No description provided for @announcementNotRead.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get announcementNotRead;

  /// No description provided for @announcementRecipientsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the recipients.'**
  String get announcementRecipientsFailed;

  /// No description provided for @announcementNoRecipients.
  ///
  /// In en, this message translates to:
  /// **'No recipients to show.'**
  String get announcementNoRecipients;

  /// No description provided for @announcementEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit announcement'**
  String get announcementEdit;

  /// No description provided for @announcementDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete announcement'**
  String get announcementDelete;

  /// No description provided for @announcementDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this announcement?'**
  String get announcementDeleteTitle;

  /// No description provided for @announcementDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The announcement “{title}” will be deleted permanently.'**
  String announcementDeleteBody(String title);

  /// No description provided for @announcementDeleted.
  ///
  /// In en, this message translates to:
  /// **'Announcement deleted'**
  String get announcementDeleted;

  /// No description provided for @announcementFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get announcementFormNewTitle;

  /// No description provided for @announcementFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit announcement'**
  String get announcementFormEditTitle;

  /// No description provided for @announcementPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get announcementPreviewTitle;

  /// No description provided for @announcementPreviewFallback.
  ///
  /// In en, this message translates to:
  /// **'Announcement title'**
  String get announcementPreviewFallback;

  /// No description provided for @announcementStepContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get announcementStepContent;

  /// No description provided for @announcementStepAudience.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get announcementStepAudience;

  /// No description provided for @announcementTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get announcementTitleLabel;

  /// No description provided for @announcementTitleHint.
  ///
  /// In en, this message translates to:
  /// **'A short, clear title'**
  String get announcementTitleHint;

  /// No description provided for @announcementTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the title'**
  String get announcementTitleRequired;

  /// No description provided for @announcementTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'The title can\'t exceed 150 characters'**
  String get announcementTitleTooLong;

  /// No description provided for @announcementBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Announcement text'**
  String get announcementBodyLabel;

  /// No description provided for @announcementBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write the announcement here…'**
  String get announcementBodyHint;

  /// No description provided for @announcementBodyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the announcement text'**
  String get announcementBodyRequired;

  /// No description provided for @announcementNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'Recipients are notified instantly when you publish, and you can track who read it from the announcement page.'**
  String get announcementNotifyHint;

  /// No description provided for @announcementAudienceLocked.
  ///
  /// In en, this message translates to:
  /// **'Recipients can\'t be changed after publishing. You can edit the title and text only.'**
  String get announcementAudienceLocked;

  /// No description provided for @announcementNeedRecipients.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one employee.'**
  String get announcementNeedRecipients;

  /// No description provided for @announcementPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish announcement'**
  String get announcementPublish;

  /// No description provided for @announcementSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get announcementSave;

  /// No description provided for @announcementPublished.
  ///
  /// In en, this message translates to:
  /// **'Announcement published'**
  String get announcementPublished;

  /// No description provided for @announcementUpdated.
  ///
  /// In en, this message translates to:
  /// **'Announcement updated'**
  String get announcementUpdated;

  /// No description provided for @ticketRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review employee requests and decide to approve or reject them.'**
  String get ticketRequestsSubtitle;

  /// No description provided for @searchTicketsHint.
  ///
  /// In en, this message translates to:
  /// **'Search requests…'**
  String get searchTicketsHint;

  /// No description provided for @ticketTabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ticketTabPending;

  /// No description provided for @ticketTabAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get ticketTabAccepted;

  /// No description provided for @ticketTabRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ticketTabRejected;

  /// No description provided for @ticketStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ticketStatusPending;

  /// No description provided for @ticketStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get ticketStatusApproved;

  /// No description provided for @ticketStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ticketStatusRejected;

  /// No description provided for @ticketStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get ticketStatusInProgress;

  /// No description provided for @ticketStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ticketStatusCompleted;

  /// No description provided for @ticketStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get ticketStatusUnknown;

  /// No description provided for @ticketFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter requests'**
  String get ticketFilterTitle;

  /// No description provided for @ticketFilterScope.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get ticketFilterScope;

  /// No description provided for @ticketScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All requests'**
  String get ticketScopeAll;

  /// No description provided for @ticketScopeCreated.
  ///
  /// In en, this message translates to:
  /// **'Created by me'**
  String get ticketScopeCreated;

  /// No description provided for @ticketScopeAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get ticketScopeAssigned;

  /// No description provided for @ticketFilterEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get ticketFilterEmployee;

  /// No description provided for @ticketFilterAllEmployees.
  ///
  /// In en, this message translates to:
  /// **'All employees'**
  String get ticketFilterAllEmployees;

  /// No description provided for @ticketSearchEmployeesHint.
  ///
  /// In en, this message translates to:
  /// **'Search employees…'**
  String get ticketSearchEmployeesHint;

  /// No description provided for @ticketsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet.'**
  String get ticketsEmpty;

  /// No description provided for @ticketsEmptyPending.
  ///
  /// In en, this message translates to:
  /// **'No pending requests.'**
  String get ticketsEmptyPending;

  /// No description provided for @ticketsEmptyAccepted.
  ///
  /// In en, this message translates to:
  /// **'No accepted requests.'**
  String get ticketsEmptyAccepted;

  /// No description provided for @ticketsEmptyRejected.
  ///
  /// In en, this message translates to:
  /// **'No rejected requests.'**
  String get ticketsEmptyRejected;

  /// No description provided for @ticketsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No requests match your search.'**
  String get ticketsNoResults;

  /// No description provided for @ticketAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to:'**
  String get ticketAssignedTo;

  /// No description provided for @ticketNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get ticketNotAssigned;

  /// No description provided for @ticketViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get ticketViewDetails;

  /// No description provided for @ticketApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get ticketApprove;

  /// No description provided for @ticketReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get ticketReject;

  /// No description provided for @ticketApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this request?'**
  String get ticketApproveTitle;

  /// No description provided for @ticketRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get ticketRejectTitle;

  /// No description provided for @ticketRejectHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection (required)'**
  String get ticketRejectHint;

  /// No description provided for @ticketApprovedDone.
  ///
  /// In en, this message translates to:
  /// **'Request approved.'**
  String get ticketApprovedDone;

  /// No description provided for @ticketRejectedDone.
  ///
  /// In en, this message translates to:
  /// **'Request rejected.'**
  String get ticketRejectedDone;

  /// No description provided for @ticketAssignedDone.
  ///
  /// In en, this message translates to:
  /// **'Assignment saved.'**
  String get ticketAssignedDone;

  /// No description provided for @ticketAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get ticketAssign;

  /// No description provided for @ticketDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get ticketDetailsTitle;

  /// No description provided for @ticketDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Request description'**
  String get ticketDescriptionTitle;

  /// No description provided for @ticketNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get ticketNoDescription;

  /// No description provided for @ticketRequester.
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get ticketRequester;

  /// No description provided for @ticketUnknownRequester.
  ///
  /// In en, this message translates to:
  /// **'Requester unavailable.'**
  String get ticketUnknownRequester;

  /// No description provided for @ticketSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get ticketSubmittedOn;

  /// No description provided for @ticketReviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by'**
  String get ticketReviewedBy;

  /// No description provided for @ticketReviewedOn.
  ///
  /// In en, this message translates to:
  /// **'Reviewed on'**
  String get ticketReviewedOn;

  /// No description provided for @ticketRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get ticketRejectionReason;

  /// No description provided for @ticketAssigneesTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned employees'**
  String get ticketAssigneesTitle;

  /// No description provided for @ticketNoAssignees.
  ///
  /// In en, this message translates to:
  /// **'No employee has been assigned yet.'**
  String get ticketNoAssignees;

  /// No description provided for @ticketAssignmentNote.
  ///
  /// In en, this message translates to:
  /// **'Assignment note'**
  String get ticketAssignmentNote;

  /// No description provided for @ticketCompletionNote.
  ///
  /// In en, this message translates to:
  /// **'Completion note'**
  String get ticketCompletionNote;

  /// No description provided for @ticketManageAssignees.
  ///
  /// In en, this message translates to:
  /// **'Assign employees'**
  String get ticketManageAssignees;

  /// No description provided for @ticketEditAssignees.
  ///
  /// In en, this message translates to:
  /// **'Change assignees'**
  String get ticketEditAssignees;

  /// No description provided for @ticketAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign request'**
  String get ticketAssignTitle;

  /// No description provided for @ticketAssignHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the employees who will handle this request.'**
  String get ticketAssignHint;

  /// No description provided for @ticketAssignNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get ticketAssignNoteHint;

  /// No description provided for @ticketAssignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get ticketAssignConfirm;

  /// No description provided for @ticketNoEmployees.
  ///
  /// In en, this message translates to:
  /// **'No active employees to show.'**
  String get ticketNoEmployees;

  /// No description provided for @ticketApproveBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be marked as approved.'**
  String ticketApproveBody(String title);

  /// No description provided for @ticketAssignSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one selected} =1{1 selected} other{{count} selected}}'**
  String ticketAssignSelected(int count);

  /// No description provided for @sharedDocsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared files'**
  String get sharedDocsTitle;

  /// No description provided for @sharedDocsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Documents you\'ve shared with your employees'**
  String get sharedDocsSubtitle;

  /// No description provided for @newSharedDocument.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get newSharedDocument;

  /// No description provided for @searchSharedDocsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by title or file name'**
  String get searchSharedDocsHint;

  /// No description provided for @sharedDocsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shared files yet.'**
  String get sharedDocsEmpty;

  /// No description provided for @sharedDocsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No documents match your search.'**
  String get sharedDocsNoResults;

  /// No description provided for @sharedDocsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter documents'**
  String get sharedDocsFilterTitle;

  /// No description provided for @sharedDocsFilterDates.
  ///
  /// In en, this message translates to:
  /// **'Publish date'**
  String get sharedDocsFilterDates;

  /// No description provided for @sharedCategoryPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get sharedCategoryPdf;

  /// No description provided for @sharedCategoryImage.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get sharedCategoryImage;

  /// No description provided for @sharedCategoryDocument.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get sharedCategoryDocument;

  /// No description provided for @sharedCategorySpreadsheet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets'**
  String get sharedCategorySpreadsheet;

  /// No description provided for @sharedCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sharedCategoryOther;

  /// No description provided for @sharedDocDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Document details'**
  String get sharedDocDetailsTitle;

  /// No description provided for @sharedDocOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get sharedDocOpenFile;

  /// No description provided for @sharedDocFileInfo.
  ///
  /// In en, this message translates to:
  /// **'File information'**
  String get sharedDocFileInfo;

  /// No description provided for @sharedDocFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get sharedDocFileName;

  /// No description provided for @sharedDocFileSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sharedDocFileSize;

  /// No description provided for @sharedDocPublishedAt.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get sharedDocPublishedAt;

  /// No description provided for @sharedDocUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get sharedDocUpdatedAt;

  /// No description provided for @sharedDocDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Description and notes'**
  String get sharedDocDescriptionTitle;

  /// No description provided for @sharedDocEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit document'**
  String get sharedDocEdit;

  /// No description provided for @sharedDocDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get sharedDocDelete;

  /// No description provided for @sharedDocDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get sharedDocDeleteTitle;

  /// No description provided for @sharedDocDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The document “{title}” will be deleted permanently and employees will lose access to it.'**
  String sharedDocDeleteBody(String title);

  /// No description provided for @sharedDocDeleted.
  ///
  /// In en, this message translates to:
  /// **'Document deleted'**
  String get sharedDocDeleted;

  /// No description provided for @sharedDocFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New shared document'**
  String get sharedDocFormNewTitle;

  /// No description provided for @sharedDocFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit document'**
  String get sharedDocFormEditTitle;

  /// No description provided for @sharedDocStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get sharedDocStepTitle;

  /// No description provided for @sharedDocStepFile.
  ///
  /// In en, this message translates to:
  /// **'File and document details'**
  String get sharedDocStepFile;

  /// No description provided for @sharedDocStepDescription.
  ///
  /// In en, this message translates to:
  /// **'Description and notes (optional)'**
  String get sharedDocStepDescription;

  /// No description provided for @sharedDocTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get sharedDocTitleLabel;

  /// No description provided for @sharedDocTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the document title…'**
  String get sharedDocTitleHint;

  /// No description provided for @sharedDocTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the document title'**
  String get sharedDocTitleRequired;

  /// No description provided for @sharedDocPickFile.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a file from your device'**
  String get sharedDocPickFile;

  /// No description provided for @sharedDocFileHint.
  ///
  /// In en, this message translates to:
  /// **'PDF, Word, Excel, images or archives (up to 10 MB)'**
  String get sharedDocFileHint;

  /// No description provided for @sharedDocFileRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose the file to upload'**
  String get sharedDocFileRequired;

  /// No description provided for @sharedDocFileLocked.
  ///
  /// In en, this message translates to:
  /// **'The file can\'t be replaced after publishing. To change it, delete the document and upload a new one.'**
  String get sharedDocFileLocked;

  /// No description provided for @sharedDocDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a description of the document or instructions for recipients…'**
  String get sharedDocDescriptionHint;

  /// No description provided for @sharedDocPreviewFallback.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get sharedDocPreviewFallback;

  /// No description provided for @sharedDocPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish document'**
  String get sharedDocPublish;

  /// No description provided for @sharedDocSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get sharedDocSave;

  /// No description provided for @sharedDocPublished.
  ///
  /// In en, this message translates to:
  /// **'Document published'**
  String get sharedDocPublished;

  /// No description provided for @sharedDocUpdated.
  ///
  /// In en, this message translates to:
  /// **'Document updated'**
  String get sharedDocUpdated;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review the work reports your employees submit.'**
  String get reportsSubtitle;

  /// No description provided for @searchReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Search reports…'**
  String get searchReportsHint;

  /// No description provided for @reportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No work reports yet.'**
  String get reportsEmpty;

  /// No description provided for @reportsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No reports match your search.'**
  String get reportsNoResults;

  /// No description provided for @reportsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report} other{{count} reports}}'**
  String reportsTotal(int count);

  /// No description provided for @reportGeneral.
  ///
  /// In en, this message translates to:
  /// **'General report'**
  String get reportGeneral;

  /// No description provided for @reportGeneralHint.
  ///
  /// In en, this message translates to:
  /// **'This report is not linked to any project or task.'**
  String get reportGeneralHint;

  /// No description provided for @reportDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report details'**
  String get reportDetailsTitle;

  /// No description provided for @reportCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get reportCreatedBy;

  /// No description provided for @reportCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get reportCreatedAt;

  /// No description provided for @reportProjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get reportProjectsTitle;

  /// No description provided for @reportTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get reportTasksTitle;

  /// No description provided for @reportNoNote.
  ///
  /// In en, this message translates to:
  /// **'No notes were written for this item.'**
  String get reportNoNote;

  /// No description provided for @reportProjectsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 project} other{{count} projects}}'**
  String reportProjectsCount(int count);

  /// No description provided for @reportTasksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String reportTasksCount(int count);

  /// No description provided for @auditLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get auditLogsTitle;

  /// No description provided for @auditLogsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No audit log entries.'**
  String get auditLogsEmpty;

  /// No description provided for @auditLogChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get auditLogChanges;

  /// No description provided for @auditLogNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded.'**
  String get auditLogNoChanges;

  /// No description provided for @auditLogAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get auditLogAction;

  /// No description provided for @auditLogSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject type'**
  String get auditLogSubject;

  /// No description provided for @auditLogAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get auditLogAll;

  /// No description provided for @auditLogDateFrom.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get auditLogDateFrom;

  /// No description provided for @auditLogDateTo.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get auditLogDateTo;

  /// No description provided for @auditSubjectProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get auditSubjectProject;

  /// No description provided for @auditSubjectTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get auditSubjectTask;

  /// No description provided for @auditSubjectWorkReport.
  ///
  /// In en, this message translates to:
  /// **'Work report'**
  String get auditSubjectWorkReport;

  /// No description provided for @auditSubjectTicketRequest.
  ///
  /// In en, this message translates to:
  /// **'Ticket request'**
  String get auditSubjectTicketRequest;

  /// No description provided for @auditSubjectAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get auditSubjectAnnouncement;

  /// No description provided for @auditSubjectSharedDocument.
  ///
  /// In en, this message translates to:
  /// **'Shared document'**
  String get auditSubjectSharedDocument;

  /// No description provided for @accountLockedFor.
  ///
  /// In en, this message translates to:
  /// **'Try again in {remaining}.'**
  String accountLockedFor(String remaining);

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @biometricConfirmToEnable.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to enable biometric login.'**
  String get biometricConfirmToEnable;

  /// No description provided for @biometricEnableFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric login could not be enabled.'**
  String get biometricEnableFailed;

  /// No description provided for @biometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication failed.'**
  String get biometricFailed;

  /// No description provided for @biometricLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Biometric login is temporarily locked.'**
  String get biometricLockedOut;

  /// No description provided for @biometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with biometrics'**
  String get biometricLogin;

  /// No description provided for @biometricMoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to sign in faster.'**
  String get biometricMoreSubtitle;

  /// No description provided for @biometricPromptReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to sign in.'**
  String get biometricPromptReason;

  /// No description provided for @biometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric login'**
  String get biometricTitle;

  /// No description provided for @biometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is unavailable on this device.'**
  String get biometricUnavailable;

  /// No description provided for @biometricUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometricUnlockTitle;

  /// No description provided for @changeRecoveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose another recovery method'**
  String get changeRecoveryMethod;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get errorRateLimited;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recover access to your account.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @loginIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get loginIdentifier;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @orUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Or use your password'**
  String get orUsePassword;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successful'**
  String get passwordResetSuccess;

  /// No description provided for @passwordResetSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'You can now sign in with your new password.'**
  String get passwordResetSuccessBody;

  /// No description provided for @recoveryCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to {destination}.'**
  String recoveryCodeSentTo(String destination);

  /// No description provided for @recoveryNoOptions.
  ///
  /// In en, this message translates to:
  /// **'No recovery methods are available for this account.'**
  String get recoveryNoOptions;

  /// No description provided for @recoveryOptionEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get recoveryOptionEmail;

  /// No description provided for @recoveryOptionOther.
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get recoveryOptionOther;

  /// No description provided for @recoveryOptionWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get recoveryOptionWhatsapp;

  /// No description provided for @recoveryOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to recover access to {identifier}.'**
  String recoveryOptionsSubtitle(String identifier);

  /// No description provided for @recoveryOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover your account'**
  String get recoveryOptionsTitle;

  /// No description provided for @resetPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordAction;

  /// No description provided for @sendRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get sendRecoveryCode;

  /// No description provided for @tooManyRequestsFor.
  ///
  /// In en, this message translates to:
  /// **'Try again in {remaining}.'**
  String tooManyRequestsFor(String remaining);

  /// No description provided for @auditLogsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who changed what, and when'**
  String get auditLogsSubtitle;

  /// No description provided for @auditLogFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter the log'**
  String get auditLogFilterTitle;

  /// No description provided for @auditLogDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get auditLogDateRange;

  /// No description provided for @auditLogDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry details'**
  String get auditLogDetailsTitle;

  /// No description provided for @auditLogSubjectName.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get auditLogSubjectName;

  /// No description provided for @auditLogRecordId.
  ///
  /// In en, this message translates to:
  /// **'Record ID'**
  String get auditLogRecordId;

  /// No description provided for @auditLogWhen.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get auditLogWhen;

  /// No description provided for @auditLogBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get auditLogBefore;

  /// No description provided for @auditLogAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get auditLogAfter;

  /// No description provided for @auditSystemActor.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get auditSystemActor;

  /// No description provided for @auditValueYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get auditValueYes;

  /// No description provided for @auditValueNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get auditValueNo;

  /// No description provided for @auditChangesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{count} changes}}'**
  String auditChangesCount(int count);

  /// No description provided for @auditSubjectArchiveDocument.
  ///
  /// In en, this message translates to:
  /// **'Archive document'**
  String get auditSubjectArchiveDocument;

  /// No description provided for @auditSubjectArchiveCategory.
  ///
  /// In en, this message translates to:
  /// **'Archive category'**
  String get auditSubjectArchiveCategory;

  /// No description provided for @auditSubjectPlatformAccount.
  ///
  /// In en, this message translates to:
  /// **'Platform account'**
  String get auditSubjectPlatformAccount;

  /// No description provided for @auditSubjectTenant.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get auditSubjectTenant;

  /// No description provided for @auditSubjectUser.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get auditSubjectUser;

  /// No description provided for @auditSubjectRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get auditSubjectRole;

  /// No description provided for @auditVerbCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get auditVerbCreated;

  /// No description provided for @auditVerbUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get auditVerbUpdated;

  /// No description provided for @auditVerbDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get auditVerbDeleted;

  /// No description provided for @auditVerbRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get auditVerbRestored;

  /// No description provided for @auditVerbApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get auditVerbApproved;

  /// No description provided for @auditVerbRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get auditVerbRejected;

  /// No description provided for @auditVerbAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get auditVerbAssigned;

  /// No description provided for @auditVerbStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Status changed'**
  String get auditVerbStatusChanged;

  /// No description provided for @auditVerbOverallStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Overall status changed'**
  String get auditVerbOverallStatusChanged;

  /// No description provided for @auditVerbEmployeeAssignmentStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Employee status changed'**
  String get auditVerbEmployeeAssignmentStatusChanged;

  /// No description provided for @auditVerbAssignedEmployeesChanged.
  ///
  /// In en, this message translates to:
  /// **'Assignees changed'**
  String get auditVerbAssignedEmployeesChanged;

  /// No description provided for @auditVerbContextsChanged.
  ///
  /// In en, this message translates to:
  /// **'Report items changed'**
  String get auditVerbContextsChanged;

  /// No description provided for @auditVerbAttachmentsAdded.
  ///
  /// In en, this message translates to:
  /// **'Attachments added'**
  String get auditVerbAttachmentsAdded;

  /// No description provided for @auditVerbAttachmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Attachment deleted'**
  String get auditVerbAttachmentDeleted;

  /// No description provided for @auditVerbFileReplaced.
  ///
  /// In en, this message translates to:
  /// **'File replaced'**
  String get auditVerbFileReplaced;

  /// No description provided for @auditVerbBrandingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Branding updated'**
  String get auditVerbBrandingUpdated;

  /// No description provided for @auditVerbLogoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Logo updated'**
  String get auditVerbLogoUpdated;

  /// No description provided for @auditVerbRoleChanged.
  ///
  /// In en, this message translates to:
  /// **'Roles changed'**
  String get auditVerbRoleChanged;

  /// No description provided for @auditVerbPermissionsChanged.
  ///
  /// In en, this message translates to:
  /// **'Permissions changed'**
  String get auditVerbPermissionsChanged;

  /// No description provided for @auditVerbContactVerificationRequested.
  ///
  /// In en, this message translates to:
  /// **'Contact verification requested'**
  String get auditVerbContactVerificationRequested;

  /// No description provided for @auditVerbContactVerified.
  ///
  /// In en, this message translates to:
  /// **'Contact verified'**
  String get auditVerbContactVerified;

  /// No description provided for @auditVerbContactVerificationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Contact verification cancelled'**
  String get auditVerbContactVerificationCancelled;

  /// No description provided for @auditVerbContactChanged.
  ///
  /// In en, this message translates to:
  /// **'Contact changed'**
  String get auditVerbContactChanged;

  /// No description provided for @auditVerbContactRemoved.
  ///
  /// In en, this message translates to:
  /// **'Contact removed'**
  String get auditVerbContactRemoved;

  /// No description provided for @auditFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get auditFieldName;

  /// No description provided for @auditFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get auditFieldTitle;

  /// No description provided for @auditFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get auditFieldDescription;

  /// No description provided for @auditFieldBody.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get auditFieldBody;

  /// No description provided for @auditFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get auditFieldStatus;

  /// No description provided for @auditFieldPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get auditFieldPriority;

  /// No description provided for @auditFieldStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get auditFieldStartDate;

  /// No description provided for @auditFieldEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get auditFieldEndDate;

  /// No description provided for @auditFieldAssignees.
  ///
  /// In en, this message translates to:
  /// **'Assignees'**
  String get auditFieldAssignees;

  /// No description provided for @auditFieldIsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get auditFieldIsActive;

  /// No description provided for @auditFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auditFieldEmail;

  /// No description provided for @auditFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get auditFieldPhone;

  /// No description provided for @auditFieldPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get auditFieldPosition;

  /// No description provided for @auditFieldAudience.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get auditFieldAudience;

  /// No description provided for @auditFieldRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get auditFieldRoles;

  /// No description provided for @auditFieldPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get auditFieldPermissions;

  /// No description provided for @auditFieldParentRole.
  ///
  /// In en, this message translates to:
  /// **'Parent role'**
  String get auditFieldParentRole;

  /// No description provided for @auditFieldFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get auditFieldFileName;

  /// No description provided for @auditFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get auditFieldNote;

  /// No description provided for @auditFieldRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get auditFieldRejectionReason;

  /// No description provided for @inviteMemberHintWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send an invitation on WhatsApp so the member can create an account and join your team.'**
  String get inviteMemberHintWhatsapp;

  /// No description provided for @inviteRolesLabel.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get inviteRolesLabel;

  /// No description provided for @inviteRolesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the roles that define what this employee can do. At least one is required.'**
  String get inviteRolesHint;

  /// No description provided for @inviteRolesRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one role.'**
  String get inviteRolesRequired;

  /// No description provided for @inviteNoRoles.
  ///
  /// In en, this message translates to:
  /// **'No roles available. Create a role first from Roles & Permissions.'**
  String get inviteNoRoles;

  /// No description provided for @inviteDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'The WhatsApp message could not be delivered.'**
  String get inviteDeliveryFailed;

  /// No description provided for @phoneFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'Pick a country code, or type the full number starting with +.'**
  String get phoneFieldHelper;

  /// No description provided for @countrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by country or code'**
  String get countrySearchHint;

  /// No description provided for @countryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching countries'**
  String get countryNoResults;

  /// No description provided for @moreArchive.
  ///
  /// In en, this message translates to:
  /// **'Electronic archive'**
  String get moreArchive;

  /// No description provided for @archiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Electronic archive'**
  String get archiveTitle;

  /// No description provided for @archiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official company documents and their expiry dates'**
  String get archiveSubtitle;

  /// No description provided for @archiveNewDocument.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get archiveNewDocument;

  /// No description provided for @archiveSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by document name'**
  String get archiveSearchHint;

  /// No description provided for @archiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}}'**
  String archiveCount(int count);

  /// No description provided for @archiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents in the archive yet'**
  String get archiveEmpty;

  /// No description provided for @archiveNoResults.
  ///
  /// In en, this message translates to:
  /// **'No documents match your search'**
  String get archiveNoResults;

  /// No description provided for @archiveUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get archiveUncategorized;

  /// No description provided for @archiveFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter & sort'**
  String get archiveFilterTitle;

  /// No description provided for @archiveFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get archiveFilterStatus;

  /// No description provided for @archiveFilterIssued.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get archiveFilterIssued;

  /// No description provided for @archiveFilterExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get archiveFilterExpiry;

  /// No description provided for @archiveSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get archiveSortBy;

  /// No description provided for @archiveSortCreated.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get archiveSortCreated;

  /// No description provided for @archiveSortExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get archiveSortExpiry;

  /// No description provided for @archiveSortIssued.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get archiveSortIssued;

  /// No description provided for @archiveSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get archiveSortName;

  /// No description provided for @archiveSortAsc.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get archiveSortAsc;

  /// No description provided for @archiveSortDesc.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get archiveSortDesc;

  /// No description provided for @archiveStatusPermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get archiveStatusPermanent;

  /// No description provided for @archiveStatusValid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get archiveStatusValid;

  /// No description provided for @archiveStatusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get archiveStatusExpiringSoon;

  /// No description provided for @archiveStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get archiveStatusExpired;

  /// No description provided for @archiveExpiredAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Expired 1 day ago} other{Expired {count} days ago}}'**
  String archiveExpiredAgo(int count);

  /// No description provided for @archiveNotifyDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String archiveNotifyDays(int count);

  /// No description provided for @archiveDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Document details'**
  String get archiveDetailsTitle;

  /// No description provided for @archiveOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open document'**
  String get archiveOpenFile;

  /// No description provided for @archiveDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get archiveDownload;

  /// No description provided for @archiveInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Document information'**
  String get archiveInfoTitle;

  /// No description provided for @archiveFieldName.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get archiveFieldName;

  /// No description provided for @archiveFieldReference.
  ///
  /// In en, this message translates to:
  /// **'Reference number'**
  String get archiveFieldReference;

  /// No description provided for @archiveFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get archiveFieldCategory;

  /// No description provided for @archiveFieldAuthority.
  ///
  /// In en, this message translates to:
  /// **'Issuing authority'**
  String get archiveFieldAuthority;

  /// No description provided for @archiveFieldIssued.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get archiveFieldIssued;

  /// No description provided for @archiveFieldExpires.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get archiveFieldExpires;

  /// No description provided for @archiveFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get archiveFieldStatus;

  /// No description provided for @archiveFieldNotify.
  ///
  /// In en, this message translates to:
  /// **'Reminder before expiry'**
  String get archiveFieldNotify;

  /// No description provided for @archiveFieldUploadedBy.
  ///
  /// In en, this message translates to:
  /// **'Uploaded by'**
  String get archiveFieldUploadedBy;

  /// No description provided for @archiveFieldAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get archiveFieldAdded;

  /// No description provided for @archiveFieldFile.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get archiveFieldFile;

  /// No description provided for @archivePermanentValue.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get archivePermanentValue;

  /// No description provided for @archiveNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get archiveNotesTitle;

  /// No description provided for @archiveDelete.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get archiveDelete;

  /// No description provided for @archiveDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to trash?'**
  String get archiveDeleteTitle;

  /// No description provided for @archiveDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be moved to the trash. You can restore it within 30 days.'**
  String archiveDeleteBody(String name);

  /// No description provided for @archiveDeleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to trash.'**
  String get archiveDeleted;

  /// No description provided for @archiveFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get archiveFormNewTitle;

  /// No description provided for @archiveFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit document'**
  String get archiveFormEditTitle;

  /// No description provided for @archivePreviewFallback.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get archivePreviewFallback;

  /// No description provided for @archiveStepBasics.
  ///
  /// In en, this message translates to:
  /// **'Basic information'**
  String get archiveStepBasics;

  /// No description provided for @archiveStepFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get archiveStepFile;

  /// No description provided for @archiveStepDates.
  ///
  /// In en, this message translates to:
  /// **'Dates and reminder'**
  String get archiveStepDates;

  /// No description provided for @archiveStepNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get archiveStepNotes;

  /// No description provided for @archiveNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get archiveNameLabel;

  /// No description provided for @archiveNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the document title'**
  String get archiveNameHint;

  /// No description provided for @archiveNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get archiveNameRequired;

  /// No description provided for @archiveReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference number (optional)'**
  String get archiveReferenceLabel;

  /// No description provided for @archiveReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. DOC-2026-001'**
  String get archiveReferenceHint;

  /// No description provided for @archiveAuthorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Issuing authority (optional)'**
  String get archiveAuthorityLabel;

  /// No description provided for @archiveAuthorityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ministry of Commerce'**
  String get archiveAuthorityHint;

  /// No description provided for @archiveCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get archiveCategoryLabel;

  /// No description provided for @archiveNoCategory.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get archiveNoCategory;

  /// No description provided for @archiveAddCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get archiveAddCategory;

  /// No description provided for @archiveCategoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get archiveCategoryNameLabel;

  /// No description provided for @archivePickFile.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a file'**
  String get archivePickFile;

  /// No description provided for @archiveFileHint.
  ///
  /// In en, this message translates to:
  /// **'PDF, images, Word or Excel (up to 10 MB)'**
  String get archiveFileHint;

  /// No description provided for @archiveFileRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a file'**
  String get archiveFileRequired;

  /// No description provided for @archiveReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Replace file'**
  String get archiveReplaceFile;

  /// No description provided for @archiveKeepFile.
  ///
  /// In en, this message translates to:
  /// **'Leave it as is to keep the current file.'**
  String get archiveKeepFile;

  /// No description provided for @archiveIssuedOn.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get archiveIssuedOn;

  /// No description provided for @archiveExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get archiveExpiresOn;

  /// No description provided for @archivePermanentLabel.
  ///
  /// In en, this message translates to:
  /// **'Permanent document (no expiry date)'**
  String get archivePermanentLabel;

  /// No description provided for @archiveExpiryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an expiry date or mark the document as permanent'**
  String get archiveExpiryRequired;

  /// No description provided for @archiveExpiryBeforeIssue.
  ///
  /// In en, this message translates to:
  /// **'The expiry date is before the issue date'**
  String get archiveExpiryBeforeIssue;

  /// No description provided for @archiveNotifyLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me before expiry'**
  String get archiveNotifyLabel;

  /// No description provided for @archiveNotifyCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get archiveNotifyCustom;

  /// No description provided for @archiveNotifyCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Days (1 to 365)'**
  String get archiveNotifyCustomLabel;

  /// No description provided for @archiveNotifyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 365'**
  String get archiveNotifyInvalid;

  /// No description provided for @archiveNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add any extra notes…'**
  String get archiveNotesHint;

  /// No description provided for @archiveSave.
  ///
  /// In en, this message translates to:
  /// **'Save document'**
  String get archiveSave;

  /// No description provided for @archiveAdded.
  ///
  /// In en, this message translates to:
  /// **'Document added to the archive.'**
  String get archiveAdded;

  /// No description provided for @archiveUpdated.
  ///
  /// In en, this message translates to:
  /// **'Document updated.'**
  String get archiveUpdated;

  /// No description provided for @archiveCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get archiveCategoriesTitle;

  /// No description provided for @archiveCategoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Add the first one.'**
  String get archiveCategoriesEmpty;

  /// No description provided for @archiveCategoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get archiveCategoryAdd;

  /// No description provided for @archiveCategoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get archiveCategoryDeleteTitle;

  /// No description provided for @archiveCategoryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The category “{name}” will be deleted.'**
  String archiveCategoryDeleteBody(String name);

  /// No description provided for @archiveCategoryDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'This category still has documents. Move them to another category first.'**
  String get archiveCategoryDeleteBlocked;

  /// No description provided for @archiveTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get archiveTrashTitle;

  /// No description provided for @archiveTrashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted documents are kept for 30 days'**
  String get archiveTrashSubtitle;

  /// No description provided for @archiveTrashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty'**
  String get archiveTrashEmpty;

  /// No description provided for @archiveRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get archiveRestore;

  /// No description provided for @archiveRestored.
  ///
  /// In en, this message translates to:
  /// **'Document restored.'**
  String get archiveRestored;

  /// No description provided for @archivePurgeIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Deleted permanently today} =1{Deleted permanently in 1 day} other{Deleted permanently in {count} days}}'**
  String archivePurgeIn(int count);

  /// No description provided for @archiveDeletedOn.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String archiveDeletedOn(String date);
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
