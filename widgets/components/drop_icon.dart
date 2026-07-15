import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

class PopUp extends StatelessWidget {
  final Widget child;
  final Offset offset; // Position for the animation start

  const PopUp({required this.child, required this.offset});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: offset.dy, // Animate the bottom position
      right: offset.dx, // Animate the right position (optional)
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300), // Adjust duration as needed
        curve: Curves.easeInCubic, // Adjust curve for desired pop animation
        decoration: BoxDecoration(
          color: kRedColor,
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Padding(
          padding: EdgeInsets.all(kPaddingSmall),
          child: child, // Your content within the pop-up container
        ),
      ),
    );
  }
}