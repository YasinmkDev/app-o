import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/controllers/payments/payment_types_provider.dart';
import 'package:resturantpos/models/payment_type.dart';
import 'package:resturantpos/pages/management/payment%20management/add_or_edit_payment_type.dart';
import 'package:resturantpos/widgets/simple_cupertino_dialog.dart';

class PaymentTypesPage extends ConsumerWidget {
  const PaymentTypesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentTypesAsync = ref.watch(paymentTypesProvider);
    final paymentTypesNotifier = ref.read(paymentTypesProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          ref.read(selectedPaymentTypeProvider.notifier).state = null;
          await Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => const AddOrEditPaymentTypePage(),
            ),
          );
          paymentTypesNotifier.refreshData();
        },
        backgroundColor: kPrimaryColor,
        child: const Icon(Icons.add, color: kWhiteColor),
      ),
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: kTransparentColor,
        title: const LocaleText(
          'payment_types',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            ref.read(selectedPaymentTypeProvider.notifier).state = null;
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: scheme.onSurface),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await paymentTypesNotifier.refreshData();
            },
            icon: paymentTypesAsync.when(
              data: (_) => Icon(Icons.refresh, color: scheme.onSurface),
              loading: () => SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: scheme.primary,
                  strokeWidth: 2,
                ),
              ),
              error: (_, __) => Icon(Icons.refresh, color: scheme.onSurface),
            ),
          ),
        ],
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: Locales.string(context, 'search'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
                filled: true,
                fillColor: isDark
                    ? scheme.surfaceContainerHighest
                    : kGreyColor.withValues(alpha: 0.1),
              ),
              onChanged: paymentTypesNotifier.setSearch,
            ),
          ),
          Expanded(
            child: paymentTypesAsync.when(
              data: (paymentTypes) {
                if (paymentTypes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payment, size: 64, color: scheme.outline),
                        const SizedBox(height: 16),
                        LocaleText(
                          'no_payment_types_found',
                          style: TextStyle(
                            fontSize: 16,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => paymentTypesNotifier.refreshData(),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final cols = w >= 1200
                          ? 3
                          : w >= 800
                              ? 2
                              : 1;

                      if (cols == 1) {
                        return ListView.builder(
                          padding: EdgeInsets.fromLTRB(16, 8, 16, 88),
                          itemCount: paymentTypes.length,
                          itemBuilder: (context, index) {
                            final paymentType = paymentTypes[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12),
                              child: _PaymentTypeCard(
                                paymentType: paymentType,
                                onTap: () => _openEdit(
                                  context,
                                  ref,
                                  paymentType,
                                  paymentTypesNotifier,
                                ),
                                onDelete: () => _confirmDelete(
                                  context,
                                  ref,
                                  paymentType,
                                  paymentTypesNotifier,
                                ),
                                onToggleActive: () {
                                  paymentTypesNotifier
                                      .toggleActiveStatus(paymentType);
                                },
                              ),
                            );
                          },
                        );
                      }

                      final ratio = cols == 3 ? 1.35 : 1.45;
                      return GridView.builder(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 88),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: ratio,
                        ),
                        itemCount: paymentTypes.length,
                        itemBuilder: (context, index) {
                          final paymentType = paymentTypes[index];
                          return _PaymentTypeCard(
                            paymentType: paymentType,
                            compact: true,
                            onTap: () => _openEdit(
                              context,
                              ref,
                              paymentType,
                              paymentTypesNotifier,
                            ),
                            onDelete: () => _confirmDelete(
                              context,
                              ref,
                              paymentType,
                              paymentTypesNotifier,
                            ),
                            onToggleActive: () {
                              paymentTypesNotifier
                                  .toggleActiveStatus(paymentType);
                            },
                          );
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => Center(
                child: CircularProgressIndicator(color: scheme.primary),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 64, color: scheme.error),
                      const SizedBox(height: 16),
                      LocaleText(
                        'error_loading_payment_types',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => paymentTypesNotifier.refreshData(),
                        icon: const Icon(Icons.refresh),
                        label: LocaleText('retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _openEdit(
    BuildContext context,
    WidgetRef ref,
    PaymentType paymentType,
    PaymentTypesNotifier notifier,
  ) async {
    ref.read(selectedPaymentTypeProvider.notifier).state = paymentType;
    await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => const AddOrEditPaymentTypePage(isEdit: true),
      ),
    );
    notifier.refreshData();
  }

  static Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PaymentType paymentType,
    PaymentTypesNotifier notifier,
  ) async {
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => SimpleCupertinoDialog(
        alertText: 'delete_payment_type',
        contentText: 'confirm_delete_payment_type',
        noText: 'cancel',
        yesPressed: () => Navigator.pop(context, true),
        noPressed: () => Navigator.pop(context, false),
      ),
    );

    if (confirm == true && context.mounted) {
      final result =
          await notifier.deletePaymentType(paymentType.paymentTypeId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['isSuccessful'] == true
                  ? Locales.string(
                      context, 'payment_type_deleted_successfully')
                  : result['message']?.toString() ??
                      Locales.string(context, 'failed_to_delete_payment_type'),
            ),
            backgroundColor:
                result['isSuccessful'] == true ? kGreenColor : kRedColor,
          ),
        );
      }
    }
  }
}

class _PaymentTypeCard extends StatelessWidget {
  final PaymentType paymentType;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;
  final bool compact;

  const _PaymentTypeCard({
    required this.paymentType,
    required this.onTap,
    required this.onDelete,
    required this.onToggleActive,
    this.compact = false,
  });

  IconData _getPaymentIcon() {
    switch (paymentType.paymentTypeEnum) {
      case PaymentTypeEnum.cash:
        return Icons.money;
      case PaymentTypeEnum.creditCard:
        return Icons.credit_card;
      case PaymentTypeEnum.debitCard:
        return Icons.credit_card;
      case PaymentTypeEnum.check:
        return Icons.receipt;
      case PaymentTypeEnum.giftCards:
        return Icons.card_giftcard;
      case PaymentTypeEnum.onlinePayment:
        return Icons.smartphone;
      case PaymentTypeEnum.account:
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

  Color _getPaymentColor() {
    switch (paymentType.paymentTypeEnum) {
      case PaymentTypeEnum.cash:
        return kGreenColor;
      case PaymentTypeEnum.creditCard:
        return kBlueColor;
      case PaymentTypeEnum.debitCard:
        return kPrimaryColor;
      case PaymentTypeEnum.check:
        return kOrangeColor;
      case PaymentTypeEnum.giftCards:
        return kPrimaryColor;
      case PaymentTypeEnum.onlinePayment:
        return kBlueAccentColor;
      default:
        return kGreyColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = _getPaymentColor();

    if (compact) {
      return Card(
        elevation: 1,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: appSurfaceRadius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: appSurfaceRadius,
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(kPaddingSmall),
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.12),
                        borderRadius: appSurfaceRadius,
                      ),
                      child: Icon(_getPaymentIcon(), color: c, size: 22),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: scheme.onSurface),
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            onTap();
                            break;
                          case 'toggle':
                            onToggleActive();
                            break;
                          case 'delete':
                            onDelete();
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              const Icon(Icons.edit, size: 20),
                              const SizedBox(width: 12),
                              const LocaleText('edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'toggle',
                          child: Row(
                            children: [
                              Icon(
                                paymentType.isActive
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              LocaleText(
                                paymentType.isActive
                                    ? 'deactivate_payment_type'
                                    : 'activate_payment_type',
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: scheme.error),
                              const SizedBox(width: 12),
                              LocaleText(
                                'delete',
                                style: TextStyle(color: scheme.error),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  paymentType.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  paymentType.paymentTypeEnum.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                    decoration: BoxDecoration(
                      color: paymentType.isActive
                          ? kGreenColor.withValues(alpha: 0.12)
                          : scheme.surfaceContainerHighest,
                      borderRadius: appSurfaceRadius,
                    ),
                    child: LocaleText(
                      paymentType.isActive ? 'active' : 'inactive',
                      style: TextStyle(
                        fontSize: textSmallStyle.fontSize,
                        fontWeight: FontWeight.w600,
                        color: paymentType.isActive
                            ? kGreenColor
                            : scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: appSurfaceRadius,
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.12),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: Icon(
                      _getPaymentIcon(),
                      color: c,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          paymentType.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          paymentType.paymentTypeEnum.label,
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: paymentType.isActive
                          ? kGreenColor.withValues(alpha: 0.12)
                          : scheme.surfaceContainerHighest,
                      borderRadius: appSurfaceRadius,
                    ),
                    child: LocaleText(
                      paymentType.isActive ? 'active' : 'inactive',
                      style: TextStyle(
                        fontSize: 12,
                        color: paymentType.isActive
                            ? kGreenColor
                            : scheme.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: scheme.onSurface),
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          onTap();
                          break;
                        case 'toggle':
                          onToggleActive();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 20),
                            const SizedBox(width: 12),
                            const LocaleText('edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Row(
                          children: [
                            Icon(
                              paymentType.isActive
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            LocaleText(
                              paymentType.isActive
                                  ? 'deactivate_payment_type'
                                  : 'activate_payment_type',
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: scheme.error),
                            const SizedBox(width: 12),
                            LocaleText(
                              'delete',
                              style: TextStyle(color: scheme.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (paymentType.chargePercentage > 0 ||
                  paymentType.maxPaymentAmount > 0)
                Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      if (paymentType.chargePercentage > 0) ...[
                        Icon(Icons.percent,
                            size: 16,
                            color: scheme.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          '${paymentType.chargePercentage}${Locales.string(context, 'pct_charge')}',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      if (paymentType.maxPaymentAmount > 0) ...[
                        Icon(Icons.attach_money,
                            size: 16,
                            color: scheme.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          '${Locales.string(context, 'max_amount')}: \$${paymentType.maxPaymentAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
