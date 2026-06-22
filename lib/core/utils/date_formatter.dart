import 'package:intl/intl.dart';

extension DateTimeFormatter on DateTime {
  /// "2h ago", "3d ago", or "Jan 15"
  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inSeconds < 60)  return 'Just now';
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24)  return '${diff.inHours}h ago';
    if (diff.inDays    < 7)   return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(this);
  }

  /// "January 15, 2025 • 3:45 PM"
  String get fullDate =>
      DateFormat('MMMM d, yyyy • h:mm a').format(this);

  /// "Jan 15, 2025"
  String get shortDate => DateFormat('MMM d, yyyy').format(this);
}