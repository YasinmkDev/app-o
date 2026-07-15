// import  'package:flutter/foundation.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../models/employee.dart';
// part 'employee_state.dart';
// class EmployeeCubit extends Cubit<EmployeeState>{
//
//   EmployeeCubit():
//         super(EmployeeInitial());
//   Future<void> getEmployees(context)async{
//     try{
//       emit(EmployeeLoading());
//       final employees =  await _employeeRepository.fetchAllEmployeesFromHive();
//       if(employees.toList().isEmpty){
//         final apiResponse = await _employeeRepository.getEmployeesFromApi(context);
//         await _employeeRepository.saveEmployeesLocally(employees: apiResponse);
//         final localEmployees = await _employeeRepository.fetchAllEmployeesFromHive();
//         emit(EmployeeLoaded(response: localEmployees));
//       }else{
//         final employees = await _employeeRepository.fetchAllEmployeesFromHive();
//         emit(EmployeeLoaded(response: employees));
//       }
//     }catch(err){
//       emit(EmployeeError(error: err.toString()));
//     }
//   }
//
// }