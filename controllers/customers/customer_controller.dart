// =============== Controller & State ===============
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../global/global_vars.dart';
import '../../models/customer.dart';
import '../../repositories/customer_repository.dart';

@immutable
class AddCustomerState {
  const AddCustomerState({
    this.isSaving = false,
    this.isMoreOpen = false,
    this.gender = 1, // 1 male, 0 female (to match your existing usage)
    this.isCompany = false,
    this.photo,
    this.error,
    this.isEditMode = false,
    this.customerId,
  });

  final bool isSaving;
  final bool isMoreOpen;
  final int gender; // 1 male, 0 female
  final bool isCompany;
  final Uint8List? photo;
  final String? error;
  final bool isEditMode;
  final String? customerId;

  AddCustomerState copyWith({
    bool? isSaving,
    bool? isMoreOpen,
    int? gender,
    bool? isCompany,
    Uint8List? photo,
    String? error,
    bool? isEditMode,
    String? customerId,
  }) =>
      AddCustomerState(
        isSaving: isSaving ?? this.isSaving,
        isMoreOpen: isMoreOpen ?? this.isMoreOpen,
        gender: gender ?? this.gender,
        isCompany: isCompany ?? this.isCompany,
        photo: photo ?? this.photo,
        error: error,
        isEditMode: isEditMode ?? this.isEditMode,
        customerId: customerId ?? this.customerId,
      );
}

class AddCustomerController extends Notifier<AddCustomerState> {
  @override
  AddCustomerState build() => const AddCustomerState();

  void toggleMore() => state = state.copyWith(isMoreOpen: !state.isMoreOpen);
  void setGender(int g) => state = state.copyWith(gender: g);
  void setCompany(bool v) => state = state.copyWith(isCompany: v);
  void setPhoto(Uint8List? data) => state = state.copyWith(photo: data);

  void initializeEditMode(Map<String, dynamic> customer) {
    state = state.copyWith(
      isEditMode: true,
      customerId: customer['customerId'],
      gender: customer['gender'] ?? 1,
      isCompany: customer['isCompany'] ?? false,
      photo: customer['photo'] != null && customer['photo'].isNotEmpty
          ? base64Decode(customer['photo'])
          : null,
    );
  }

  void resetToAddMode() {
    state = state.copyWith(
      isEditMode: false,
      customerId: null,
      gender: 1,
      isCompany: false,
      photo: null,
      error: null,
    );
  }

  String _getCurrentTimestamp() {
    return DateTime.now().toIso8601String();
  }

  String _getEmployeeId() {
    return signedUser?.employeeId ?? "00000000-0000-0000-0000-000000000000";
  }

  String _getBranchId() {
    return branchId.isNotEmpty
        ? branchId
        : "00000000-0000-0000-0000-000000000000";
  }

  String _getCompanyId() {
    return signedBranch?["companyId"] ?? "00000000-0000-0000-0000-000000000000";
  }

  Future<Map<String, dynamic>?> submit({
    required BuildContext context,
    required String firstName,
    required String surname,
    required String email,
    String? mobile,
    String? homePhone,
    String? address,
    DateTime? birthday,
  }) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final repo = CustomerRepository();
      Map<String, dynamic>? result;

      if (state.isEditMode) {
        // Update existing customer
        final customer = Customer(
          customerId: state.customerId!,
          firstname: firstName,
          surname: surname,
          email: email,
          contactMobilePhone: mobile ?? '',
          contactHomePhone: homePhone ?? '',
          address: address ?? '',
          birthDay: birthday != null ? birthday.toIso8601String() : '',
          gender: state.gender,
          isCompany: state.isCompany,
          isActive: true,
          photo: state.photo != null ? base64Encode(state.photo!) : '',
          username: '',
          // Audit properties for update
          updatedBy: _getEmployeeId(),
          updatedBranchId: _getBranchId(),

          updatedOn: _getCurrentTimestamp(),
        );
        final response = await repo.updateCustomer(customer);
        if (response is Map<String, dynamic>) {
          result = response;
          // If successful and data exists, update in global customers list
          if (result['isSuccessful'] == true && result['data'] != null) {
            final customerData = result['data'];
            if (customerData is Map<String, dynamic>) {
              final customerId = customerData['customerId'] ?? state.customerId;
              final existingIndex = customers.indexWhere(
                (c) => (c is Map && c['customerId'] == customerId),
              );
              if (existingIndex >= 0) {
                customers[existingIndex] = customerData;
              } else {
                customers.add(customerData);
              }
            }
          }
        } else {
        result = <String, dynamic>{
            'isSuccessful': false,
          'data': null,
            'statusCode': null,
        };
        }
      } else {
        // Create new customer
        final uuid = const Uuid().v4();
        final currentTimestamp = _getCurrentTimestamp();
        final employeeId = _getEmployeeId();
        final branchIdValue = _getBranchId();
        final companyId = _getCompanyId();

        final body = <String, dynamic>{
          'customerId': uuid,
          'employeeId': employeeId,
          'companyId': companyId,
          'branchId': branchIdValue,
          'customerType': "00000000-0000-0000-0000-000000000000",
          'birthDay': birthday != null ? birthday.toIso8601String() : null,
          'customerNo': null,
          'title': null,
          'bankName': null,
          'bankAccount': null,
          'firstName': firstName,
          'surname': surname,
          'address': address?.isEmpty ?? true ? null : address,
          'stateAddress': null,
          'cityAddress': null,
          'isCompany': state.isCompany,
          'isActive': true,
          'postalCodeAddress': null,
          'email': email.isEmpty ? null : email,
          'profession': null,
          'contactHomePhone': homePhone?.isEmpty ?? true ? null : homePhone,
          'contactOfficePhone': null,
          'contactMobilePhone': mobile?.isEmpty ?? true ? null : mobile,
          'contactFaxPhone': null,
          'remark': null,
          'homeAddress': null,
          'nationality': null,
          'gender': state.gender, // 1 male, 0 female
          'photo': state.photo != null ? base64Encode(state.photo!) : null,
          'username': null,
          'password': null,
          'createdBy': employeeId,
          'createdBranchId': branchIdValue,
          'createdCompanyId': companyId,
          'createdOn': currentTimestamp,
          'updatedBy': employeeId,
          'updatedBranchId': branchIdValue,
          'updatedOn': currentTimestamp,
          'customFields': {},
        };
        final response = await repo.addCustomer(body);
        if (response is Map<String, dynamic>) {
          result = response;
          // If successful and data exists, add to global customers list
          if (result['isSuccessful'] == true && result['data'] != null) {
            final customerData = result['data'];
            if (customerData is Map<String, dynamic>) {
              final customerId = customerData['customerId'] ?? uuid;
              final existingIndex = customers.indexWhere(
                (c) => (c is Map && c['customerId'] == customerId),
              );
              if (existingIndex >= 0) {
                customers[existingIndex] = customerData;
              } else {
                customers.add(customerData);
              }
            }
          }
        } else {
          result = <String, dynamic>{
            'isSuccessful': false,
            'data': null,
            'statusCode': null,
          };
        }
      }

      return result;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return <String, dynamic>{
        'isSuccessful': false,
        'data': null,
        'statusCode': null,
        'message': e.toString(),
      };
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }
}

final addCustomerControllerProvider =
    NotifierProvider<AddCustomerController, AddCustomerState>(
  AddCustomerController.new,
);
