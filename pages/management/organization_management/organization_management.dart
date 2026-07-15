import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../management_responsive.dart';
import '../branch management/branch_management.dart';
import '../cash tray management/cash_tray_management.dart';
import '../company management/company_management.dart';
import '../station management/station_management.dart';
import '../mail server management/mail_server_management.dart';
import '../resolution management/resolution_management.dart';

class OrganizationManagementPage extends StatelessWidget {
  const OrganizationManagementPage({Key? key}) : super(key: key);

  double _tileMaxExtent(double width) {
    if (width >= 1400) return 260;
    if (width >= 1000) return 240;
    if (width >= 700) return 220;
    return 200;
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

    final items = [
      {
        "imgPath": "assets/images/company_icon.png",
        "text": "Company Management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CompanyManagementPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/branch_management.png",
        "text": "Branch Management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BranchManagementPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/station_icon.png",
        "text": "Station Management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StationManagementPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/cash_tray.png",
        "text": "Cash Tray Management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CashTrayManagementPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/mail_management.png",
        "text": "Mail Server Management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MailServerManagementPage()),
          );
        }
      },
      {
        "imgPath": "assets/images/resolution_management.png",
        "text": "Resolution Management",
        "callback": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ResolutionManagementPage()),
          );
        }
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: LocaleText(
          'business_structure',
          style: managementAppBarTitleStyle(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.all(size.width >= 900 ? 18 : 12),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: _tileMaxExtent(size.width),
                  crossAxisSpacing: _spacing(size.width),
                  mainAxisSpacing: _spacing(size.width),
                  childAspectRatio: _tileAspectRatio(size.width),
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _ManagementGroupCard(
                    imgPath: item["imgPath"] as String,
                    text: item["text"] as String,
                    onTap: item["callback"] as VoidCallback,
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

class _ManagementGroupCard extends StatefulWidget {
  final String imgPath;
  final String text;
  final VoidCallback onTap;
  final bool isPhone;

  const _ManagementGroupCard({
    Key? key,
    required this.imgPath,
    required this.text,
    required this.onTap,
    required this.isPhone,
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
                    Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        color: kWhiteColor,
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
                              Icons.business,
                              size: iconSize * 0.5,
                              color: kPrimaryColor,
                            ),
                    ),
                    SizedBox(height: size.width > 600 ? 16 : 12),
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
