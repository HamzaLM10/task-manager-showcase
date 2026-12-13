/// حالات المشروع كما يرسلها الـ API.
enum ProjectStatus {
  notStarted('not_started'),
  inProgress('in_progress'),
  blocked('blocked'),
  completed('completed');

  const ProjectStatus(this.apiValue);

  final String apiValue;

  static ProjectStatus fromApi(String? value) {
    for (final status in values) {
      if (status.apiValue == value) {
        return status;
      }
    }
    return ProjectStatus.notStarted;
  }
}

/// أولويات المشروع كما يرسلها الـ API.
enum ProjectPriority {
  low('low'),
  medium('medium'),
  high('high'),
  urgent('urgent');

  const ProjectPriority(this.apiValue);

  final String apiValue;

  static ProjectPriority fromApi(String? value) {
    for (final priority in values) {
      if (priority.apiValue == value) {
        return priority;
      }
    }
    return ProjectPriority.medium;
  }
}
