import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/pages/management/reports and dashboards/dashboards.dart';
import 'package:resturantpos/pages/management/reports and dashboards/report.dart';
import 'package:resturantpos/services/hive_services.dart';

import '../../../constants.dart';
import '../../../services/api_services.dart';

class ReportsAndDashboards extends StatefulWidget {
  const ReportsAndDashboards({Key? key}) : super(key: key);

  @override
  State<ReportsAndDashboards> createState() => _ReportsAndDashboardsState();
}
class _ReportsAndDashboardsState extends State<ReportsAndDashboards>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  List dashboards = [];
  bool isLoadingDashBoards = true;
  bool isLoadingReports = true;
  bool isLoadingReportModules = true;
  List reports = [];
  List reportModules = [];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    _initializeData();
  }

  Future<void> _initializeData() async {
    if (webBackUrl.isEmpty) {
      webBackUrl = await HiveService().getWebBackUrl();
    }
    await Future.wait([
      fetchDashboards(),
      fetchReportModules(),
    ]);
  }

  Future<void> fetchDashboards() async {
    try {
      final List newItems = await getDashboards();
      if (mounted) {
        setState(() {
          dashboards = newItems;
          isLoadingDashBoards = false;
        });
        await fetchReports();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoadingDashBoards = false;
        });
      }
    }
  }

  Future<void> fetchReports() async {
    try {
      final List newItems = await getReports();
      if (mounted) {
        setState(() {
          reports = newItems;
          isLoadingReports = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoadingReports = false;
        });
      }
    }
  }

  Future<void> fetchReportModules() async {
    try {
      final List newItems = await getAllReportModules();
      if (mounted) {
        setState(() {
          reportModules = newItems;
          isLoadingReportModules = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoadingReportModules = false;
        });
      }
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  LocaleText('Reports Dashboards',style: textNormalStyle,),
        elevation: 0,
        centerTitle: true,
        bottom:TabBar(
          controller: tabController,
          indicatorColor: kPrimaryColor,
          indicatorWeight: 2,
          labelColor: kPrimaryColor,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.60),
          labelStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
          indicator:  UnderlineTabIndicator(
            borderRadius: roundedRadiusBy15,
              borderSide: BorderSide(width: 7, color: kPrimaryColor,)),
          tabs: [
            Tab(
              child: LocaleText(
                'Dashboards',
                style: textMediumStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ),
            ),
            Tab(
              child: LocaleText(
                'Reports',
                style: textMediumStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: [
          isLoadingDashBoards
              ? const Center(child: CupertinoActivityIndicator())
              : Dashboards(
                  dashboards: dashboards,
                  categories: isLoadingReportModules ? [] : reportModules,
                ),
          isLoadingReports
              ? const Center(child: CupertinoActivityIndicator())
              : Reports(
                  reports: reports,
                  categories: isLoadingReportModules ? [] : reportModules,
                ),
        ],
      ),
    );
  }
}
