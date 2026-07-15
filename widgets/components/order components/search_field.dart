// pos_search_field.dart
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

class PosSearchField extends StatefulWidget {
  final TextEditingController controller;
  final List items; // full list
  final List helpingItems; // shown when search is empty
  final void Function(List) onResults;
  final String hintText;
  final void Function(String)?
      onFieldSubmitted; // Callback for barcode scanning
  final double?
      width; // Optional width, if null will expand to fill available space
  final FocusNode? focusNode; // Optional external focus node
  final VoidCallback? onTap; // Callback when search field is tapped (for popup)

  const PosSearchField({
    super.key,
    required this.controller,
    required this.items,
    required this.helpingItems,
    required this.onResults,
    this.hintText = 'Name OR Barcode',
    this.onFieldSubmitted,
    this.width,
    this.focusNode,
    this.onTap,
  });

  @override
  State<PosSearchField> createState() => _PosSearchFieldState();
}

class _PosSearchFieldState extends State<PosSearchField> {
  late final FocusNode _focus;
  bool _shouldDisposeFocus = false;

  @override
  void initState() {
    super.initState();
    // Use external focusNode if provided, otherwise create internal one
    _focus = widget.focusNode ?? FocusNode();
    _shouldDisposeFocus = widget.focusNode == null;

    _focus.addListener(() => setState(() {}));
    widget.controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    // Only dispose if we created it internally
    if (_shouldDisposeFocus) {
      _focus.dispose();
    }
    super.dispose();
  }

  void _runFilter(String v) {
    final q = v.trim().toLowerCase();
    final filtered = q.isEmpty
        ? List.from(widget.helpingItems)
        : widget.items.where((item) {
            final name = item["name"]?.toString().toLowerCase() ?? '';
            final code = item["barcode"]?.toString().toLowerCase() ?? '';
            return name.contains(q) || code.contains(q);
          }).toList();
    widget.onResults(filtered);
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.isNotEmpty;
    final isFocused = _focus.hasFocus;

    Widget container = Container(
      width: widget
          .width, // null means no width constraint (parent handles it), otherwise use fixed width
      height: 40,
      constraints: widget.width == null
          ? const BoxConstraints() // No constraints when width is null
          : null, // Use default constraints when width is set
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color:
                  kWhiteColor.withValues(alpha: isFocused || hasText ? 0.10 : 0.06),
            ),
            child: Row(
              children: [
                Icon(Icons.search,
                    size: 18, color: kBlackColor.withValues(alpha: 0.75)),
                const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // Call onTap callback if provided (for showing popup)
                      // This allows showing popup even when field is not focused
                      if (widget.onTap != null) {
                        widget.onTap!();
                      } else {
                        // If no onTap callback, just focus the field
                        _focus.requestFocus();
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: TextField(
                      focusNode: _focus,
                      controller: widget.controller,
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                      ),
                      onChanged: _runFilter,
                      onSubmitted: widget.onFieldSubmitted,
                      decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      hintMaxLines: 1,
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        fontSize: 12,
                        overflow: TextOverflow.ellipsis,
                      ),
                      suffixIcon: hasText
                          ? IconButton(
                              tooltip: 'Clear',
                              splashRadius: 18,
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                widget.controller.clear();
                                _runFilter('');
                              },
                            )
                          : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // If width is null, return container without width constraint
    // The parent widget (like ConstrainedBox) will handle the sizing
    // If width is provided, return container with that width
    return container;
  }
}
