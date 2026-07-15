// import 'package:bloc/bloc.dart';
// import 'package:flutter/foundation.dart';
// import '../../models/branch.dart';
// import '../../repositories/branch_repository.dart';
// part 'branch_state.dart';
//
//
// class BranchesCubit extends Cubit<BranchesState> {
//   BranchesCubit({required BranchRepository branchesRepository})
//       : _branchesRepository = branchesRepository,
//         super(BranchesInitial());
//
//   final BranchRepository _branchesRepository;
//
//   Future<void> getBranches(context) async {
//     try {
//       emit(BranchesLoading());
//       final branches = await _branchesRepository.fetchAllBranchesFromHive();
//       if (branches.toList().isEmpty) {
//         final serverResponse = await _branchesRepository.getBranchesFromApi(context);
//         await _branchesRepository.saveBranchesLocally(branches: serverResponse);
//         final localBranches = await _branchesRepository.fetchAllBranchesFromHive();
//         emit(BranchesLoaded(response: localBranches));
//       } else {
//         final localBranches = await _branchesRepository.fetchAllBranchesFromHive();
//         emit(BranchesLoaded(response: localBranches));
//       }
//     } catch (e) {
//       emit(BranchesError(error: e.toString()));
//     }
//   }
// }