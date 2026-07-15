import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectionState {
  final Map ? selectedBranch;
  final Map ? selectedStation;
  final Map ? selectedInventory;
  final Map ? selectedCashTray;

  SelectionState({
    this.selectedBranch,
    this.selectedStation,
    this.selectedInventory,
    this.selectedCashTray,
  });

  SelectionState copyWith({
    Map ? selectedBranch,
    Map ? selectedStation,
    Map ? selectedInventory,
    Map ? selectedCashTray,
  }) {
    return SelectionState(
      selectedBranch: selectedBranch ?? this.selectedBranch,
      selectedStation: selectedStation ?? this.selectedStation,
      selectedInventory: selectedInventory ?? this.selectedInventory,
      selectedCashTray: selectedCashTray ?? this.selectedCashTray,
    );
  }
}

class SelectionNotifier extends Notifier<SelectionState> {
  @override
  SelectionState build() {
    return SelectionState();
  }

  void selectBranch(Map ? branch) {
    state = SelectionState(
      selectedBranch: branch,
      selectedStation: state.selectedStation,
      selectedInventory: state.selectedInventory,
      selectedCashTray: state.selectedCashTray,
    );
  }

  void selectStation(Map ? station) {
    state = SelectionState(
      selectedBranch: state.selectedBranch,
      selectedStation: station,
      selectedInventory: state.selectedInventory,
      selectedCashTray: state.selectedCashTray,
    );
  }

  void selectInventory(Map? inventory) {
    state = SelectionState(
      selectedBranch: state.selectedBranch,
      selectedStation: state.selectedStation,
      selectedInventory: inventory,
      selectedCashTray: state.selectedCashTray,
    );
  }

  void selectCashTray(Map ? tray) {
    state = SelectionState(
      selectedBranch: state.selectedBranch,
      selectedStation: state.selectedStation,
      selectedInventory: state.selectedInventory,
      selectedCashTray: tray,
    );
  }

  void reset() {
    state = SelectionState();
  }
}

final selectionProvider =
NotifierProvider<SelectionNotifier, SelectionState>(SelectionNotifier.new);
