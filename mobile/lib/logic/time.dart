// Times in the phone's local time zone, like the console's "Stopped programs";
// words and day/month names in the language on screen ([AppLocalizations]).

import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

String _two(int n) => n.toString().padLeft(2, '0');

DateTime _local(int unix) =>
    DateTime.fromMillisecondsSinceEpoch(unix * 1000, isUtc: true).toLocal();

DateTime _midnight(DateTime t) => DateTime(t.year, t.month, t.day);

/// The period filter of "Stopped programs".
enum Period {
  hour,
  today,
  week,
  all;

  String label(AppLocalizations l) => switch (this) {
    Period.hour => l.periodHour,
    Period.today => l.periodToday,
    Period.week => l.periodWeek,
    Period.all => l.periodAll,
  };

  /// The first minute to show (Unix seconds); 0 = no limit.
  int since(DateTime now) {
    final n = now.millisecondsSinceEpoch ~/ 1000;
    switch (this) {
      case Period.hour:
        return n - 3600;
      case Period.today:
        return _midnight(now.toLocal()).millisecondsSinceEpoch ~/ 1000;
      case Period.week:
        return n - 7 * 86400;
      case Period.all:
        return 0;
    }
  }
}

/// "14:05" today, "Wed 16 Dec 14:05" in the last 6 days, "16 Dec 2026 14:05"
/// before.
String formatKillTime(AppLocalizations l, int unix, DateTime now) {
  final t = _local(unix);
  final hm = '${_two(t.hour)}:${_two(t.minute)}';
  final today = _midnight(now.toLocal());
  final day = _midnight(t);
  if (day == today) return hm;
  final days = today.difference(day).inDays;
  if (days > 0 && days < 7) return '${_weekdayDay(l, t)} $hm';
  return '${DateFormat('d MMM y', l.localeName).format(t)} $hm';
}

/// "Wed 16 Dec" (in the language on screen).
String _weekdayDay(AppLocalizations l, DateTime t) =>
    DateFormat('EEE d MMM', l.localeName).format(t);

/// Section title for a day: "Today", "Yesterday", "Wed 16 Dec", "16 Dec 2025".
String formatDay(AppLocalizations l, int unix, DateTime now) {
  final t = _local(unix);
  final today = _midnight(now.toLocal());
  final days = today.difference(_midnight(t)).inDays;
  if (days == 0) return l.today;
  if (days == 1) return l.yesterday;
  if (days > 0 && days < 7) return _weekdayDay(l, t);
  if (t.year == now.toLocal().year) return DateFormat('d MMM', l.localeName).format(t);
  return DateFormat('d MMM y', l.localeName).format(t);
}

/// "14:05".
String formatClock(int unix) {
  final t = _local(unix);
  return '${_two(t.hour)}:${_two(t.minute)}';
}

/// Local day key (for grouping).
int dayKey(int unix) {
  final t = _local(unix);
  return t.year * 10000 + t.month * 100 + t.day;
}

/// "just now", "5 min ago", "3 h ago", "2 days ago", "never".
String ago(AppLocalizations l, int unix, DateTime now) {
  if (unix <= 0) return l.agoNever;
  final s = now.millisecondsSinceEpoch ~/ 1000 - unix;
  if (s < 60) return l.agoJustNow;
  if (s < 3600) return l.agoMinutes(s ~/ 60);
  if (s < 86400) return l.agoHours(s ~/ 3600);
  return l.agoDays(s ~/ 86400);
}

/// "15 min", "1 day", "3 h".
String formatDuration(AppLocalizations l, int seconds) {
  if (seconds % 86400 == 0) return l.durationDays(seconds ~/ 86400);
  if (seconds % 3600 == 0) return l.durationHours(seconds ~/ 3600);
  return l.durationMinutes(seconds ~/ 60);
}
