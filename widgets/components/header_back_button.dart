import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';

/// Premium rounded back button used across screen headers for a consistent
/// look (soft primary-tinted square with a primary chevron).
class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({Key? key, this.isPhone = false, this.onTap})
      : super(key: key);

  final bool isPhone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double dim = isPhone ? 38 : 42;
    return Tooltip(
      message: Locales.string(context, 'back'),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: onTap ?? () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: dim,
            height: dim,
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kPrimaryColor.withValues(alpha: 0.15)),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: kPrimaryColor,
              size: isPhone ? 16 : 18,
            ),
          ),
        ),
      ),
    );
  }
}
