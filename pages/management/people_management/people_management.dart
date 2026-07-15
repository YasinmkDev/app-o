import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../customer management/customers.dart';
import '../empoyee management/employees.dart';
import '../roles management/roles_page.dart';
import '../user management/users.dart';
import 'driver_management.dart';
import 'route_management.dart';
import 'fleet_management.dart';
import 'supplier_management.dart';

class PeopleAndAccessManagementPage extends StatelessWidget {
  const PeopleAndAccessManagementPage({Key? key}) : super(key: key);

  double _tileMaxExtent(double width) {
    // Match the "Business Structure" management grid sizing.
    if (width >= 1400) return 260;
    if (width >= 1000) return 240;
    if (width >= 700) return 220;
    return 200; // phone
  }

  double _tileAspectRatio(double width) {
    if (width >= 1000) return 1.05;
    if (width >= 700) return 1.0;
    return 0.95;
  }

  double _spacing(double width) {
    if (width >= 900) return 18.0;
    if (width >= 600) return 14.0;
    return 12.0;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;
    final theme = Theme.of(context);

    final items = [
      {
        "imgPath": "assets/images/employee_management.png",
        "text": "employee_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EmployeesPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/user_management.png",
        "text": "user_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UsersPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/role_management.png",
        "text": "role_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RolesPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/customer_management.png",
        "text": "customer_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CustomersPage()),
          );
        }
      },
      {
        "imgPath": "",
        "text": "driver_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DriverManagementPage()),
          );
        }
      },
      {
        "imgPath": "",
        "text": "route_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RouteManagementPage()),
          );
        }
      },
      {
        "imgPath": "",
        "text": "fleet_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FleetManagementPage()),
          );
        }
      },
      {
        "imgPath": "",
        "text": "supplier_management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SupplierManagementPage()),
          );
        }
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText("people_and_access"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.all(size.width >= 900 ? 18 : 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: _tileMaxExtent(w),
                    crossAxisSpacing: _spacing(w),
                    mainAxisSpacing: _spacing(w),
                    childAspectRatio: _tileAspectRatio(w),
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _ManagementGroupCard(
                      imgPath: item["imgPath"] as String,
                      text: item["text"] as String,
                      onTap: item["callback"] as VoidCallback,
                      isPhone: isPhone,
                      theme: theme,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ManagementGroupCard extends StatefulWidget {
  final String imgPath;
  final String text;
  final VoidCallback onTap;
  final bool isPhone;
  final ThemeData theme;

  const _ManagementGroupCard({
    Key? key,
    required this.imgPath,
    required this.text,
    required this.onTap,
    required this.isPhone,
    required this.theme,
  }) : super(key: key);

  @override
  State<_ManagementGroupCard> createState() => _ManagementGroupCardState();
}

class _ManagementGroupCardState extends State<_ManagementGroupCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final iconSize = size.width > 600 ? 80.0 : 60.0;
    final fontSize = size.width > 600 ? 16.0 : 12.0;
    final isDark = widget.theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _animationController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _animationController.reverse();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          elevation: _isHovered ? 8 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: appSurfaceRadius,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: appSurfaceRadius,
                color: _isHovered
                    ? widget.theme.colorScheme.primary.withValues(alpha: 0.06)
                    : widget.theme.cardColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(kPaddingSmall),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        color: isDark
                            ? widget.theme.colorScheme.surface
                            : kWhiteColor,
                        borderRadius: appSurfaceRadius,
                        boxShadow: [
                          BoxShadow(
                            color: kBlackColor.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: widget.imgPath.isNotEmpty
                          ? Padding(
                              padding: EdgeInsets.all(12.0),
                              child: Image.asset(
                                widget.imgPath,
                                fit: BoxFit.contain,
                              ),
                            )
                          : Icon(
                              Icons.group,
                              size: iconSize * 0.5,
                              color: kPrimaryColor,
                            ),
                    ),
                    SizedBox(height: size.width > 600 ? 16 : 12),
                    LocaleText(
                      widget.text,
                      style: TextStyle(
                        color: widget.theme.textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.w600,
                        fontSize: fontSize,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

