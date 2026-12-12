/// Utilities for deterministic local calendar dates and cross-session hashes.
class BrainDateUtils {
  BrainDateUtils._();

  static String localDateKey(DateTime dateTime) {
    final local = dateTime.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date key: $key');
    }
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    return DateTime(y, m, d);
  }

  static bool isNextCalendarDay(String previousKey, String currentKey) {
    try {
      final prev = parseDateKey(previousKey);
      final curr = parseDateKey(currentKey);
      final expectedNext = DateTime(prev.year, prev.month, prev.day + 1);
      return expectedNext.year == curr.year &&
          expectedNext.month == curr.month &&
          expectedNext.day == curr.day;
    } catch (_) {
      return false;
    }
  }

  static int dateKeyAsInt(String key) {
    final parsed = parseDateKey(key);
    return parsed.year * 10000 + parsed.month * 100 + parsed.day;
  }

  /// Stable 31-bit FNV-1a deterministic seed across app restarts and platforms.
  static int deterministicSeed(List<Object> parts) {
    var hash = 0x811c9dc5;
    for (final part in parts) {
      final str = part.toString();
      for (var i = 0; i < str.length; i++) {
        hash ^= str.codeUnitAt(i);
        hash = (hash * 0x01000193) & 0x7fffffff;
      }
      hash ^= 0xff;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
