import 'package:flutter_riverpod/flutter_riverpod.dart';

class CashTrayState {
  final List<Map<String, dynamic>> currencyRow;
  final Map<String, dynamic>? selectedMoneyCount;
  final bool isLoading;
  final String? error;

  const CashTrayState({
    this.currencyRow = const [],
    this.selectedMoneyCount,
    this.isLoading = false,
    this.error,
  });

  CashTrayState copyWith({
    List<Map<String, dynamic>>? currencyRow,
    Map<String, dynamic>? selectedMoneyCount,
    bool? isLoading,
    String? error,
  }) {
    return CashTrayState(
      currencyRow: currencyRow ?? this.currencyRow,
      selectedMoneyCount: selectedMoneyCount ?? this.selectedMoneyCount,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class CashTrayNotifier extends Notifier<CashTrayState> {
  @override
  CashTrayState build() {
    return const CashTrayState();
  }

  void addRow(Map<String, dynamic> row) {
    state = state.copyWith(
      currencyRow: [...state.currencyRow, row],
    );
  }

  void removeRow(Map<String, dynamic> row) {
    state = state.copyWith(
      currencyRow: state.currencyRow.where((r) => r != row).toList(),
    );
  }

  void clearRows() {
    state = state.copyWith(currencyRow: []);
  }

  void updateRow(int index, int value) {
    final updatedRows = List<Map<String, dynamic>>.from(state.currencyRow);
    if (index < updatedRows.length) {
      final actualValue = (updatedRows[index]['actual_value'] as num?)?.toDouble() ?? 0.0;
      final total = actualValue * value;
      updatedRows[index] = {
        ...updatedRows[index],
        'count': value,
        'total': total,
      };
    }
    state = state.copyWith(currencyRow: updatedRows);
  }

  void setSelectedMoneyCount(Map<String, dynamic>? moneyCount) {
    state = state.copyWith(selectedMoneyCount: moneyCount);
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }
}

final cashTrayProvider = NotifierProvider<CashTrayNotifier, CashTrayState>(
  CashTrayNotifier.new,
);
