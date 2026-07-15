import 'dart:math' show min;

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import 'dine_in_management.dart';
import 'zones_management.dart';

/// Dine-in management landing: two cards — Positions and Zones.
class DineInManagementHomePage extends StatelessWidget {
  const DineInManagementHomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 700;
    final maxContentWidth = size.width - 48.0;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          'dine_in_management',
          style: TextStyle(
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 720),
              child: isWide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _ZoneCard()),
                          const SizedBox(width: 20),
                          Expanded(child: _PositionCard()),
                        ],
                      ),
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: min(400.0, maxContentWidth),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _ZoneCard(),
                            const SizedBox(height: 16),
                            _PositionCard(),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoneCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _DineInHomeCard(
      titleKey: 'zones',
      subtitleKey: 'manage_zones',
      icon: Icons.grid_view_rounded,
      gradient: const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ZonesManagementPage(),
          ),
        );
      },
    );
  }
}

class _PositionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _DineInHomeCard(
      titleKey: 'positions',
      subtitleKey: 'manage_positions',
      icon: Icons.table_restaurant_rounded,
      gradient: const [Color(0xFF0EA5E9), Color(0xFF06B6D4)],
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DineInManagement(),
          ),
        );
      },
    );
  }
}

class _DineInHomeCard extends StatelessWidget {
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _DineInHomeCard({
    Key? key,
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.gradient,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: appButtonRadius,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: appButtonRadius,
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 10),
                spreadRadius: 0,
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kWhiteColor.withValues(alpha: 0.2),
                    borderRadius: appButtonRadius,
                  ),
                  child: Icon(
                    icon,
                    size: 36,
                    color: kWhiteColor,
                  ),
                ),
                const SizedBox(height: 12),
                LocaleText(
                  titleKey,
                  style: const TextStyle(
                    color: kWhiteColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                LocaleText(
                  subtitleKey,
                  style: TextStyle(
                    color: kWhiteColor.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: kWhiteColor.withValues(alpha: 0.9),
                  size: 22,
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
