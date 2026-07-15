import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../credibanco_management/credibanco_admin.dart';
import '../payment management/payment_types_page.dart';
import '../payment_gateway_settings/payment_gateway_settings.dart';

class PaymentsAndBillingManagementPage extends StatelessWidget {
  const PaymentsAndBillingManagementPage({Key? key}) : super(key: key);

  static const List<Map<String, Object>> _items = [
    {
      'imgPath': 'assets/images/credibanco.jpg',
      'titleKey': 'card_terminals_credibanco',
      'route': 0,
    },
    {
      'imgPath': 'assets/images/creditCard.png',
      'titleKey': 'payment_gateway_settings',
      'route': 1,
    },
    {
      'imgPath': 'assets/images/creditCard.png',
      'titleKey': 'payment_types',
      'route': 2,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    void openRoute(int route) {
      switch (route) {
        case 0:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CredibanCoAdminPage()),
          );
          break;
        case 1:
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PaymentGatewaySettingsPage(),
            ),
          );
          break;
        case 2:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaymentTypesPage()),
          );
          break;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText(
          'payments_and_billing',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: kTransparentColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: scheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final cross = w >= 1200
              ? 3
              : w >= 720
                  ? 2
                  : 1;
          final pad = w >= 900 ? 20.0 : 12.0;
          final ratio = cross == 3
              ? 1.15
              : cross == 2
                  ? 1.2
                  : 1.05;

          return GridView.builder(
            padding: EdgeInsets.all(pad),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cross,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: ratio,
            ),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return _ManagementGroupCard(
                imgPath: item['imgPath']! as String,
                titleKey: item['titleKey']! as String,
                onTap: () => openRoute(item['route']! as int),
              );
            },
          );
        },
      ),
    );
  }
}

class _ManagementGroupCard extends StatefulWidget {
  final String imgPath;
  final String titleKey;
  final VoidCallback onTap;

  const _ManagementGroupCard({
    Key? key,
    required this.imgPath,
    required this.titleKey,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_ManagementGroupCard> createState() => _ManagementGroupCardState();
}

class _ManagementGroupCardState extends State<_ManagementGroupCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final w = MediaQuery.sizeOf(context).width;
    final iconSize = w >= 720 ? 72.0 : 56.0;
    final fontSize = w >= 720 ? 15.0 : 13.0;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _controller.forward();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        _controller.reverse();
      },
      child: ScaleTransition(
        scale: _scale,
        child: Card(
          elevation: _hovered ? 6 : 1,
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: appSurfaceRadius,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: appSurfaceRadius,
                color: _hovered
                    ? kPrimaryColor.withValues(alpha: 0.06)
                    : kTransparentColor,
              ),
              padding: EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: widget.imgPath.isNotEmpty
                        ? Padding(
                            padding: EdgeInsets.all(kPaddingSmall),
                            child: Image.asset(
                              widget.imgPath,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Icon(
                            Icons.payment,
                            size: iconSize * 0.45,
                            color: kPrimaryColor,
                          ),
                  ),
                  SizedBox(height: w >= 720 ? 14 : 10),
                  LocaleText(
                    widget.titleKey,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: fontSize,
                      height: 1.25,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
