enum InsightType {
  success,
  warning,
  info,
  achievement,
}

class AppInsight {
  final String title;
  final String message;
  final InsightType type;
  final int priority;

  const AppInsight({
    required this.title,
    required this.message,
    required this.type,
    this.priority = 0,
  });
}