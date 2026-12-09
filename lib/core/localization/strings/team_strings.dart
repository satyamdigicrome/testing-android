import '../app_string/app_string.dart';

abstract final class TeamStrings {
  // Field titles and placeholders for the team forms.
  static const teamName = 'Team name';
  static const teamNameHint = 'e.g. Design team';
  static const description = 'Description';
  static const teamDescriptionHint = 'What does this team work on?';
  static const requestTitle = 'Title';
  static const requestTitleHint = 'e.g. Need a product photographer';
  static const requestDescriptionHint = 'Describe the work and who you need';
  static const projectLocation = 'Project location';
  static const projectLocationHint = 'Select the project location';
  static const projectTimeFrame = 'Project time frame';
  static const projectTimeFrameHint = 'Select start and end dates';
  static const filesAndPictures = 'Files & pictures';
  static const uploadHint = 'Upload File & Picture';
  static const teamMembers = 'Team members';
  static const startDate = 'Start date';
  static const startDateHint = 'Select a start date';

  static String requestProviders(int count) =>
      'Request selected providers (${AppStrings.persianDigits(count)})';
  static String peopleCount(int count) =>
      'People (${AppStrings.persianDigits(count)})';
  static String duration(Duration value) => value.inDays > 0
      ? '${AppStrings.persianDigits(value.inDays)} days'
      : '${AppStrings.persianDigits(value.inHours)} hours';
  static String selectedFileSize(int? bytes) => bytes == null
      ? 'Selected'
      : 'Selected · ${AppStrings.persianDigits((bytes / 1024).toStringAsFixed(1))} KB';

  static const selectMembers = 'Select team members';

  /// Shown until backend group/team messaging is available.
  static const messagingUnavailable = 'هنوز در دسترس نیست';

  static String done(int count) => '${AppStrings.done} ($count)';
  static String addMember(String name) => 'Add $name to team';
  static String removeMember(String name) => 'Remove $name from team';
}
