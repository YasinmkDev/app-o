/// Lets [BranchTransferItemPage] trigger a refetch on [InventoryMovementsListPage]
/// after lines are saved (covers push and pushReplacement entry paths).
abstract final class InventoryMovementsListRefreshSignal {
  static void Function({bool linesSaved, String? snackMessageKey})? _listener;

  static void register(
          void Function({bool linesSaved, String? snackMessageKey})? listener) =>
      _listener = listener;

  /// [snackMessageKey] is a locale key shown after refresh (e.g. [lines_saved]).
  static void notify({
    bool linesSaved = false,
    String? snackMessageKey,
  }) =>
      _listener?.call(linesSaved: linesSaved, snackMessageKey: snackMessageKey);
}
