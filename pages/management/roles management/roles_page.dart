import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/controllers/roles/roles_provider.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/pages/management/roles%20management/add_role.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../../constants.dart';
import '../../../widgets/simple_cupertino_dialog.dart';

final selectedRoleProvider = StateProvider<Map?>((ref) => null);

class RolesPage extends ConsumerWidget {
  const RolesPage({super.key});

  InputDecoration _searchDecoration(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cs = theme.colorScheme;

    final border = OutlineInputBorder(
      borderRadius: appSurfaceRadius,
      borderSide: BorderSide(
        color: isDark ? kWhiteColor.withValues(alpha: 0.12) : kBlackColor.withValues(alpha: 0.12),
        width: 1.2,
      ),
    );

    return InputDecoration(
      hintText: Locales.string(context, 'search'),
      prefixIcon: Icon(Icons.search, color: theme.hintColor),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: cs.primary.withValues(alpha: 0.7), width: 1.4),
      ),
      filled: true,
      fillColor: isDark
          ? theme.colorScheme.surface.withValues(alpha: 0.6)
          : theme.colorScheme.surface,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rolesAsync = ref.watch(rolesProvider);
    final rolesNotifier = ref.read(rolesProvider.notifier);
    final selectedRole = ref.watch(selectedRoleProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const AddOrEditRolePage()),
          );
          // Always refresh when coming back
          rolesNotifier.refreshData();
        },
        child: const Icon(Icons.add, color: kWhiteColor),
      ),
      appBar: AppBar(
        title: const LocaleText("roles"),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            ref.read(selectedRoleProvider.notifier).state = null;
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back_ios,
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await rolesNotifier.refreshData();
            },
            icon: rolesAsync.when(
              data: (_) => Icon(Icons.refresh,
                  color: theme.colorScheme.onSurface),
              loading: () => const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: kPrimaryColor, strokeWidth: 2),
              ),
              error: (_, __) => Icon(Icons.refresh,
                  color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: TextField(
              decoration: _searchDecoration(context),
              onChanged: rolesNotifier.setSearch,
            ),
          ),

          // Roles List
          Expanded(
            child: rolesAsync.when(
              data: (roles) {
                if (roles.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.work_outline,
                            size: 64, color: theme.hintColor),
                        const SizedBox(height: 16),
                        const LocaleText("no_roles_found"),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                  itemCount: roles.length,
                  itemBuilder: (context, index) {
                    final role = roles[index];
                    final isSelected = selectedRole != null &&
                        selectedRole['id'] == role['id'];

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      elevation: isSelected ? 8 : 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: appSurfaceRadius,
                        side: isSelected
                            ? BorderSide(color: kPrimaryColor, width: 2)
                            : BorderSide.none,
                      ),
                      child: InkWell(
                        onTap: () {
                          ref.read(selectedRoleProvider.notifier).state = role;
                        },
                        borderRadius: appSurfaceRadius,
                        child: Padding(
                          padding: EdgeInsets.all(kPaddingMedium),
                          child: Row(
                            children: [
                              // Role Icon
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: kPrimaryColor.withValues(alpha: 0.1),
                                  borderRadius: appSurfaceRadius,
                                ),
                                child: Icon(
                                  Icons.work_outline,
                                  color: kPrimaryColor,
                                  size: 24,
                                ),
                              ),

                              const SizedBox(width: 16),

                              // Role Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      role['roleName'] ??
                                          Locales.string(
                                              context, 'unknown_role'),
                                      style: textLargeStyle.copyWith(color: kWhiteColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      role['roleDescription'] ??
                                          Locales.string(
                                              context, 'no_description'),
                                      style: textNormalStyle.copyWith(
                                        color: theme.hintColor,
                                        fontSize: 14,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              // Action Menu
                              PopupMenuButton<String>(
                                onSelected: (value) async {
                                  switch (value) {
                                    case 'edit':
                                      await Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                          builder: (_) =>
                                              AddOrEditRolePage(role: role),
                                        ),
                                      );
                                      rolesNotifier.refreshData();
                                      break;
                                    case 'delete':
                                      _showDeleteDialog(
                                          context, role, rolesNotifier, ref);
                                      break;
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        const Icon(Icons.edit,
                                            color: kBlueColor),
                                        const SizedBox(width: 8),
                                        Text(Locales.string(context, 'edit')),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        const Icon(Icons.delete,
                                            color: kRedColor),
                                        const SizedBox(width: 8),
                                        Text(
                                            Locales.string(context, 'delete')),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: kRedColor),
                    const SizedBox(height: 16),
                    Text('${Locales.string(context, 'error')}: $err',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    CustomButton(
                      onTap: () => rolesNotifier.refreshData(),
                      widget:
                          LocaleText("retry", style: textNormalWhiteStyle),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Map<String, dynamic> role,
      RolesNotifier rolesNotifier, WidgetRef ref) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => SimpleCupertinoDialog(
        contentText: '',
        alertText: Locales.string(context, 'do_you_want_to_delete_this_role'),
        yesPressed: () async {
          showLoadingProgress(context);
          await rolesNotifier.deleteRole(role['id']);
          ref.read(selectedRoleProvider.notifier).state = null;
          Navigator.pop(context);
          Navigator.pop(context);
        },
        noPressed: () => Navigator.pop(context),
      ),
    );
  }
}
