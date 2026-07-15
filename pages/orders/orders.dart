// orders.dart
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../widgets/components/header_back_button.dart';
import 'history tabs/order_lines_history.dart';
import 'history tabs/orders_history.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({
    Key? key,
    this.pickOrderMode = false,
  }) : super(key: key);

  /// When true, selecting an order returns it to the caller (instead of opening a NewOrder route).
  final bool pickOrderMode;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final searchCtrl = TextEditingController();

  // Shared filters across tabs
  final ValueNotifier<String> _searchVN = ValueNotifier<String>('');
  final ValueNotifier<List<String>> _statusVN = ValueNotifier<List<String>>(['All']);

  // Simple debounce for search
  Timer? _debounce;
  final List<String> statuses = const [
    'All',
    'Open',
    'Close',
    'On hold',
    'Today'
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    searchCtrl.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 300), () {
        _searchVN.value = searchCtrl.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    _debounce?.cancel();
    searchCtrl.dispose();
    _searchVN.dispose();
    _statusVN.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;
    final titleColor = kTextColor; // Use standard text color

    return Scaffold(
      body: Column(
        children: [
          // Polished header
          Container(
            padding: EdgeInsets.fromLTRB(isPhone ? 12 : 14, isPhone ? 12 : 14,
                isPhone ? 12 : 14, isPhone ? 10 : 12),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.1), blurRadius: 4, offset: Offset(0, 2))
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      HeaderBackButton(isPhone: isPhone),
                      Expanded(
                        child: LocaleText(
                          "Orders",
                          textAlign: TextAlign.center,
                          style: textLargeStyle.copyWith(
                              color: titleColor,
                              fontSize: isPhone ? 18 : 20,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(width: isPhone ? 38 : 42),
                    ],
                  ),
                  SizedBox(height: isPhone ? 8 : 10),

                  // Search + Status segmented
                  isPhone
                      ? Column(
                          children: [
                            // Search field
                            CupertinoTextField(
                              controller: searchCtrl,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              prefix: const Padding(
                                padding: EdgeInsets.only(left: 8.0),
                                child: Icon(Icons.search, color: kGreyColor),
                              ),
                              style: const TextStyle(fontSize: 14),
                              decoration: BoxDecoration(
                                color: kBlackColor.withValues(alpha: 0.04),
                                borderRadius: roundedRadiusBy30,
                                border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
                              ),
                              placeholder: Locales.string(context, 'order NO'),
                              placeholderStyle: const TextStyle(
                                  fontSize: 14, color: kGreyColor),
                            ),
                            const SizedBox(height: 8),
                            // Status selector
                            _StatusSegmented(
                              statuses: statuses,
                              selected: _statusVN.value,
                              onChanged: (v) {
                                _statusVN.value = v;
                                setState(() {});
                              },
                              labelColor: titleColor,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            // Search
                            Expanded(
                              flex: 3,
                              child: CupertinoTextField(
                                controller: searchCtrl,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 12),
                                prefix: const Padding(
                                  padding: EdgeInsets.only(left: 8.0),
                                  child: Icon(Icons.search, color: kGreyColor),
                                ),
                                style: const TextStyle(fontSize: 14),
                                decoration: BoxDecoration(
                                  color: kBlackColor.withValues(alpha: 0.04),
                                  borderRadius: roundedRadiusBy30,
                                  border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
                                ),
                                placeholder:
                                    Locales.string(context, 'order NO'),
                                placeholderStyle: const TextStyle(
                                    fontSize: 14, color: kGreyColor),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Status selector – pretty segmented pills
                            Expanded(
                              flex: 2,
                              child: _StatusSegmented(
                                statuses: statuses,
                                selected: _statusVN.value,
                                onChanged: (v) {
                                  _statusVN.value = v;
                                  setState(() {});
                                },
                                labelColor: titleColor,
                              ),
                            ),
                          ],
                        ),
                  SizedBox(height: isPhone ? 6 : 8),

                  // Tabs
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TabBar(
                      controller: _tab,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      padding: EdgeInsets.zero,
                      indicatorColor: kPrimaryColor,
                      indicatorWeight: 3,
                      indicatorSize: TabBarIndicatorSize.label,
                      labelPadding: EdgeInsets.only(right: isPhone ? 20 : 28),
                      labelStyle: TextStyle(
                          fontSize: isPhone ? 13 : 15,
                          fontWeight: FontWeight.bold),
                      unselectedLabelStyle: TextStyle(
                          fontSize: isPhone ? 12 : 14,
                          fontWeight: FontWeight.w500),
                      labelColor: kPrimaryColor,
                      unselectedLabelColor: kTextColor.withValues(alpha: 0.70),
                      tabs: [
                        Tab(text: Locales.string(context, 'Order History')),
                        Tab(
                            text:
                                Locales.string(context, 'Order Lines History')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Body
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                // Each tab receives the same shared notifiers so no extra API calls on tab switch.
                OrderHistoryPageShared(
                  searchVN: _searchVN,
                  statusVN: _statusVN,
                  pickOrderMode: widget.pickOrderMode,
                  onPickOrder: (order) {
                    Navigator.of(context).pop(order);
                  },
                ),
                OrderLinesHistoryPageShared(
                  searchVN: _searchVN,
                  statusVN: _statusVN,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSegmented extends StatelessWidget {
  const _StatusSegmented({
    Key? key,
    required this.statuses,
    required this.selected,
    required this.onChanged,
    required this.labelColor,
  }) : super(key: key);

  final List<String> statuses;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;
    final unselectedColor = labelColor.withValues(alpha: 0.60);

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      padding: const EdgeInsets.all(4),
      alignment: Alignment.center,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        physics: const BouncingScrollPhysics(),
        separatorBuilder: (_, __) => const SizedBox(width: 4),
        itemBuilder: (_, i) {
          final isSel = selected.contains(statuses[i]);
          return InkWell(
            onTap: () {
              final current = List<String>.from(selected);
              final tapped = statuses[i];
              if (tapped == 'All') {
                onChanged(['All']);
              } else {
                current.remove('All');
                if (current.contains(tapped)) {
                  current.remove(tapped);
                  if (current.isEmpty) current.add('All');
                } else {
                  current.add(tapped);
                }
                onChanged(current);
              }
            },
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(horizontal: isPhone ? 12 : 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: isSel ? kPrimaryGradient : null,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isSel
                    ? [
                        BoxShadow(
                          color: kPrimaryColor.withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: LocaleText(
                  statuses[i],
                  style: TextStyle(
                    color: isSel ? kWhiteColor : unselectedColor,
                    fontSize: isPhone ? 11.5 : 13,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

