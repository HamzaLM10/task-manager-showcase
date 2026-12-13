// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'hamza_app';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to your manager account';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get secureAndTrusted => 'Secure & Trusted';

  @override
  String get optionLight => 'Light';

  @override
  String get optionDark => 'Dark';

  @override
  String get optionSystem => 'System';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle =>
      'Choose the app language. The layout direction follows it.';

  @override
  String get languageSystem => 'Device language';

  @override
  String get errorNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this.';

  @override
  String get errorNotFound => 'The requested item was not found.';

  @override
  String get errorValidation => 'Some of the entered data is invalid.';

  @override
  String get errorServer => 'A server error occurred. Please try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorManagerOnly => 'This app is for managers only.';

  @override
  String get errorAccountDisabled =>
      'Your account is inactive or your company is suspended.';

  @override
  String get createAccount => 'Create Account';

  @override
  String get createAccountSubtitle => 'Register your company to get started';

  @override
  String get managerName => 'Your full name';

  @override
  String get companyName => 'Company name';

  @override
  String get companyNameEn => 'Company name in English (optional)';

  @override
  String get teamSize => 'Team size';

  @override
  String get teamSize1to5 => '1–5 people';

  @override
  String get teamSize6to20 => '6–20 people';

  @override
  String get teamSize21to50 => '21–50 people';

  @override
  String get teamSize51to100 => '51–100 people';

  @override
  String get teamSize101plus => 'More than 100 people';

  @override
  String get verifyVia => 'Verify using';

  @override
  String get channelEmail => 'Email';

  @override
  String get channelWhatsapp => 'WhatsApp';

  @override
  String get phoneNumber => 'Phone number with country code';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsMismatch => 'Passwords do not match.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidPhone => 'Enter a valid phone number, e.g. +9639XXXXXXXX.';

  @override
  String get fieldInvalid => 'Please check this field.';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get noAccountYet => 'Don\'t have an account?';

  @override
  String get verifyTitle => 'Verify your account';

  @override
  String verifySubtitleEmail(String email) {
    return 'We sent a 6-digit code to $email.';
  }

  @override
  String verifySubtitleWhatsapp(String phone) {
    return 'We sent a code to $phone on WhatsApp.';
  }

  @override
  String get verificationCode => 'Verification code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get codeResent => 'A new code has been sent.';

  @override
  String get editDetails => 'Edit details';

  @override
  String get errorInvalidCode => 'The code is incorrect or has expired.';

  @override
  String get navHome => 'Home';

  @override
  String get navProjects => 'Projects';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navMore => 'More';

  @override
  String get quickAddTitle => 'Quick add';

  @override
  String get quickAddTask => 'New task';

  @override
  String get quickAddProject => 'New project';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonSubtitle =>
      'We\'re working on this feature. It will be available soon.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get notifications => 'Notifications';

  @override
  String get featureUnavailable =>
      'This section is not available for your company.';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name 👋';
  }

  @override
  String get homeGreetingSubtitle => 'Let\'s get more done today';

  @override
  String get statEmployees => 'Employees';

  @override
  String get statOverdue => 'Overdue';

  @override
  String get statCompleted => 'Completed';

  @override
  String get statProjects => 'Projects';

  @override
  String get completionTitle => 'Task completion';

  @override
  String completionOfTotal(int completed, int total) {
    return '$completed of $total tasks completed';
  }

  @override
  String get completionNoTasks => 'No tasks yet';

  @override
  String overdueCount(int count) {
    return '$count overdue';
  }

  @override
  String unassignedCount(int count) {
    return '$count unassigned';
  }

  @override
  String get upcomingTasks => 'Upcoming tasks';

  @override
  String get viewAll => 'View all';

  @override
  String get noUpcomingTasks => 'No upcoming tasks.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get tasksSectionTitle => 'Tasks';

  @override
  String get projectsSectionTitle => 'Projects';

  @override
  String get ticketRequestsTitle => 'Employee requests';

  @override
  String get byStatus => 'By status';

  @override
  String get allTasksOnTime => 'All tasks are on schedule';

  @override
  String overdueTasksBanner(int count) {
    return '$count overdue tasks';
  }

  @override
  String get statusNotStarted => 'Not started';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusBlocked => 'On hold';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get ticketPending => 'Pending';

  @override
  String get ticketApproved => 'Approved';

  @override
  String get ticketRejected => 'Rejected';

  @override
  String get ticketInProgress => 'In progress';

  @override
  String get ticketCompleted => 'Completed';

  @override
  String get workReportsTitle => 'Work reports';

  @override
  String get reportsToday => 'Today';

  @override
  String get reportsThisWeek => 'This week';

  @override
  String get reportsThisMonth => 'This month';

  @override
  String lastUpdated(String time) {
    return 'Last updated: $time';
  }

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionSections => 'Sections';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'You will need to sign in again to use the app.';

  @override
  String get moreTeam => 'Team';

  @override
  String get moreTicketRequests => 'Employee requests';

  @override
  String get moreAnnouncements => 'Announcements';

  @override
  String get moreSharedFiles => 'Shared files';

  @override
  String get moreWorkReports => 'Reports';

  @override
  String get morePlatforms => 'Accounts & platforms';

  @override
  String get moreAuditLogs => 'Audit log';

  @override
  String get membersTitle => 'Members';

  @override
  String get membersSubtitle => 'Manage your team and send join invitations';

  @override
  String get addMember => 'Add member';

  @override
  String get addPosition => 'Add job title';

  @override
  String get tabMembers => 'Members';

  @override
  String get tabPositions => 'Job titles';

  @override
  String get tabInvitations => 'Invitations';

  @override
  String get searchMembersHint => 'Search by name or email...';

  @override
  String get filterTitle => 'Filter members';

  @override
  String get filterRole => 'Role';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAll => 'All';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get statusActive => 'Active';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get applyFilters => 'Apply';

  @override
  String get resetFilters => 'Reset';

  @override
  String get noPosition => 'No job title';

  @override
  String get membersEmpty => 'No members yet.';

  @override
  String get membersNoResults => 'No matching results.';

  @override
  String get youBadge => 'You';

  @override
  String get actionChangePosition => 'Change job title';

  @override
  String get actionActivate => 'Activate account';

  @override
  String get actionDeactivate => 'Deactivate account';

  @override
  String get actionDelete => 'Delete member';

  @override
  String get choosePosition => 'Choose job title';

  @override
  String get removePosition => 'Remove job title';

  @override
  String get deleteMemberTitle => 'Delete member?';

  @override
  String deleteMemberBody(String name) {
    return '$name will be removed from the company.';
  }

  @override
  String get deactivateMemberTitle => 'Deactivate account?';

  @override
  String deactivateMemberBody(String name) {
    return '$name won\'t be able to sign in until you reactivate the account.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get save => 'Save';

  @override
  String get changesSaved => 'Saved.';

  @override
  String get memberDeleted => 'Member deleted.';

  @override
  String get positionsEmpty => 'No job titles yet.';

  @override
  String get positionNameLabel => 'Job title name';

  @override
  String get positionActiveLabel => 'Active';

  @override
  String get newPositionTitle => 'New job title';

  @override
  String get editPositionTitle => 'Edit job title';

  @override
  String get positionCreated => 'Job title added.';

  @override
  String get invitationsEmpty => 'No invitations.';

  @override
  String get inviteMemberTitle => 'Invite a new member';

  @override
  String get inviteMemberHint =>
      'We\'ll email an invitation so the member can create an account and join your team.';

  @override
  String get positionFieldLabel => 'Job title';

  @override
  String get sendInvitation => 'Send invitation';

  @override
  String get invitationSent => 'Invitation sent.';

  @override
  String get noActivePositions =>
      'Add an active job title first so you can send invitations.';

  @override
  String get invitationPending => 'Pending';

  @override
  String get invitationAccepted => 'Accepted';

  @override
  String get invitationExpired => 'Expired';

  @override
  String get invitationRevoked => 'Revoked';

  @override
  String get revokeInvitationTitle => 'Revoke invitation?';

  @override
  String revokeInvitationBody(String email) {
    return '$email won\'t be able to join with this invitation.';
  }

  @override
  String get revokeInvitation => 'Revoke invitation';

  @override
  String get invitationRevokedDone => 'Invitation revoked.';

  @override
  String get timeAgoNow => 'Just now';

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get projectsTitle => 'Projects';

  @override
  String get projectsSubtitle =>
      'Browse all your company\'s projects and keep an eye on deadlines.';

  @override
  String get searchProjectsHint => 'Search projects...';

  @override
  String get newProject => 'New project';

  @override
  String get projectsTotal => 'Total projects';

  @override
  String get projectsEmpty => 'No projects yet.';

  @override
  String get projectsNoResults => 'No projects match your search or filters.';

  @override
  String get filterProjectsTitle => 'Filter projects';

  @override
  String get filterPriority => 'Priority';

  @override
  String get filterDateRange => 'Date range';

  @override
  String get filterFrom => 'From';

  @override
  String get filterTo => 'To';

  @override
  String get selectDate => 'Select date';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String daysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String get projectDetailsTitle => 'Project details';

  @override
  String get projectDurationTitle => 'Timeline';

  @override
  String get projectStart => 'Start';

  @override
  String get projectEnd => 'End';

  @override
  String get projectDescriptionTitle => 'Description';

  @override
  String get projectTeamTitle => 'Team';

  @override
  String get projectCreatedBy => 'Created by';

  @override
  String get projectDevelopers => 'Assigned developers';

  @override
  String get projectNoTeam => 'No developers assigned yet.';

  @override
  String get projectAttachmentsTitle => 'Attachments';

  @override
  String get projectNoAttachments => 'No attachments.';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get projectTasksTitle => 'Project tasks';

  @override
  String get projectNoTasks => 'No tasks in this project yet.';

  @override
  String get projectTabDetails => 'Details';

  @override
  String get projectTabTasks => 'Tasks';

  @override
  String get projectTabComments => 'Comments';

  @override
  String get projectTabMedia => 'Media';

  @override
  String get projectTimeCaption => 'Time';

  @override
  String get projectPriorityLabel => 'Priority';

  @override
  String get projectStatusLabel => 'Status';

  @override
  String get projectCompletionTitle => 'Completion';

  @override
  String get projectViewDetails => 'View details';

  @override
  String projectTasksInProgress(int count) {
    return '$count in progress';
  }

  @override
  String projectTasksRemaining(int count) {
    return '$count remaining';
  }

  @override
  String get projectManageTasks => 'Manage tasks';

  @override
  String get edit => 'Edit';

  @override
  String get projectMediaTitle => 'Photos & videos';

  @override
  String get projectFilesTitle => 'Files';

  @override
  String get fileOpenFailed =>
      'Couldn\'t open the file. Check your connection and try again.';

  @override
  String get fileNoApp => 'No app on this device can open this file.';

  @override
  String get commentsEmpty => 'No comments yet';

  @override
  String get commentsEmptyHint =>
      'No comments yet. Start the conversation with your team.';

  @override
  String get commentHint => 'Write a comment…';

  @override
  String get commentReplyHint => 'Write a reply…';

  @override
  String commentReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get commentEditing => 'Editing comment';

  @override
  String get commentReply => 'Reply';

  @override
  String get commentLike => 'Like';

  @override
  String get commentEdited => 'edited';

  @override
  String get commentNew => 'New';

  @override
  String get commentDeleteTitle => 'Delete comment';

  @override
  String get commentDeleteBody => 'This comment will be deleted permanently.';

  @override
  String commentViewReplies(int count) {
    return 'View replies ($count)';
  }

  @override
  String get commentLoadMore => 'Load more comments';

  @override
  String get commentAttach => 'Attach files';

  @override
  String get commentSend => 'Send';

  @override
  String commentMaxFiles(int count) {
    return 'You can attach up to $count files.';
  }

  @override
  String commentFileTooLarge(String name) {
    return '$name is larger than 10 MB.';
  }

  @override
  String get projectFormEditTitle => 'Edit project';

  @override
  String get projectFormPreview => 'Live preview';

  @override
  String get projectFormPreviewName => 'Project name';

  @override
  String get projectFormBasics => 'Basics';

  @override
  String get projectNameLabel => 'Project name';

  @override
  String get projectNameHint => 'e.g. Customer mobile app';

  @override
  String get projectNameRequired => 'Enter a project name.';

  @override
  String get projectNameTooLong => 'The name can\'t exceed 255 characters.';

  @override
  String get projectDescriptionHint => 'What is this project about? (optional)';

  @override
  String get projectFormSchedule => 'Schedule';

  @override
  String projectDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get projectPresetWeek => '1 week';

  @override
  String get projectPresetTwoWeeks => '2 weeks';

  @override
  String get projectPresetMonth => '1 month';

  @override
  String get projectPresetThreeMonths => '3 months';

  @override
  String get projectPresetsLabel => 'Quick duration';

  @override
  String get projectFormStatusPriority => 'Status & priority';

  @override
  String get projectFormTeam => 'Team';

  @override
  String get projectFormAddMember => 'Add member';

  @override
  String get projectFormPickMembers => 'Choose team members';

  @override
  String get projectFormSearchMembers => 'Search members';

  @override
  String get projectFormNoMembers => 'No members found.';

  @override
  String projectFormMembersSelected(int count) {
    return '$count selected';
  }

  @override
  String get projectFormDone => 'Done';

  @override
  String get projectFormNoTeamSelected => 'No one assigned yet.';

  @override
  String get projectFormAttachments => 'Attachments';

  @override
  String get projectFormAddFiles => 'Add files';

  @override
  String projectFormFilesHint(int max) {
    return 'Up to $max files, 10 MB each';
  }

  @override
  String get projectFormNewFile => 'New';

  @override
  String projectFormMaxFiles(int max) {
    return 'You can attach up to $max files.';
  }

  @override
  String get projectFormCreate => 'Create project';

  @override
  String get projectFormSave => 'Save changes';

  @override
  String get projectCreated => 'Project created.';

  @override
  String get projectUpdated => 'Project updated.';

  @override
  String get projectDeleted => 'Project deleted.';

  @override
  String get projectDeleteTitle => 'Delete project?';

  @override
  String projectDeleteBody(String name) {
    return '\"$name\" and its data will be deleted. This can\'t be undone.';
  }

  @override
  String get projectDiscardTitle => 'Discard changes?';

  @override
  String get projectDiscardBody => 'Your unsaved changes will be lost.';

  @override
  String get projectDiscardConfirm => 'Discard';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tasksSubtitle =>
      'Standalone tasks that are not part of a project.';

  @override
  String get searchTasksHint => 'Search tasks...';

  @override
  String get newTask => 'New task';

  @override
  String get tasksTotal => 'Total tasks';

  @override
  String get tasksEmpty => 'No standalone tasks yet.';

  @override
  String get tasksNoResults => 'No tasks match your search or filters.';

  @override
  String get filterTasksTitle => 'Filter tasks';

  @override
  String taskAssigneesDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get taskFormEditTitle => 'Edit task';

  @override
  String get taskTitleLabel => 'Task title';

  @override
  String get taskTitleHint => 'e.g. Review the monthly report';

  @override
  String get taskTitleRequired => 'Enter the task title.';

  @override
  String get taskTitleTooLong => 'The title must be 255 characters or fewer.';

  @override
  String get taskDescriptionHint => 'What needs to be done? (optional)';

  @override
  String get taskFormPreviewName => 'Task title';

  @override
  String get taskFormCreate => 'Create task';

  @override
  String get taskCreated => 'Task created.';

  @override
  String get taskUpdated => 'Task updated.';

  @override
  String get taskTeamRequired => 'Assign at least one team member.';

  @override
  String taskFormInProject(String name) {
    return 'In project: $name';
  }

  @override
  String get taskDetailsTitle => 'Task details';

  @override
  String get taskProgressCaption => 'Done';

  @override
  String get taskAssigneesTitle => 'Team';

  @override
  String get taskNoAssignees => 'No one is assigned to this task.';

  @override
  String taskAssigneeDoneOn(String date) {
    return 'Finished on $date';
  }

  @override
  String get taskDeleteTitle => 'Delete task?';

  @override
  String taskDeleteBody(String title) {
    return '“$title” and its comments and attachments will be permanently deleted.';
  }

  @override
  String get taskDeleted => 'Task deleted.';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get notifTabUnread => 'Unread';

  @override
  String get notifTabRead => 'Read';

  @override
  String get notifMarkAllRead => 'Mark all as read';

  @override
  String get notifAllMarkedRead => 'All notifications marked as read';

  @override
  String get notifEmptyAll => 'No notifications yet';

  @override
  String get notifEmptyUnread => 'You\'re all caught up';

  @override
  String get notifEmptyRead => 'No read notifications yet';

  @override
  String get notifTitleTaskCompleted => 'Task Completed';

  @override
  String get notifTitleTaskAssigned => 'Task Assigned';

  @override
  String get notifTitleTaskCreated => 'New Task';

  @override
  String get notifTitleTaskUpdated => 'Task Updated';

  @override
  String get notifTitleTaskDeleted => 'Task Deleted';

  @override
  String get notifTitleProjectCreated => 'New Project';

  @override
  String get notifTitleProjectUpdated => 'Project Updated';

  @override
  String get notifTitleProjectDeleted => 'Project Deleted';

  @override
  String get notifTitleComment => 'New Comment';

  @override
  String get notifTitleMember => 'Team Update';

  @override
  String get notifTitleTicket => 'Employee Request';

  @override
  String get notifTitleAnnouncement => 'Announcement';

  @override
  String get notifTitleWorkReport => 'Work Report';

  @override
  String get notifTitleGeneric => 'Notification';

  @override
  String get permRolesView => 'View roles & permissions';

  @override
  String get permRolesManage => 'Manage sub-roles';

  @override
  String get permRolesAssign => 'Assign roles & permissions to subordinates';

  @override
  String get permProjectsViewAll => 'View all projects';

  @override
  String get permProjectsViewSubordinates => 'View subordinates\' projects';

  @override
  String get permProjectsCreate => 'Create projects';

  @override
  String get permProjectsUpdate => 'Edit projects';

  @override
  String get permProjectsDelete => 'Delete projects';

  @override
  String get permTasksViewAll => 'View all tasks';

  @override
  String get permTasksViewSubordinates => 'View subordinates\' tasks';

  @override
  String get permTasksCreate => 'Create tasks';

  @override
  String get permTasksUpdate => 'Edit tasks';

  @override
  String get permTasksDelete => 'Delete tasks';

  @override
  String get permTasksChangeStatus => 'Change task status';

  @override
  String get permWorkReportsViewAll => 'View all work reports';

  @override
  String get permWorkReportsViewSubordinates =>
      'View subordinates\' work reports';

  @override
  String get permTicketRequestsManage => 'Manage employee requests';

  @override
  String get permTicketRequestsViewSubordinates =>
      'View subordinates\' requests';

  @override
  String get permAnnouncementsManage => 'Publish and manage announcements';

  @override
  String get permSharedDocumentsManage => 'Manage shared documents';

  @override
  String get permArchiveView => 'View the electronic archive';

  @override
  String get permArchiveDownload => 'Download archive documents';

  @override
  String get permArchiveCreate => 'Add archive documents';

  @override
  String get permArchiveUpdate => 'Edit archive documents';

  @override
  String get permArchiveDelete => 'Delete archive documents';

  @override
  String get permArchiveCategoriesManage => 'Manage archive categories';

  @override
  String get permArchiveRemindersReceive => 'Receive archive reminders';

  @override
  String get permPlatformsManage => 'Manage platforms and their accounts';

  @override
  String get permUsersView => 'View company members';

  @override
  String get permUsersManage =>
      'Manage subordinates (activate, job title, delete)';

  @override
  String get permUsersInvite => 'Invite new members';

  @override
  String get permPositionsManage => 'Manage job titles';

  @override
  String get permDashboardView => 'View the statistics dashboard';

  @override
  String get permAuditLogsView => 'View the audit log';

  @override
  String get permCommentsModerate => 'Moderate others\' comments';

  @override
  String get permGroupGeneral => 'General';

  @override
  String get permGroupProjects => 'Projects';

  @override
  String get permGroupTasks => 'Tasks';

  @override
  String get permGroupWorkReports => 'Work reports';

  @override
  String get permGroupTicketRequests => 'Requests';

  @override
  String get permGroupAnnouncements => 'Announcements';

  @override
  String get permGroupSharedDocuments => 'Shared documents';

  @override
  String get permGroupArchive => 'Electronic archive';

  @override
  String get permGroupPlatforms => 'Platforms';

  @override
  String get permGroupDashboard => 'Dashboard';

  @override
  String get permGroupAuditLogs => 'Audit log';

  @override
  String get moreRoles => 'Roles & permissions';

  @override
  String get rolesTitle => 'Roles & permissions';

  @override
  String get rolesSubtitle =>
      'Build your team hierarchy and set what each role can do.';

  @override
  String get searchRolesHint => 'Search roles…';

  @override
  String get rolesCompany => 'Company';

  @override
  String get rolesCompanyTopLevel => 'Top level in the system';

  @override
  String get rolesEmpty => 'No roles yet. Create the first one.';

  @override
  String get rolesNoResults => 'No roles match your search.';

  @override
  String get newRole => 'New role';

  @override
  String get roleNoDescription => 'No description';

  @override
  String rolePermissionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
    );
    return '$_temp0';
  }

  @override
  String roleMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String roleChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sub-roles',
      one: '1 sub-role',
    );
    return '$_temp0';
  }

  @override
  String get roleDetailsTitle => 'Role details';

  @override
  String get roleGrantedPermissions => 'Granted permissions';

  @override
  String get roleAssignedMembers => 'Assigned members';

  @override
  String get roleChildRoles => 'Direct sub-roles';

  @override
  String get roleNoMembers => 'No members are assigned to this role.';

  @override
  String get roleNoChildren => 'No sub-roles under this role.';

  @override
  String get roleNoPermissions => 'This role has no permissions yet.';

  @override
  String get roleShowPermissions => 'Show details';

  @override
  String get roleHidePermissions => 'Hide details';

  @override
  String get roleEdit => 'Edit role';

  @override
  String get roleAssignMembers => 'Assign members';

  @override
  String get roleAddChild => 'Add sub-role';

  @override
  String get roleDelete => 'Delete role';

  @override
  String get roleDeleteTitle => 'Delete this role?';

  @override
  String roleDeleteBody(String name) {
    return 'The role “$name” will be deleted permanently.';
  }

  @override
  String get roleDeleted => 'Role deleted';

  @override
  String get roleDeleteBlocked =>
      'This role can\'t be deleted while it has sub-roles or active members.';

  @override
  String get roleFormNewTitle => 'Create a new role';

  @override
  String get roleFormEditTitle => 'Edit role';

  @override
  String get roleStepInfo => 'Role details';

  @override
  String get roleStepPlace => 'Position in tree';

  @override
  String get roleStepPermissions => 'Permissions';

  @override
  String get roleStepReview => 'Review & save';

  @override
  String get roleNameLabel => 'Role name';

  @override
  String get roleNameHint => 'Enter the role name';

  @override
  String get roleNameRequired => 'Enter the role name';

  @override
  String get roleNameTooLong => 'The name can\'t exceed 100 characters';

  @override
  String get roleDescriptionLabel => 'Description (optional)';

  @override
  String get roleDescriptionHint =>
      'A short description of this role\'s responsibilities…';

  @override
  String get rolePickParent => 'Choose the parent role';

  @override
  String get roleParentHint =>
      'The role you pick will sit directly above this one.';

  @override
  String get roleResultingPath => 'Resulting path';

  @override
  String get roleParentLabel => 'Parent';

  @override
  String roleLevel(int level) {
    return 'Level $level';
  }

  @override
  String get rolePermissionsSearchHint => 'Search permissions…';

  @override
  String rolePermissionsSelected(int selected, int total) {
    return '$selected / $total';
  }

  @override
  String get roleSelectAll => 'Select all';

  @override
  String get roleClearAll => 'Clear';

  @override
  String get roleAllFeatures => 'All features';

  @override
  String roleRequires(String names) {
    return 'Requires: $names';
  }

  @override
  String roleDependenciesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count required permissions were added',
      one: '1 required permission was added',
    );
    return '$_temp0';
  }

  @override
  String roleDependentsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dependent permissions were removed',
      one: '1 dependent permission was removed',
    );
    return '$_temp0';
  }

  @override
  String get rolePermissionsNone => 'No permissions selected';

  @override
  String get roleReviewGroups => 'Included permissions';

  @override
  String get roleFormCreate => 'Create role';

  @override
  String get roleFormSave => 'Save changes';

  @override
  String get roleCreated => 'Role created';

  @override
  String get roleUpdated => 'Role updated';

  @override
  String get roleStepDone => 'Done';

  @override
  String roleAssignTitle(String name) {
    return 'Assign members — $name';
  }

  @override
  String get roleAssignSubtitle =>
      'Add or remove the members linked directly to this role. A member can hold more than one role.';

  @override
  String roleAssignTabAll(int count) {
    return 'All ($count)';
  }

  @override
  String roleAssignTabAssigned(int count) {
    return 'Assigned ($count)';
  }

  @override
  String get roleAssignSearchHint => 'Search by member name or email…';

  @override
  String get roleAssignAction => 'Assign';

  @override
  String get roleUnassignAction => 'Remove';

  @override
  String get roleAssignNoMembers => 'No employees to show.';

  @override
  String get roleAssignSavedInstantly => 'Changes are saved instantly';

  @override
  String get roleClose => 'Close';

  @override
  String get actionAssignRoles => 'Manage roles';

  @override
  String get memberRolesTitle => 'Member roles';

  @override
  String get memberRolesHint => 'Pick the roles this member holds.';

  @override
  String get announcementsTitle => 'Announcements';

  @override
  String get announcementsSubtitle =>
      'Publish announcements to all employees or selected ones.';

  @override
  String get searchAnnouncementsHint => 'Search announcements…';

  @override
  String get newAnnouncement => 'New announcement';

  @override
  String get announcementsEmpty =>
      'No announcements yet. Publish the first one.';

  @override
  String get announcementsNoResults => 'No announcements match your search.';

  @override
  String get announcementAudienceAll => 'All employees';

  @override
  String get announcementAudienceSelected => 'Selected employees';

  @override
  String get announcementAudienceAllHint => 'All active company employees';

  @override
  String get announcementAudienceSelectedHint =>
      'Pick specific members by name';

  @override
  String announcementRecipientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees',
      one: '1 employee',
    );
    return '$_temp0';
  }

  @override
  String get announcementViewDetails => 'View details';

  @override
  String get announcementDetailsTitle => 'Announcement details';

  @override
  String announcementReadProgress(int read, int total) {
    return '$read of $total read';
  }

  @override
  String get announcementRecipientsTitle => 'Recipients';

  @override
  String get announcementTabAll => 'All';

  @override
  String get announcementTabRead => 'Read';

  @override
  String get announcementTabUnread => 'Not read';

  @override
  String get announcementNotRead => 'Not read yet';

  @override
  String get announcementRecipientsFailed => 'Couldn\'t load the recipients.';

  @override
  String get announcementNoRecipients => 'No recipients to show.';

  @override
  String get announcementEdit => 'Edit announcement';

  @override
  String get announcementDelete => 'Delete announcement';

  @override
  String get announcementDeleteTitle => 'Delete this announcement?';

  @override
  String announcementDeleteBody(String title) {
    return 'The announcement “$title” will be deleted permanently.';
  }

  @override
  String get announcementDeleted => 'Announcement deleted';

  @override
  String get announcementFormNewTitle => 'New announcement';

  @override
  String get announcementFormEditTitle => 'Edit announcement';

  @override
  String get announcementPreviewTitle => 'Preview';

  @override
  String get announcementPreviewFallback => 'Announcement title';

  @override
  String get announcementStepContent => 'Content';

  @override
  String get announcementStepAudience => 'Recipients';

  @override
  String get announcementTitleLabel => 'Title';

  @override
  String get announcementTitleHint => 'A short, clear title';

  @override
  String get announcementTitleRequired => 'Enter the title';

  @override
  String get announcementTitleTooLong =>
      'The title can\'t exceed 150 characters';

  @override
  String get announcementBodyLabel => 'Announcement text';

  @override
  String get announcementBodyHint => 'Write the announcement here…';

  @override
  String get announcementBodyRequired => 'Enter the announcement text';

  @override
  String get announcementNotifyHint =>
      'Recipients are notified instantly when you publish, and you can track who read it from the announcement page.';

  @override
  String get announcementAudienceLocked =>
      'Recipients can\'t be changed after publishing. You can edit the title and text only.';

  @override
  String get announcementNeedRecipients => 'Choose at least one employee.';

  @override
  String get announcementPublish => 'Publish announcement';

  @override
  String get announcementSave => 'Save changes';

  @override
  String get announcementPublished => 'Announcement published';

  @override
  String get announcementUpdated => 'Announcement updated';

  @override
  String get ticketRequestsSubtitle =>
      'Review employee requests and decide to approve or reject them.';

  @override
  String get searchTicketsHint => 'Search requests…';

  @override
  String get ticketTabPending => 'Pending';

  @override
  String get ticketTabAccepted => 'Accepted';

  @override
  String get ticketTabRejected => 'Rejected';

  @override
  String get ticketStatusPending => 'Pending';

  @override
  String get ticketStatusApproved => 'Approved';

  @override
  String get ticketStatusRejected => 'Rejected';

  @override
  String get ticketStatusInProgress => 'In progress';

  @override
  String get ticketStatusCompleted => 'Completed';

  @override
  String get ticketStatusUnknown => 'Unknown';

  @override
  String get ticketFilterTitle => 'Filter requests';

  @override
  String get ticketFilterScope => 'Show';

  @override
  String get ticketScopeAll => 'All requests';

  @override
  String get ticketScopeCreated => 'Created by me';

  @override
  String get ticketScopeAssigned => 'Assigned to me';

  @override
  String get ticketFilterEmployee => 'Employee';

  @override
  String get ticketFilterAllEmployees => 'All employees';

  @override
  String get ticketSearchEmployeesHint => 'Search employees…';

  @override
  String get ticketsEmpty => 'No requests yet.';

  @override
  String get ticketsEmptyPending => 'No pending requests.';

  @override
  String get ticketsEmptyAccepted => 'No accepted requests.';

  @override
  String get ticketsEmptyRejected => 'No rejected requests.';

  @override
  String get ticketsNoResults => 'No requests match your search.';

  @override
  String get ticketAssignedTo => 'Assigned to:';

  @override
  String get ticketNotAssigned => 'Not assigned yet';

  @override
  String get ticketViewDetails => 'View details';

  @override
  String get ticketApprove => 'Approve';

  @override
  String get ticketReject => 'Reject';

  @override
  String get ticketApproveTitle => 'Approve this request?';

  @override
  String get ticketRejectTitle => 'Reject request';

  @override
  String get ticketRejectHint => 'Reason for rejection (required)';

  @override
  String get ticketApprovedDone => 'Request approved.';

  @override
  String get ticketRejectedDone => 'Request rejected.';

  @override
  String get ticketAssignedDone => 'Assignment saved.';

  @override
  String get ticketAssign => 'Assign';

  @override
  String get ticketDetailsTitle => 'Request details';

  @override
  String get ticketDescriptionTitle => 'Request description';

  @override
  String get ticketNoDescription => 'No description.';

  @override
  String get ticketRequester => 'Requested by';

  @override
  String get ticketUnknownRequester => 'Requester unavailable.';

  @override
  String get ticketSubmittedOn => 'Submitted';

  @override
  String get ticketReviewedBy => 'Reviewed by';

  @override
  String get ticketReviewedOn => 'Reviewed on';

  @override
  String get ticketRejectionReason => 'Rejection reason';

  @override
  String get ticketAssigneesTitle => 'Assigned employees';

  @override
  String get ticketNoAssignees => 'No employee has been assigned yet.';

  @override
  String get ticketAssignmentNote => 'Assignment note';

  @override
  String get ticketCompletionNote => 'Completion note';

  @override
  String get ticketManageAssignees => 'Assign employees';

  @override
  String get ticketEditAssignees => 'Change assignees';

  @override
  String get ticketAssignTitle => 'Assign request';

  @override
  String get ticketAssignHint =>
      'Choose the employees who will handle this request.';

  @override
  String get ticketAssignNoteHint => 'Note (optional)';

  @override
  String get ticketAssignConfirm => 'Assign';

  @override
  String get ticketNoEmployees => 'No active employees to show.';

  @override
  String ticketApproveBody(String title) {
    return '“$title” will be marked as approved.';
  }

  @override
  String ticketAssignSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'No one selected',
    );
    return '$_temp0';
  }

  @override
  String get sharedDocsTitle => 'Shared files';

  @override
  String get sharedDocsSubtitle =>
      'Documents you\'ve shared with your employees';

  @override
  String get newSharedDocument => 'New document';

  @override
  String get searchSharedDocsHint => 'Search by title or file name';

  @override
  String get sharedDocsEmpty => 'No shared files yet.';

  @override
  String get sharedDocsNoResults => 'No documents match your search.';

  @override
  String get sharedDocsFilterTitle => 'Filter documents';

  @override
  String get sharedDocsFilterDates => 'Publish date';

  @override
  String get sharedCategoryPdf => 'PDF';

  @override
  String get sharedCategoryImage => 'Images';

  @override
  String get sharedCategoryDocument => 'Documents';

  @override
  String get sharedCategorySpreadsheet => 'Spreadsheets';

  @override
  String get sharedCategoryOther => 'Other';

  @override
  String get sharedDocDetailsTitle => 'Document details';

  @override
  String get sharedDocOpenFile => 'Open file';

  @override
  String get sharedDocFileInfo => 'File information';

  @override
  String get sharedDocFileName => 'File name';

  @override
  String get sharedDocFileSize => 'Size';

  @override
  String get sharedDocPublishedAt => 'Published';

  @override
  String get sharedDocUpdatedAt => 'Last updated';

  @override
  String get sharedDocDescriptionTitle => 'Description and notes';

  @override
  String get sharedDocEdit => 'Edit document';

  @override
  String get sharedDocDelete => 'Delete document';

  @override
  String get sharedDocDeleteTitle => 'Delete this document?';

  @override
  String sharedDocDeleteBody(String title) {
    return 'The document “$title” will be deleted permanently and employees will lose access to it.';
  }

  @override
  String get sharedDocDeleted => 'Document deleted';

  @override
  String get sharedDocFormNewTitle => 'New shared document';

  @override
  String get sharedDocFormEditTitle => 'Edit document';

  @override
  String get sharedDocStepTitle => 'Document title';

  @override
  String get sharedDocStepFile => 'File and document details';

  @override
  String get sharedDocStepDescription => 'Description and notes (optional)';

  @override
  String get sharedDocTitleLabel => 'Document title';

  @override
  String get sharedDocTitleHint => 'Enter the document title…';

  @override
  String get sharedDocTitleRequired => 'Please enter the document title';

  @override
  String get sharedDocPickFile => 'Tap to choose a file from your device';

  @override
  String get sharedDocFileHint =>
      'PDF, Word, Excel, images or archives (up to 10 MB)';

  @override
  String get sharedDocFileRequired => 'Please choose the file to upload';

  @override
  String get sharedDocFileLocked =>
      'The file can\'t be replaced after publishing. To change it, delete the document and upload a new one.';

  @override
  String get sharedDocDescriptionHint =>
      'Add a description of the document or instructions for recipients…';

  @override
  String get sharedDocPreviewFallback => 'Document title';

  @override
  String get sharedDocPublish => 'Publish document';

  @override
  String get sharedDocSave => 'Save changes';

  @override
  String get sharedDocPublished => 'Document published';

  @override
  String get sharedDocUpdated => 'Document updated';

  @override
  String get reportsSubtitle =>
      'Review the work reports your employees submit.';

  @override
  String get searchReportsHint => 'Search reports…';

  @override
  String get reportsEmpty => 'No work reports yet.';

  @override
  String get reportsNoResults => 'No reports match your search.';

  @override
  String reportsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get reportGeneral => 'General report';

  @override
  String get reportGeneralHint =>
      'This report is not linked to any project or task.';

  @override
  String get reportDetailsTitle => 'Report details';

  @override
  String get reportCreatedBy => 'Created by';

  @override
  String get reportCreatedAt => 'Created';

  @override
  String get reportProjectsTitle => 'Projects';

  @override
  String get reportTasksTitle => 'Tasks';

  @override
  String get reportNoNote => 'No notes were written for this item.';

  @override
  String reportProjectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
    );
    return '$_temp0';
  }

  @override
  String reportTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get auditLogsTitle => 'Audit log';

  @override
  String get auditLogsEmpty => 'No audit log entries.';

  @override
  String get auditLogChanges => 'Changes';

  @override
  String get auditLogNoChanges => 'No changes recorded.';

  @override
  String get auditLogAction => 'Action';

  @override
  String get auditLogSubject => 'Subject type';

  @override
  String get auditLogAll => 'All';

  @override
  String get auditLogDateFrom => 'From date';

  @override
  String get auditLogDateTo => 'To date';

  @override
  String get auditSubjectProject => 'Project';

  @override
  String get auditSubjectTask => 'Task';

  @override
  String get auditSubjectWorkReport => 'Work report';

  @override
  String get auditSubjectTicketRequest => 'Ticket request';

  @override
  String get auditSubjectAnnouncement => 'Announcement';

  @override
  String get auditSubjectSharedDocument => 'Shared document';

  @override
  String accountLockedFor(String remaining) {
    return 'Try again in $remaining.';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get biometricConfirmToEnable =>
      'Confirm your identity to enable biometric login.';

  @override
  String get biometricEnableFailed => 'Biometric login could not be enabled.';

  @override
  String get biometricFailed => 'Biometric authentication failed.';

  @override
  String get biometricLockedOut => 'Biometric login is temporarily locked.';

  @override
  String get biometricLogin => 'Sign in with biometrics';

  @override
  String get biometricMoreSubtitle =>
      'Use your fingerprint or face to sign in faster.';

  @override
  String get biometricPromptReason => 'Verify your identity to sign in.';

  @override
  String get biometricTitle => 'Biometric login';

  @override
  String get biometricUnavailable =>
      'Biometric authentication is unavailable on this device.';

  @override
  String get biometricUnlockTitle => 'Unlock with biometrics';

  @override
  String get changeRecoveryMethod => 'Choose another recovery method';

  @override
  String get continueAction => 'Continue';

  @override
  String get errorRateLimited => 'Too many attempts. Please try again later.';

  @override
  String get forgotPasswordSubtitle => 'Recover access to your account.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get loginIdentifier => 'Email or phone number';

  @override
  String get newPassword => 'New password';

  @override
  String get orUsePassword => 'Or use your password';

  @override
  String get passwordResetSuccess => 'Password reset successful';

  @override
  String get passwordResetSuccessBody =>
      'You can now sign in with your new password.';

  @override
  String recoveryCodeSentTo(String destination) {
    return 'A verification code was sent to $destination.';
  }

  @override
  String get recoveryNoOptions =>
      'No recovery methods are available for this account.';

  @override
  String get recoveryOptionEmail => 'Email';

  @override
  String get recoveryOptionOther => 'Text message';

  @override
  String get recoveryOptionWhatsapp => 'WhatsApp';

  @override
  String recoveryOptionsSubtitle(String identifier) {
    return 'Choose how to recover access to $identifier.';
  }

  @override
  String get recoveryOptionsTitle => 'Recover your account';

  @override
  String get resetPasswordAction => 'Reset password';

  @override
  String get sendRecoveryCode => 'Send verification code';

  @override
  String tooManyRequestsFor(String remaining) {
    return 'Try again in $remaining.';
  }

  @override
  String get auditLogsSubtitle => 'Who changed what, and when';

  @override
  String get auditLogFilterTitle => 'Filter the log';

  @override
  String get auditLogDateRange => 'Date range';

  @override
  String get auditLogDetailsTitle => 'Entry details';

  @override
  String get auditLogSubjectName => 'Record';

  @override
  String get auditLogRecordId => 'Record ID';

  @override
  String get auditLogWhen => 'Date and time';

  @override
  String get auditLogBefore => 'Before';

  @override
  String get auditLogAfter => 'After';

  @override
  String get auditSystemActor => 'System';

  @override
  String get auditValueYes => 'Yes';

  @override
  String get auditValueNo => 'No';

  @override
  String auditChangesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get auditSubjectArchiveDocument => 'Archive document';

  @override
  String get auditSubjectArchiveCategory => 'Archive category';

  @override
  String get auditSubjectPlatformAccount => 'Platform account';

  @override
  String get auditSubjectTenant => 'Company';

  @override
  String get auditSubjectUser => 'Member';

  @override
  String get auditSubjectRole => 'Role';

  @override
  String get auditVerbCreated => 'Created';

  @override
  String get auditVerbUpdated => 'Updated';

  @override
  String get auditVerbDeleted => 'Deleted';

  @override
  String get auditVerbRestored => 'Restored';

  @override
  String get auditVerbApproved => 'Approved';

  @override
  String get auditVerbRejected => 'Rejected';

  @override
  String get auditVerbAssigned => 'Assigned';

  @override
  String get auditVerbStatusChanged => 'Status changed';

  @override
  String get auditVerbOverallStatusChanged => 'Overall status changed';

  @override
  String get auditVerbEmployeeAssignmentStatusChanged =>
      'Employee status changed';

  @override
  String get auditVerbAssignedEmployeesChanged => 'Assignees changed';

  @override
  String get auditVerbContextsChanged => 'Report items changed';

  @override
  String get auditVerbAttachmentsAdded => 'Attachments added';

  @override
  String get auditVerbAttachmentDeleted => 'Attachment deleted';

  @override
  String get auditVerbFileReplaced => 'File replaced';

  @override
  String get auditVerbBrandingUpdated => 'Branding updated';

  @override
  String get auditVerbLogoUpdated => 'Logo updated';

  @override
  String get auditVerbRoleChanged => 'Roles changed';

  @override
  String get auditVerbPermissionsChanged => 'Permissions changed';

  @override
  String get auditVerbContactVerificationRequested =>
      'Contact verification requested';

  @override
  String get auditVerbContactVerified => 'Contact verified';

  @override
  String get auditVerbContactVerificationCancelled =>
      'Contact verification cancelled';

  @override
  String get auditVerbContactChanged => 'Contact changed';

  @override
  String get auditVerbContactRemoved => 'Contact removed';

  @override
  String get auditFieldName => 'Name';

  @override
  String get auditFieldTitle => 'Title';

  @override
  String get auditFieldDescription => 'Description';

  @override
  String get auditFieldBody => 'Text';

  @override
  String get auditFieldStatus => 'Status';

  @override
  String get auditFieldPriority => 'Priority';

  @override
  String get auditFieldStartDate => 'Start date';

  @override
  String get auditFieldEndDate => 'End date';

  @override
  String get auditFieldAssignees => 'Assignees';

  @override
  String get auditFieldIsActive => 'Active';

  @override
  String get auditFieldEmail => 'Email';

  @override
  String get auditFieldPhone => 'Phone';

  @override
  String get auditFieldPosition => 'Position';

  @override
  String get auditFieldAudience => 'Audience';

  @override
  String get auditFieldRoles => 'Roles';

  @override
  String get auditFieldPermissions => 'Permissions';

  @override
  String get auditFieldParentRole => 'Parent role';

  @override
  String get auditFieldFileName => 'File name';

  @override
  String get auditFieldNote => 'Note';

  @override
  String get auditFieldRejectionReason => 'Rejection reason';

  @override
  String get inviteMemberHintWhatsapp =>
      'We\'ll send an invitation on WhatsApp so the member can create an account and join your team.';

  @override
  String get inviteRolesLabel => 'Roles';

  @override
  String get inviteRolesHint =>
      'Choose the roles that define what this employee can do. At least one is required.';

  @override
  String get inviteRolesRequired => 'Choose at least one role.';

  @override
  String get inviteNoRoles =>
      'No roles available. Create a role first from Roles & Permissions.';

  @override
  String get inviteDeliveryFailed =>
      'The WhatsApp message could not be delivered.';

  @override
  String get phoneFieldHelper =>
      'Pick a country code, or type the full number starting with +.';

  @override
  String get countrySearchHint => 'Search by country or code';

  @override
  String get countryNoResults => 'No matching countries';

  @override
  String get moreArchive => 'Electronic archive';

  @override
  String get archiveTitle => 'Electronic archive';

  @override
  String get archiveSubtitle =>
      'Official company documents and their expiry dates';

  @override
  String get archiveNewDocument => 'New document';

  @override
  String get archiveSearchHint => 'Search by document name';

  @override
  String archiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0';
  }

  @override
  String get archiveEmpty => 'No documents in the archive yet';

  @override
  String get archiveNoResults => 'No documents match your search';

  @override
  String get archiveUncategorized => 'Uncategorized';

  @override
  String get archiveFilterTitle => 'Filter & sort';

  @override
  String get archiveFilterStatus => 'Status';

  @override
  String get archiveFilterIssued => 'Issue date';

  @override
  String get archiveFilterExpiry => 'Expiry date';

  @override
  String get archiveSortBy => 'Sort by';

  @override
  String get archiveSortCreated => 'Date added';

  @override
  String get archiveSortExpiry => 'Expiry date';

  @override
  String get archiveSortIssued => 'Issue date';

  @override
  String get archiveSortName => 'Name';

  @override
  String get archiveSortAsc => 'Ascending';

  @override
  String get archiveSortDesc => 'Descending';

  @override
  String get archiveStatusPermanent => 'Permanent';

  @override
  String get archiveStatusValid => 'Valid';

  @override
  String get archiveStatusExpiringSoon => 'Expiring soon';

  @override
  String get archiveStatusExpired => 'Expired';

  @override
  String archiveExpiredAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expired $count days ago',
      one: 'Expired 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String archiveNotifyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get archiveDetailsTitle => 'Document details';

  @override
  String get archiveOpenFile => 'Open document';

  @override
  String get archiveDownload => 'Download';

  @override
  String get archiveInfoTitle => 'Document information';

  @override
  String get archiveFieldName => 'Title';

  @override
  String get archiveFieldReference => 'Reference number';

  @override
  String get archiveFieldCategory => 'Category';

  @override
  String get archiveFieldAuthority => 'Issuing authority';

  @override
  String get archiveFieldIssued => 'Issue date';

  @override
  String get archiveFieldExpires => 'Expiry date';

  @override
  String get archiveFieldStatus => 'Status';

  @override
  String get archiveFieldNotify => 'Reminder before expiry';

  @override
  String get archiveFieldUploadedBy => 'Uploaded by';

  @override
  String get archiveFieldAdded => 'Date added';

  @override
  String get archiveFieldFile => 'File name';

  @override
  String get archivePermanentValue => 'No expiry';

  @override
  String get archiveNotesTitle => 'Notes';

  @override
  String get archiveDelete => 'Move to trash';

  @override
  String get archiveDeleteTitle => 'Move to trash?';

  @override
  String archiveDeleteBody(String name) {
    return '“$name” will be moved to the trash. You can restore it within 30 days.';
  }

  @override
  String get archiveDeleted => 'Moved to trash.';

  @override
  String get archiveFormNewTitle => 'Add document';

  @override
  String get archiveFormEditTitle => 'Edit document';

  @override
  String get archivePreviewFallback => 'Document title';

  @override
  String get archiveStepBasics => 'Basic information';

  @override
  String get archiveStepFile => 'File';

  @override
  String get archiveStepDates => 'Dates and reminder';

  @override
  String get archiveStepNotes => 'Notes';

  @override
  String get archiveNameLabel => 'Title';

  @override
  String get archiveNameHint => 'Enter the document title';

  @override
  String get archiveNameRequired => 'Title is required';

  @override
  String get archiveReferenceLabel => 'Reference number (optional)';

  @override
  String get archiveReferenceHint => 'e.g. DOC-2026-001';

  @override
  String get archiveAuthorityLabel => 'Issuing authority (optional)';

  @override
  String get archiveAuthorityHint => 'e.g. Ministry of Commerce';

  @override
  String get archiveCategoryLabel => 'Category';

  @override
  String get archiveNoCategory => 'None';

  @override
  String get archiveAddCategory => 'New category';

  @override
  String get archiveCategoryNameLabel => 'Category name';

  @override
  String get archivePickFile => 'Tap to choose a file';

  @override
  String get archiveFileHint => 'PDF, images, Word or Excel (up to 10 MB)';

  @override
  String get archiveFileRequired => 'Please choose a file';

  @override
  String get archiveReplaceFile => 'Replace file';

  @override
  String get archiveKeepFile => 'Leave it as is to keep the current file.';

  @override
  String get archiveIssuedOn => 'Issue date';

  @override
  String get archiveExpiresOn => 'Expiry date';

  @override
  String get archivePermanentLabel => 'Permanent document (no expiry date)';

  @override
  String get archiveExpiryRequired =>
      'Choose an expiry date or mark the document as permanent';

  @override
  String get archiveExpiryBeforeIssue =>
      'The expiry date is before the issue date';

  @override
  String get archiveNotifyLabel => 'Remind me before expiry';

  @override
  String get archiveNotifyCustom => 'Custom';

  @override
  String get archiveNotifyCustomLabel => 'Days (1 to 365)';

  @override
  String get archiveNotifyInvalid => 'Enter a number between 1 and 365';

  @override
  String get archiveNotesHint => 'Add any extra notes…';

  @override
  String get archiveSave => 'Save document';

  @override
  String get archiveAdded => 'Document added to the archive.';

  @override
  String get archiveUpdated => 'Document updated.';

  @override
  String get archiveCategoriesTitle => 'Categories';

  @override
  String get archiveCategoriesEmpty => 'No categories yet. Add the first one.';

  @override
  String get archiveCategoryAdd => 'Add';

  @override
  String get archiveCategoryDeleteTitle => 'Delete category?';

  @override
  String archiveCategoryDeleteBody(String name) {
    return 'The category “$name” will be deleted.';
  }

  @override
  String get archiveCategoryDeleteBlocked =>
      'This category still has documents. Move them to another category first.';

  @override
  String get archiveTrashTitle => 'Trash';

  @override
  String get archiveTrashSubtitle => 'Deleted documents are kept for 30 days';

  @override
  String get archiveTrashEmpty => 'The trash is empty';

  @override
  String get archiveRestore => 'Restore';

  @override
  String get archiveRestored => 'Document restored.';

  @override
  String archivePurgeIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted permanently in $count days',
      one: 'Deleted permanently in 1 day',
      zero: 'Deleted permanently today',
    );
    return '$_temp0';
  }

  @override
  String archiveDeletedOn(String date) {
    return 'Deleted $date';
  }
}
