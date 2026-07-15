import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../controllers/combos/combo_groups_provider.dart';
import '../../pages/management/combo management/add_combo_list_group.dart';

/// Label shown in UI: [stepName] when set, otherwise [code].
String comboGroupDisplayLabel(Map<dynamic, dynamic> item) {
  final step = item['stepName'] ?? item['StepName'];
  final s = step?.toString().trim() ?? '';
  if (s.isNotEmpty) return s;
  final code = item['code'] ?? item['Code'];
  return code?.toString().trim() ?? '';
}

int _comboGroupGridCrossAxisCount(double width) {
  if (width >= 720) return 4;
  if (width >= 480) return 3;
  return 2;
}

Future<void> showComboGroupDialog(BuildContext context, String comboId) async {
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: kBlackColor.withValues(alpha: 0.54),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (ctx, anim1, anim2) {
      return _ComboGroupDialogContent(comboId: comboId);
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
    useRootNavigator: true,
  );
}

class _ComboGroupDialogContent extends ConsumerWidget {
  const _ComboGroupDialogContent({required this.comboId});

  final String comboId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final maxW = math.min(640.0, getWidth(context) * 0.92);
    final maxH = math.min(520.0, getHeight(context) * 0.78);

    return Center(
      child: Material(
        color: kTransparentColor,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(math.max(16.0, appSurfaceRadiusValue + 10)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: maxW,
              height: maxH,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(math.max(16.0, appSurfaceRadiusValue + 10)),
                color: dark
                    ? scheme.surface.withValues(alpha: 0.88)
                    : scheme.surface.withValues(alpha: 0.94),
                border: Border.all(
                  color: kPrimaryColor.withValues(alpha: dark ? 0.35 : 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryColor.withValues(alpha: 0.12),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [kPrimaryColor, kBlueAccentColor],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: LocaleText(
                                  'combo_groups',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.error,
                            padding: EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: LocaleText('Cancel'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final groups = ref.watch(mixMatchGroupProvider);
                          final selectedId = ref.watch(selectedGroupIdProvider);
                          return groups.when(
                            data: (list) {
                              final comboGroups = list
                                  .where((e) => e['mixMatchId']?.toString() == comboId)
                                  .toList();
                              if (comboGroups.isEmpty) {
                                return Center(
                                  child: Text(
                                    Locales.string(context, 'combo_groups_empty'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: scheme.onSurface.withValues(alpha: 0.6),
                                      fontSize: 15,
                                    ),
                                  ),
                                );
                              }
                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  final cross = _comboGroupGridCrossAxisCount(
                                    constraints.maxWidth,
                                  );
                                  return GridView.builder(
                                    padding: EdgeInsets.only(bottom: 8),
                                    itemCount: comboGroups.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cross,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 1.35,
                                    ),
                                    itemBuilder: (context, index) {
                                      final raw = comboGroups[index];
                                      final item = Map<dynamic, dynamic>.from(
                                        raw as Map,
                                      );
                                      final isSelected =
                                          selectedId == item['id']?.toString();
                                      final label = comboGroupDisplayLabel(item);
                                      return TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0, end: 1),
                                        duration: Duration(
                                          milliseconds: 280 + (index % 5) * 45,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, t, child) {
                                          return Opacity(
                                            opacity: t,
                                            child: Transform.translate(
                                              offset: Offset(0, 10 * (1 - t)),
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: _ComboGroupCard(
                                          label: label,
                                          isSelected: isSelected,
                                          onTap: () async {
                                            ref
                                                .read(selectedGroupIdProvider
                                                    .notifier)
                                                .state = item['id']?.toString();
                                            await Navigator.push(
                                              context,
                                              CupertinoPageRoute(
                                                builder: (_) =>
                                                    AddComboListGroupPage(
                                                  comboId: comboId,
                                                  groupId: item['id']?.toString() ?? '',
                                                ),
                                              ),
                                            );
                                            if (context.mounted) {
                                              ref
                                                  .read(mixMatchGroupProvider
                                                      .notifier)
                                                  .refreshData();
                                            }
                                          },
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                            loading: () => Center(
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: kPrimaryColor,
                                ),
                              ),
                            ),
                            error: (e, _) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Padding(
                                      padding: EdgeInsets.only(right: 8),
                                      child: Text(
                                        '${Locales.string(context, 'error')}: $e',
                                        style: TextStyle(
                                          color: scheme.error,
                                          fontSize: 14,
                                        ),
                                        softWrap: true,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                    width: 100,
                                    height: 40,
                                    child: CustomButton(
                                      padding: 2,
                                      onTap: () {
                                        ref
                                            .read(mixMatchGroupProvider.notifier)
                                            .refreshData();
                                      },
                                      widget: Center(
                                        child: LocaleText(
                                          'retry',
                                          style: textSmallWhiteStyle,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      padding: 6,
                      onTap: () => Navigator.of(context).pop(),
                      widget: Center(
                        child: LocaleText(
                          'ok',
                          style: textNormalWhiteStyle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ComboGroupCard extends StatelessWidget {
  const _ComboGroupCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final r = BorderRadius.circular(14);

    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: r,
        splashColor: kPrimaryColor.withValues(alpha: 0.2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [kPrimaryColor, kBlueAccentColor],
                  )
                : null,
            color: isSelected
                ? null
                : (dark
                    ? kWhiteColor.withValues(alpha: 0.06)
                    : scheme.surface.withValues(alpha: 0.72)),
            border: Border.all(
              color: isSelected
                  ? kTransparentColor
                  : kPrimaryColor.withValues(alpha: 0.22),
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: kPrimaryColor.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: kBlackColor.withValues(alpha: dark ? 0.2 : 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                height: 1.25,
                color: isSelected
                    ? kWhiteColor
                    : scheme.onSurface.withValues(alpha: 0.92),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
