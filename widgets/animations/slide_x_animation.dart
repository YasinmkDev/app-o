import 'package:flutter/material.dart';

class SlideXAnimation extends StatefulWidget {
  final Widget child;
  final int duration;
  final int delay;

  const SlideXAnimation({
    Key? key,
    required this.child,
    this.duration = 500,
    this.delay = 0,
  }) : super(key: key);

  @override
  State<SlideXAnimation> createState() => _SlideXAnimationState();
}

class _SlideXAnimationState extends State<SlideXAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.duration),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0), // from left
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: widget.child,
    );
  }
}
