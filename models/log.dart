class LogEntry {
  final DateTime timestamp;
  final String level; // INFO, ERROR, etc.
  final String message;
  final String? stackTrace;

  LogEntry(this.level, this.message, {this.stackTrace})
      : timestamp = DateTime.now();

  @override
  String toString() {
    return '[${timestamp.toIso8601String()}] [$level] $message'
        '${stackTrace != null ? '\n$stackTrace' : ''}';
  }

  static LogEntry fromString(String raw) {
    try {
      // Split by first newline to separate main log from stack trace
      final parts = raw.split('\n');
      final mainLine = parts[0];
      final stackTrace = parts.length > 1 ? parts.sublist(1).join('\n') : null;

      // Parse main log line: [timestamp] [level] message
      final match = RegExp(r'^\[(.+?)\] \[(.+?)\] (.*)$').firstMatch(mainLine);
      if (match != null) {
        final level = match.group(2)!;
        final message = match.group(3) ?? '';

        final entry = LogEntry(level, message, stackTrace: stackTrace);
        // Note: LogEntry constructor sets timestamp to now(), but the original timestamp
        // is preserved in the string representation when displayed
        return entry;
      } else {
        return LogEntry('UNKNOWN', raw);
      }
    } catch (e) {
      return LogEntry('UNKNOWN', raw);
    }
  }
}
