// Times in the phone's local time zone, like the console's "Stopped programs".

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');

DateTime _local(int unix) =>
    DateTime.fromMillisecondsSinceEpoch(unix * 1000, isUtc: true).toLocal();

DateTime _midnight(DateTime t) => DateTime(t.year, t.month, t.day);

/// The period filter of "Stopped programs".
enum Period {
  hour('Last hour'),
  today('Today'),
  week('Last 7 days'),
  all('Everything kept');

  const Period(this.label);
  final String label;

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
String formatKillTime(int unix, DateTime now) {
  final t = _local(unix);
  final hm = '${_two(t.hour)}:${_two(t.minute)}';
  final today = _midnight(now.toLocal());
  final day = _midnight(t);
  if (day == today) return hm;
  final days = today.difference(day).inDays;
  if (days > 0 && days < 7) {
    return '${_weekdays[t.weekday - 1]} ${t.day} ${_months[t.month - 1]} $hm';
  }
  return '${t.day} ${_months[t.month - 1]} ${t.year} $hm';
}

/// Section title for a day: "Today", "Yesterday", "Wed 16 Dec", "16 Dec 2025".
String formatDay(int unix, DateTime now) {
  final t = _local(unix);
  final today = _midnight(now.toLocal());
  final days = today.difference(_midnight(t)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  if (days > 0 && days < 7) {
    return '${_weekdays[t.weekday - 1]} ${t.day} ${_months[t.month - 1]}';
  }
  if (t.year == now.toLocal().year) {
    return '${t.day} ${_months[t.month - 1]}';
  }
  return '${t.day} ${_months[t.month - 1]} ${t.year}';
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
String ago(int unix, DateTime now) {
  if (unix <= 0) return 'never';
  final s = now.millisecondsSinceEpoch ~/ 1000 - unix;
  if (s < 60) return 'just now';
  if (s < 3600) return '${s ~/ 60} min ago';
  if (s < 86400) return '${s ~/ 3600} h ago';
  final d = s ~/ 86400;
  return d == 1 ? '1 day ago' : '$d days ago';
}

/// "15 min", "1 day", "3 h".
String formatDuration(int seconds) {
  if (seconds % 86400 == 0) {
    final d = seconds ~/ 86400;
    return d == 1 ? '1 day' : '$d days';
  }
  if (seconds % 3600 == 0) return '${seconds ~/ 3600} h';
  return '${seconds ~/ 60} min';
}
