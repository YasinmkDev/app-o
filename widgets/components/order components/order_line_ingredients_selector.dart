import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';

/// Three-list ingredients selector: Within, Without, Aside. User drags chips between lists.
/// Green overlay on Within, red on Without, blue on Aside.
class OrderLineIngredientsSelector extends StatefulWidget {
  const OrderLineIngredientsSelector({
    Key? key,
    required this.within,
    required this.without,
    required this.aside,
    required this.onChanged,
  }) : super(key: key);

  final List<String> within;
  final List<String> without;
  final List<String> aside;
  final void Function(List<String> within, List<String> without, List<String> aside) onChanged;

  @override
  State<OrderLineIngredientsSelector> createState() =>
      _OrderLineIngredientsSelectorState();
}

class _OrderLineIngredientsSelectorState
    extends State<OrderLineIngredientsSelector> {
  void _moveToWithin(String ingredient) {
    final without = List<String>.from(widget.without)..remove(ingredient);
    final aside = List<String>.from(widget.aside)..remove(ingredient);
    final within = List<String>.from(widget.within)..add(ingredient);
    widget.onChanged(within, without, aside);
  }

  void _moveToWithout(String ingredient) {
    final within = List<String>.from(widget.within)..remove(ingredient);
    final aside = List<String>.from(widget.aside)..remove(ingredient);
    final without = List<String>.from(widget.without)..add(ingredient);
    widget.onChanged(within, without, aside);
  }

  void _moveToAside(String ingredient) {
    final within = List<String>.from(widget.within)..remove(ingredient);
    final without = List<String>.from(widget.without)..remove(ingredient);
    final aside = List<String>.from(widget.aside)..add(ingredient);
    widget.onChanged(within, without, aside);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final labelColor = isDark
        ? theme.colorScheme.onSurface.withValues(alpha: 0.95)
        : theme.colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        LocaleText(
          "ingredients",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildList(
                  labelKey: "within",
                  ingredients: widget.within,
                  overlayColor: kGreenColor,
                  onAccept: _moveToWithin,
                  onHover: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildList(
                  labelKey: "without",
                  ingredients: widget.without,
                  overlayColor: kRedColor,
                  onAccept: _moveToWithout,
                  onHover: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildList(
                  labelKey: "aside",
                  ingredients: widget.aside,
                  overlayColor: kBlueColor,
                  onAccept: _moveToAside,
                  onHover: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildList({
    required String labelKey,
    required List<String> ingredients,
    required Color overlayColor,
    required void Function(String) onAccept,
    required void Function(bool) onHover,
  }) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        // Only move when dropping on the *other* list (avoid duplicate if drop on same list or cancel)
        if (!ingredients.contains(details.data)) {
          onAccept(details.data);
        }
        onHover(false);
      },
      onLeave: (_) => onHover(false),
      onMove: (_) => onHover(true),
      builder: (context, candidateData, rejectedData) {
        final showOverlay = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: kGreyColor.withValues(alpha: 0.08),
            borderRadius: appButtonRadius,
            border: Border.all(
              color: showOverlay ? overlayColor.withValues(alpha: 0.6) : kGreyColor.withValues(alpha: 0.3),
              width: showOverlay ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Locales.string(context, labelKey),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: overlayColor.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ingredients.asMap().entries.map((entry) {
                        final ing = entry.value;
                        return _IngredientChip(
                          ingredient: ing,
                          color: overlayColor,
                          onMoved: () {},
                        );
                      }).toList(),
                    ),
                    if (ingredients.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          Locales.string(context, "none"),
                          style: TextStyle(
                            fontSize: textSmallStyle.fontSize,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? kGreyColor.withValues(alpha: 0.4)
                                : kGreyColor.withValues(alpha: 0.6),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (showOverlay)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: 1,
                      duration: const Duration(milliseconds: 150),
                      child: Container(
                        decoration: BoxDecoration(
                          color: overlayColor.withValues(alpha: 0.2),
                          borderRadius: appButtonRadius,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _IngredientChip extends StatelessWidget {
  const _IngredientChip({
    Key? key,
    required this.ingredient,
    required this.color,
    required this.onMoved,
  }) : super(key: key);

  final String ingredient;
  final Color color;
  final VoidCallback onMoved;

  @override
  Widget build(BuildContext context) {
    final chip = Material(
      color: color.withValues(alpha: 0.2),
      borderRadius: appButtonRadius,
      child: InkWell(
        onTap: () {},
        borderRadius: appButtonRadius,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
          child: Text(
            ingredient,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.95),
            ),
          ),
        ),
      ),
    );

    return Draggable<String>(
      data: ingredient,
      feedback: Material(
        elevation: 4,
        borderRadius: appButtonRadius,
        color: color.withValues(alpha: 0.25),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
          child: Text(
            ingredient,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.95),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.4,
        child: chip,
      ),
      onDragCompleted: onMoved,
      onDragStarted: () => HapticFeedback.lightImpact(),
      child: chip,
    );
  }
}

/// Parse item["ingredients"] (List, comma- or semicolon-separated string) into List<String>.
List<String> parseIngredients(dynamic v) {
  if (v == null) return [];
  if (v is List) {
    return v
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  if (v is String) {
    return v
        .split(RegExp(r'[,;]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return [];
}
