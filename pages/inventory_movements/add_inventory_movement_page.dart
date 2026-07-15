import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/inventory_movement_status.dart';
import '../../models/user.dart';
import '../../repositories/branch_inventory_movement_repository.dart';
import '../../repositories/branch_repository.dart';
import '../../services/log_service.dart';
import '../../utils.dart';
import '../../utils/inventory_movement_access.dart';
import 'branch_inventory_routes.dart';

class AddInventoryMovementPage extends StatefulWidget {
  const AddInventoryMovementPage({super.key});

  @override
  State<AddInventoryMovementPage> createState() =>
      _AddInventoryMovementPageState();
}

class _AddInventoryMovementPageState extends State<AddInventoryMovementPage> {
  final _repo = BranchInventoryMovementRepository();
  final _branchRepo = BranchRepository();
  final _description = TextEditingController();
  final _comments = TextEditingController();

  List<Map<String, dynamic>> _branches = [];
  String? _sourceBranchId;
  String? _destBranchId;
  bool _loadingBranches = true;
  bool _saving = false;

  User? get _user =>
      Provider.of<GlobalData>(context, listen: false).signedUser;

  String _branchSubtitleForId(String id) {
    for (final b in _branches) {
      if ((b['branchId'] ?? b['branch_id'])?.toString() == id) {
        return _branchName(b);
      }
    }
    return id;
  }

  String _branchName(Map<String, dynamic> b) {
    final n = (b['branchName'] ?? b['name'] ?? b['branch_name'] ?? '')
        .toString()
        .trim();
    final id = (b['branchId'] ?? b['branch_id'])?.toString() ?? '';
    return n.isNotEmpty ? n : id;
  }

  @override
  void initState() {
    super.initState();
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    setState(() => _loadingBranches = true);
    try {
      final raw = await _branchRepo.getAllBranches();
      if (!mounted) return;
      final list = <Map<String, dynamic>>[];
      if (raw is List) {
        for (final e in raw) {
          if (e is Map) list.add(Map<String, dynamic>.from(e));
        }
      }
      final my = InventoryMovementActions.myBranchId();
      setState(() {
        _branches = list;
        _sourceBranchId = InventoryMovementActions.isInventoryManager(_user)
            ? (my.isNotEmpty
                ? my
                : (list.isEmpty
                    ? null
                    : (list.first['branchId'] ?? list.first['branch_id'])
                        ?.toString()))
            : my;
        _destBranchId = null;
      });
    } catch (e) {
      await LogService()
          .log('ERROR', 'IM load branches', stackTrace: e.toString());
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _loadingBranches = false);
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _comments.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final src = _sourceBranchId?.trim() ?? '';
    final dst = _destBranchId?.trim() ?? '';
    if (src.isEmpty || dst.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'select_source_and_destination'));
      return;
    }
    if (src == dst) {
      showErrorSnackBar(
          context, Locales.string(context, 'source_and_dest_must_differ'));
      return;
    }
    final companyId =
        (signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId)
            .toString();
    final emp = signedUser?.employeeId ?? nullId;
    final uid = signedUser?.userId ?? nullId;
    final now = DateTime.now();
    final branchDoc =
        (signedBranch?['branchId'] ?? branchId).toString().trim().isNotEmpty
            ? (signedBranch?['branchId'] ?? branchId).toString()
            : src;

    setState(() => _saving = true);
    try {
      final id = const Uuid().v4();
      final payload = <String, dynamic>{
        'inventoryMovementId': id,
        'inventoryMovementNo': 0,
        'inventoryMovementBranchNo': 0,
        'orderStatusId': InventoryMovementStatus.opened,
        'description': _description.text.trim(),
        'employeeId': emp,
        'comments': _comments.text.trim(),
        'requestedDate': Utils.formatDateTimeToISO8601(now),
        'sourceBranchId': src,
        'destinationBranchId': dst,
        'driverName': '',
        'driverId': nullId,
        'sourceInventory': nullId,
        'destinationInventory': nullId,
        'totalRequested': 0,
        'totalAccepted': 0,
        'totalSent': 0,
        'totalInWarehouse': 0,
        'extendedPrice': 0,
        'tax': 0,
        'acceptedDate': Utils.formatDateTimeToISO8601(now),
        'shipmentDate': Utils.formatDateTimeToISO8601(now),
        'inWarehouseDate': Utils.formatDateTimeToISO8601(now),
        'requestedByUserId': uid,
        'acceptedByUserId': nullId,
        'movedByUserId': nullId,
        'moveOutByUserId': nullId,
        'returnOrder': false,
        'inventoryChange': 0,
        'updateInventory': true,
        'branchId': branchDoc,
        'companyId': companyId,
        'b1Name': '',
        'b2Name': '',
        'firstName': '',
        'surname': '',
        'customFields': <String, dynamic>{},
        'refBranchIds': <String>[],
        'refBranches': '',
      };

      final res = await _repo.create(payload);
      if (!mounted) return;
      if (res['isSuccessful'] == true) {
        Map<String, dynamic> mov = payload;
        final data = res['data'];
        if (data is Map) {
          mov = Map<String, dynamic>.from(data);
        }
        await BranchInventoryRoutes.pushReplacementTransferLines(
          context,
          mov,
        );
      } else {
        showErrorSnackBar(
            context, res['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      await LogService().log('ERROR', 'IM create', stackTrace: e.toString());
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final manager = InventoryMovementActions.isInventoryManager(_user);
    final my = InventoryMovementActions.myBranchId();

    return Scaffold(
      appBar: AppBar(title: const LocaleText('add_inventory_movement')),
      body: _saving
          ? const Center(child: CupertinoActivityIndicator())
          : _loadingBranches
              ? const Center(child: CupertinoActivityIndicator())
              : ListView(
                  padding: EdgeInsets.all(kPaddingMedium),
                  children: [
                    Text(
                      Locales.string(context, 'inv_movement_header_section'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (manager)
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText:
                              Locales.string(context, 'source_branch'),
                          border: const OutlineInputBorder(),
                        ),
                        initialValue: _sourceBranchId != null &&
                                _branches.any((b) =>
                                    (b['branchId'] ?? b['branch_id'])
                                        ?.toString() ==
                                    _sourceBranchId)
                            ? _sourceBranchId
                            : null,
                        items: _branches
                            .map(
                              (b) => DropdownMenuItem<String>(
                                value: (b['branchId'] ?? b['branch_id'])
                                    ?.toString(),
                                child: Text(_branchName(b)),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _sourceBranchId = v),
                      )
                    else
                      ListTile(
                        title: Text(Locales.string(context, 'source_branch')),
                        subtitle: Text(_branchSubtitleForId(my)),
                      ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText:
                            Locales.string(context, 'destination_branch'),
                        border: const OutlineInputBorder(),
                      ),
                      initialValue: _destBranchId,
                      items: _branches
                          .where((b) {
                            final id = (b['branchId'] ?? b['branch_id'])
                                ?.toString();
                            return id != null && id != _sourceBranchId;
                          })
                          .map(
                            (b) => DropdownMenuItem<String>(
                              value: (b['branchId'] ?? b['branch_id'])
                                  ?.toString(),
                              child: Text(_branchName(b)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _destBranchId = v),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _description,
                      decoration: InputDecoration(
                        labelText: Locales.string(context, 'description'),
                        border: const OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _comments,
                      decoration: InputDecoration(
                        labelText: Locales.string(context, 'comments'),
                        border: const OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _submit,
                      child: const LocaleText('save'),
                    ),
                  ],
                ),
    );
  }
}
