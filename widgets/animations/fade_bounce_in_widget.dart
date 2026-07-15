import 'package:flutter/material.dart';
import 'package:resturantpos/global/global_functions.dart';

import '../../global/global_vars.dart';

class FadeBounceInWidget extends StatefulWidget {
  final Widget child;
  const FadeBounceInWidget({Key? key, required this.child, this.duration, this.delay}) : super(key: key);
  final int ?duration;
  final int ?delay;
  @override
  State<FadeBounceInWidget> createState() => _FadeBounceInWidgetState();
}

class _FadeBounceInWidgetState extends State<FadeBounceInWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration:  Duration(milliseconds: widget.duration??800),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    // Delay before animation starts
    Future.delayed( Duration(milliseconds: widget.delay?? 0), () {
      if (mounted) {
        _controller.forward();
      }
    });  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => Future.delayed(Duration(milliseconds: 100),(){
        setState(() =>_pressed = false);
      }),
      onTapCancel: () =>  Future.delayed(Duration(milliseconds: 100),(){
        setState(() =>_pressed = false);
      }),
      child:getLocalAdministrationByName(enableAnimationsKey)?["administrationValue"]=="true"? AnimatedScale(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        scale: _pressed ? 0.95 : 1.0,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: widget.child,
          ),
        ),
      ):widget.child,
    );
  }
}
