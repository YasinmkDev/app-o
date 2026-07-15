import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/pages/inventory%20summery/inventory_summery.dart';
import 'package:resturantpos/pages/management/Product%20management/unified_products_management.dart';
import 'package:resturantpos/pages/management/user%20management/web_backend.dart';
import 'package:resturantpos/pages/printing%20page/printing_sunmi.dart';
import 'package:resturantpos/pages/management/dine%20in%20management/dine_in_management_home.dart';
import 'package:resturantpos/pages/management/organization_management/organization_management.dart';
import 'package:resturantpos/pages/management/people_management/people_management.dart';
import 'package:resturantpos/pages/inventory_movements/inventory_movements_list_page.dart';
import 'package:resturantpos/pages/purchase_orders/purchase_orders_page.dart';
import 'package:resturantpos/pages/management/payments_management/payments_management.dart';
import 'package:resturantpos/pages/management/reports%20and%20dashboards/reports_and_dashboards.dart';
import 'package:resturantpos/features/dashboard/dashboard_page.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../models/user.dart';

class StuffManagementPage extends StatefulWidget {
  const StuffManagementPage({Key? key}) : super(key: key);
  @override
  State<StuffManagementPage> createState() => _StuffManagementPageState();
}

class _StuffManagementPageState extends State<StuffManagementPage> {
  @override
  void initState() {
    super.initState();
  }

  double _tileMaxExtent(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1400) return 260;
    if (width >= 1000) return 240;
    if (width >= 700) return 220;
    return 200; // phone
  }

  double _tileAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1000) return 1.05;
    if (width >= 700) return 1.0;
    return 0.95;
  }

  double _spacing(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 18.0;
    if (width >= 600) return 14.0;
    return 12.0;
  }

  EdgeInsets _pagePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final pad = width >= 900 ? 18.0 : 12.0;
    return EdgeInsets.all(pad);
  }

  @override
  Widget build(BuildContext context) {
    User user = Provider.of<GlobalData>(context).signedUser;
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.light));

    // Build management items list with grouped sections
    List<Map<String, dynamic>> managementItems = [
      // Group 1: Business structure (Company -> Branch -> Station -> CashTray)
      {
        "imgPath": "assets/images/company_icon.png",
        "text": "Business Structure",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const OrganizationManagementPage(),
            ),
          );
        },
      },
      // Group 2: People, users and roles (Employee -> User -> Roles -> Customers)
      {
        "imgPath": "assets/images/employee_management.png",
        "text": "People and Access",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PeopleAndAccessManagementPage(),
            ),
          );
        },
      },
      // Products Management (unified)
      {
        "imgPath": "assets/images/product_management.png",
        "text": "Products Management",
        "callback": () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const UnifiedProductsManagement()));
        },
      },
      // Group 3: Payment settings
      {
        "imgPath": "assets/images/credibanco.jpg",
        "text": "Payments and Billing",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PaymentsAndBillingManagementPage(),
            ),
          );
        },
      },
      // Dine In Management
      if (selectedAppType == AppType.Waiter ||
          selectedAppType == AppType.Restaurant)
        {
          "imgPath": "assets/images/restaurant.png",
          "text": "dine in Management",
          "callback": () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const DineInManagementHomePage()));
          },
        },
      // Reports & Utilities
      {
        "imgPath": "assets/images/reports.png",
        "text": "reports_and_dashboard",
        "callback": () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ReportsAndDashboards()));
        },
      },
      {
        "imgPath": "assets/images/reports.png",
        "text": "sales_dashboard",
        "callback": () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const DashboardPage()));
        },
      },
      {
        "imgPath": "assets/images/reports.png",
        "text": "inventory_summery",
        "callback": () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const InventorySummerPage()));
        },
      },
      {
        "imgPath": "assets/images/order.png",
        "text": "purchase_orders",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PurchaseOrdersPage()),
          );
        },
      },
      {
        "imgPath": "assets/images/reports.png",
        "text": "inventory_movements",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const InventoryMovementsListPage(),
            ),
          );
        },
      },
      {
        "imgPath": "assets/images/print.png",
        "text": "print testing",
        "callback": () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const PrintingInvoice()));
        },
      },
      // Web Backend (if applicable)
      if (user.backOfficeWebUser ?? false)
        {
          "imgPath": "",
          "text": "Web Backend",
          "callback": () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const WebBackendPage()));
          },
        },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText("Management"),
        centerTitle: true,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(appSurfaceRadiusValue),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: _pagePadding(context),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: _tileMaxExtent(context),
                  crossAxisSpacing: _spacing(context),
                  mainAxisSpacing: _spacing(context),
                  childAspectRatio: _tileAspectRatio(context),
                ),
                itemCount: managementItems.length,
                itemBuilder: (context, index) {
                  final item = managementItems[index];
                  return _ManagementCard(
                    imgPath: item["imgPath"],
                    text: item["text"],
                    onTap: item["callback"],
                    isPhone: isPhone,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ManagementCard extends StatefulWidget {
  final String imgPath;
  final String text;
  final VoidCallback onTap;
  final bool isPhone;

  const _ManagementCard({
    Key? key,
    required this.imgPath,
    required this.text,
    required this.onTap,
    required this.isPhone,
  }) : super(key: key);

  @override
  State<_ManagementCard> createState() => _ManagementCardState();
}

class _ManagementCardState extends State<_ManagementCard>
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
            borderRadius: roundedRadiusBy10,
          ),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: roundedRadiusBy10,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: roundedRadiusBy10,
                gradient: _isHovered
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          kPrimaryColor.withValues(alpha: 0.05),
                          kPrimaryColor.withValues(alpha: 0.1),
                        ],
                      )
                    : null,
              ),
              child: Padding(
                padding: EdgeInsets.all(kPaddingSmall),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Image/Icon
                    Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: roundedRadiusBy10,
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
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.settings,
                                    size: iconSize * 0.5,
                                    color: kPrimaryColor,
                                  );
                                },
                              ),
                            )
                          : Icon(
                              Icons.web,
                              size: iconSize * 0.5,
                              color: kPrimaryColor,
                            ),
                    ),
                    SizedBox(height: size.width > 600 ? 16 : 12),
                    // Text
                    LocaleText(
                      widget.text,
                      style: TextStyle(
                        color: kTextColor,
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

class CustomCard extends StatefulWidget {
  final String text;
  final VoidCallback callBack;
  final Color color;
  final double? padding;

  const CustomCard(
      {Key? key,
      required this.text,
      required this.callBack,
      required this.color,
      this.padding})
      : super(key: key);

  @override
  State<CustomCard> createState() => _CustomCardState();
}

class _CustomCardState extends State<CustomCard> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.callBack,
      child: Container(
        margin: EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: roundedRadiusBy15,
        ),
        child: Material(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LocaleText(
                      widget.text,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: kTextColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
