import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:path_provider/path_provider.dart';

import '../models/log.dart';

/// implement this later for sharing logs.
/// final file = await LogService().getLogFile();
class LogService {
  static final LogService _instance = LogService._internal();
  factory LogService() => _instance;
  LogService._internal();

  final List<LogEntry> _entries = [];
  File? _logFile;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _logFile = File('${dir.path}/app.log');
    if (!await _logFile!.exists()) {
      await _logFile!.create(recursive: true);
    }
  }

  List<LogEntry> get logs => List.unmodifiable(_entries);

  Future<void> log(String level, String message, {String? stackTrace}) async {
    final entry = LogEntry(level, message, stackTrace: stackTrace);
    _entries.add(entry);

    final text = '${entry.toString()}\n';
    debugPrint(text); // optional console output

    if (_logFile != null) {
      await _logFile!.writeAsString(text, mode: FileMode.append, flush: true);
    }
  }

  Future<void> clear() async {
    _entries.clear();
    if (_logFile != null) await _logFile!.writeAsString('');
  }

  Future<void> getAllLogs() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      _logFile = File('${dir.path}/app.log');

      if (await _logFile!.exists()) {
        final content = await _logFile!.readAsString();
        if (content.isNotEmpty) {
          // Clear existing entries before loading from file
          _entries.clear();

          // Split by newlines and process
          final lines = content.split('\n');
          String? currentLogLine;
          StringBuffer? currentStackTrace;

          for (final line in lines) {
            final trimmed = line.trim();

            // Check if this line starts a new log entry (starts with [timestamp])
            if (trimmed.startsWith('[') && trimmed.contains('] [')) {
              // Save previous log entry if exists
              if (currentLogLine != null) {
                try {
                  final entry = LogEntry.fromString(currentLogLine +
                      (currentStackTrace != null
                          ? '\n${currentStackTrace.toString()}'
                          : ''));
                  _entries.add(entry);
                } catch (e) {
                  // If parsing fails, add as unknown log entry
                  _entries.add(LogEntry('UNKNOWN', currentLogLine));
                }
              }

              // Start new log entry
              currentLogLine = trimmed;
              currentStackTrace = null;
            } else if (trimmed.isNotEmpty && currentLogLine != null) {
              // This is a continuation (stack trace line)
              if (currentStackTrace == null) {
                currentStackTrace = StringBuffer(trimmed);
              } else {
                currentStackTrace.write('\n$trimmed');
              }
            }
          }

          // Don't forget the last entry
          if (currentLogLine != null) {
            try {
              final entry = LogEntry.fromString(currentLogLine +
                  (currentStackTrace != null
                      ? '\n${currentStackTrace.toString()}'
                      : ''));
              _entries.add(entry);
            } catch (e) {
              _entries.add(LogEntry('UNKNOWN', currentLogLine));
            }
          }
        }
      } else {
        await _logFile!.create(recursive: true);
      }
    } catch (e) {
      debugPrint('Error loading logs from file: $e');
      // Don't throw, just log the error
    }
  }

  Future<File?> getLogFile() async => _logFile;
}
