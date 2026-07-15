import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/user.dart';
import '../../../services/api_services.dart';
import '../../../services/hive_services.dart';
import '../../../widgets/number_keyboard.dart';

class DineInPinLoginDialog extends StatefulWidget {
  const DineInPinLoginDialog({super.key});

  @override
  State<DineInPinLoginDialog> createState() => _DineInPinLoginDialogState();
}

class _DineInPinLoginDialogState extends State<DineInPinLoginDialog> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pinController.addListener(_onPinChanged);
  }

  @override
  void dispose() {
    _pinController.removeListener(_onPinChanged);
    _pinController.dispose();
    super.dispose();
  }

  void _onPinChanged() {
    if (mounted) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  Future<void> _onSubmit() async {
    final pin = _pinController.text.trim();
    if (pin.isEmpty) {
      setState(() {
        _errorMessage = "Please enter your PIN";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Get the branch ID
      final signedBranch =
          Provider.of<GlobalData>(context, listen: false).branch["branchId"];

      // 2. Fetch local active posUsers exactly like ChangeUserScreen does
      final posUsers = [];
      for (final user in users) {
        if (user is! Map) continue;
        final userMap = Map<dynamic, dynamic>.from(user);
        if (!mapIndicatesActive(userMap)) continue;
        final branchesCsv = userMap["branches"]?.toString();
        if (branchesCsv != null &&
            branchesCsv.split(",").contains(signedBranch)) {
          final emp = employees.firstWhereOrNull(
            (e) => e["employeeId"] == userMap["employeeId"],
          );
          if (emp != null &&
              emp is Map &&
              !mapIndicatesActive(Map<dynamic, dynamic>.from(emp))) {
            continue;
          }
          final u = Map<String, dynamic>.from(userMap);
          u["employee_obj"] = emp;
          posUsers.add(u);
        }
      }

      // 3. Search posUsers for the user whose posPassword matches the PIN
      final matchedUsers = posUsers.where((u) {
        final password = u["posPassword"]?.toString().trim();
        return password == pin;
      }).toList();

      if (matchedUsers.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Incorrect PIN";
          _pinController.clear();
        });
        return;
      }

      // If matches more than one user, fall back to full user picker
      if (matchedUsers.length > 1) {
        Navigator.pop(context, 'fallback');
        return;
      }

      final matchedUserMap = matchedUsers.first;
      final matchedUser = User.fromMap(matchedUserMap);

      // 4. Authenticate the matched user with the API
      final isSuccessful = await loginUser(matchedUser.username!, pin).catchError((error) {
        debugPrint("DineInPinLogin API error: $error");
        return false;
      });

      if (!isSuccessful) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Incorrect PIN";
          _pinController.clear();
        });
        return;
      }

      // 5. Sign the user in
      HiveService service = HiveService();
      Provider.of<GlobalData>(context, listen: false).setSignedUser(matchedUser);
      await service.updateSignedUserId(matchedUser.userId!);

      if (mounted) {
        await applyUserLanguage(context, matchedUser);
      }

      // Show success message / user name
      if (mounted) {
        final displayName = matchedUserMap["firstName"] ?? matchedUserMap["username"] ?? matchedUser.username ?? "";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Logged in as $displayName"),
            backgroundColor: Theme.of(context).colorScheme.primary,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true);
      }

    } catch (e) {
      debugPrint("DineInPinLogin error: $e");
      setState(() {
        _isLoading = false;
        _errorMessage = "Error: $e";
        _pinController.clear();
      });
    }
  }

  Widget _buildPinDots(ColorScheme cs) {
    final len = _pinController.text.length;
    final total = len > 4 ? len : 4;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final filled = i < len;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: filled ? 11 : 9,
          height: filled ? 11 : 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? cs.primary : cs.outlineVariant,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LocaleText(
                    "Enter PIN",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(child: _buildPinDots(cs)),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              NumberKeyboard(
                height: 280,
                maxLength: 4,
                textEditingController: _pinController,
                isLogin: true,
                isLoading: _isLoading,
                actionLabel: 'Enter',
                onLoginTapped: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
