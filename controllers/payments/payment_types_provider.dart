import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/models/payment_type.dart';
import 'package:resturantpos/repositories/payments/payment_types_repository.dart';

/// Provider for payment types list with search functionality
final paymentTypesProvider =
    AsyncNotifierProvider<PaymentTypesNotifier, List<PaymentType>>(
  PaymentTypesNotifier.new,
);

/// Provider for tracking selected payment type
final selectedPaymentTypeProvider = StateProvider<PaymentType?>((ref) => null);

class PaymentTypesNotifier extends AsyncNotifier<List<PaymentType>> {
  String _search = '';
  List<PaymentType> _allPaymentTypes = [];

  /// Set search query and filter payment types
  void setSearch(String value) {
    _search = value;
    state = AsyncValue.data(_filterPaymentTypes());
  }

  /// Filter payment types based on search query
  List<PaymentType> _filterPaymentTypes() {
    if (_search.isEmpty) return _allPaymentTypes;
    return _allPaymentTypes.where((paymentType) {
      final name = paymentType.name.toLowerCase();
      final typeName = paymentType.paymentTypeEnum.label.toLowerCase();
      final searchLower = _search.toLowerCase();
      return name.contains(searchLower) || typeName.contains(searchLower);
    }).toList();
  }

  @override
  FutureOr<List<PaymentType>> build() async {
    final repo = ref.read(paymentTypesRepositoryProvider);
    final data = await repo.getPaymentTypes();
    _allPaymentTypes = data.map((e) => PaymentType.fromMap(e)).toList();
    // Sort by sort order
    _allPaymentTypes.sort((a, b) => a.sort.compareTo(b.sort));
    return _filterPaymentTypes();
  }

  /// Refresh payment types list
  Future<void> refreshData() async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(paymentTypesRepositoryProvider);
      final data = await repo.getPaymentTypes();
      _allPaymentTypes = data.map((e) => PaymentType.fromMap(e)).toList();
      _allPaymentTypes.sort((a, b) => a.sort.compareTo(b.sort));
      state = AsyncValue.data(_filterPaymentTypes());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Create new payment type
  Future<Map<String, dynamic>> createPaymentType(
      Map<String, dynamic> body) async {
    try {
      final repo = ref.read(paymentTypesRepositoryProvider);
      final result = await repo.createPaymentType(body);

      if (result['isSuccessful'] == true) {
        // Refresh the list after successful creation
        await refreshData();
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  /// Update existing payment type
  Future<Map<String, dynamic>> updatePaymentType(
      Map<String, dynamic> body) async {
    try {
      final repo = ref.read(paymentTypesRepositoryProvider);
      final result = await repo.updatePaymentType(body);

      if (result['isSuccessful'] == true) {
        // Refresh the list after successful update
        await refreshData();
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  /// Delete payment type
  Future<Map<String, dynamic>> deletePaymentType(String paymentTypeId) async {
    try {
      final repo = ref.read(paymentTypesRepositoryProvider);
      final result = await repo.deletePaymentType(paymentTypeId);

      if (result['isSuccessful'] == true) {
        // Refresh the list after successful deletion
        await refreshData();
      }
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  /// Toggle payment type active status
  Future<void> toggleActiveStatus(PaymentType paymentType) async {
    try {
      final repo = ref.read(paymentTypesRepositoryProvider);
      final result = await repo.toggleActiveStatus(
        paymentType.paymentTypeId,
        !paymentType.isActive,
      );

      if (result['isSuccessful'] == true) {
        // Optimistically update the local state
        final index = _allPaymentTypes
            .indexWhere((p) => p.paymentTypeId == paymentType.paymentTypeId);
        if (index != -1) {
          _allPaymentTypes[index] =
              paymentType.copyWith(isActive: !paymentType.isActive);
          state = AsyncValue.data(_filterPaymentTypes());
        }
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      // Refresh to revert optimistic update
      await refreshData();
    }
  }
}
