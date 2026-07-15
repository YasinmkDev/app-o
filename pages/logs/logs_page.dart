import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../models/log.dart';
import '../../services/log_service.dart';
import '../management/administration management/administrations.dart';
import 'package:resturantpos/constants.dart';

// Assume you already have LogService and LogEntry classes.

class LogViewer extends StatefulWidget {
  const LogViewer({super.key});

  @override
  State<LogViewer> createState() => _LogViewerState();
}

class _LogViewerState extends State<LogViewer> {
  double _fontSize = 14.0;
  List<LogEntry> allLogs = [];
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  // Pagination
  static const int _pageSize = 50;
  int _currentPage = 0;
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadLogs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      // Load more when 80% scrolled
      _loadMoreLogs();
    }
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentPage = 0;
    });

    try {
      final logService = LogService();

      // Initialize log service if not already initialized
      await logService.init();

      // Load logs from file (this will populate _entries in LogService)
      await logService.getAllLogs();

      // Get logs from memory (now populated from file)
      final logs = logService.logs;

      setState(() {
        allLogs = List.from(logs); // Create a mutable copy
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading logs: $e';
        _isLoading = false;
        // Still try to show in-memory logs if available
        allLogs = List.from(LogService().logs); // Create a mutable copy
      });
    }
  }

  Future<void> _loadMoreLogs() async {
    if (_isLoadingMore || _isLoading) return;

    final totalLogs = filteredLogs.length;
    final nextPageStart = (_currentPage + 1) * _pageSize;

    if (nextPageStart >= totalLogs) {
      // No more logs to load
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading delay for smooth UX
    await Future.delayed(const Duration(milliseconds: 100));

    setState(() {
      _currentPage++;
      _isLoadingMore = false;
    });
  }

  List<LogEntry> get filteredLogs {
    List<LogEntry> filtered;
    if (_searchQuery.isEmpty) {
      filtered = allLogs;
    } else {
      filtered = allLogs.where((log) {
        final combined =
            '${log.level} ${log.message} ${log.stackTrace ?? ''}'.toLowerCase();
        return combined.contains(_searchQuery.toLowerCase());
      }).toList();
    }
    return filtered;
  }

  List<LogEntry> get paginatedLogs {
    final filtered = filteredLogs;
    final endIndex = ((_currentPage + 1) * _pageSize).clamp(0, filtered.length);
    return filtered.sublist(0, endIndex);
  }

  bool get hasMoreLogs {
    final totalLogs = filteredLogs.length;
    return (_currentPage + 1) * _pageSize < totalLogs;
  }

  Color getColor(String level) {
    switch (level) {
      case 'ERROR':
        return kRedColor;
      case 'FATAL':
        return kRedColor;
      case 'WARNING':
        return kOrangeColor;
      case 'INFO':
        return kGreenColor;
      case 'DEBUG':
        return kBlueColor;
      case 'VERBOSE':
        return kGreyColor.withValues(alpha: 0.5);
      default:
        return kWhiteColor;
    }
  }

  IconData getIcon(String level) {
    switch (level) {
      case 'ERROR':
        return Icons.error;
      case 'FATAL':
        return Icons.warning_amber;
      case 'WARNING':
        return Icons.warning;
      case 'INFO':
        return Icons.info;
      case 'DEBUG':
        return Icons.bug_report;
      case 'VERBOSE':
        return Icons.notes;
      default:
        return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Log Viewer"),
        actions: [
          // Administrations button - small option
          Tooltip(
            message: 'Administrations',
            child: IconButton(
              icon: const Icon(Icons.settings, size: 20),
              onPressed: () {
                Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => const AdministrationsPage(),
                  ),
                );
              },
            ),
          ),
          IconButton(
              icon: const Icon(Icons.zoom_in),
              onPressed: () => setState(() => _fontSize += 1)),
          IconButton(
              icon: const Icon(Icons.zoom_out),
              onPressed: () => setState(
                  () => _fontSize = _fontSize > 6 ? _fontSize - 1 : 6)),
          IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                // Show confirmation dialog
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear All Logs'),
                    content: const Text(
                        'Are you sure you want to delete all logs? This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          foregroundColor: kRedColor,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirmed != true) return;

                try {
                  final logService = LogService();
                  await logService.init();
                  await logService.clear();

                  if (mounted) {
                    setState(() {
                      allLogs = []; // Set to empty mutable list
                      _searchQuery = '';
                      _currentPage = 0;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All logs cleared successfully'),
                        backgroundColor: kGreenColor,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                } catch (e) {
                  // Show error if deletion fails
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error clearing logs: $e'),
                        backgroundColor: kRedColor,
                      ),
                    );
                  }
                }
              }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: EdgeInsets.all(kPaddingSmall),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search logs...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _currentPage = 0; // Reset pagination on search
                });
              },
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && allLogs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: kRedColor),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: kRedColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadLogs,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : allLogs.isEmpty
                  ? const Center(
                      child: Text(
                        'No logs available',
                        style: TextStyle(fontSize: 16, color: kGreyColor),
                      ),
                    )
                  : filteredLogs.isEmpty
                      ? const Center(
                          child: Text(
                            'No logs match your search',
                            style: TextStyle(fontSize: 16, color: kGreyColor),
                          ),
                        )
                      : Column(
                          children: [
                            // Log count indicator
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: kPaddingMedium, vertical: kPaddingSmall),
                              color: Theme.of(context).colorScheme.surface,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Showing ${paginatedLogs.length} of ${filteredLogs.length} logs',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: kGreyColor.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  if (hasMoreLogs)
                                    Text(
                                      'Scroll to load more',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: kBlueColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            // Paginated list
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: EdgeInsets.all(kPaddingSmall),
                                itemCount: paginatedLogs.length +
                                    (hasMoreLogs ? 1 : 0),
                                // Add cache extent for better scrolling performance
                                cacheExtent: 500,
                                itemBuilder: (context, index) {
                                  // Show loading indicator at the end
                                  if (index == paginatedLogs.length) {
                                    return Padding(
                                      padding: EdgeInsets.all(kPaddingMedium),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }

                                  final log = paginatedLogs[index];
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 4.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          getIcon(log.level),
                                          color: getColor(log.level),
                                          size: _fontSize + 6,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: SelectableText(
                                            log.toString(),
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: _fontSize,
                                              color: getColor(log.level),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
    );
  }
}
