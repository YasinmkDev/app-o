import 'package:flutter/material.dart';
import 'package:resturantpos/global/global_functions.dart';

import '../../global/global_vars.dart';

class PopOutWidget extends StatefulWidget {
  final Widget child;
  const PopOutWidget({super.key, required this.child,  this.duration, this.delay});
  final int ? duration;
  final int ? delay;
  @override
  State<PopOutWidget> createState() => _PopOutWidgetState();
}
class _PopOutWidgetState extends State<PopOutWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration:  Duration(milliseconds: widget.duration??500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    // Delay before animation starts
    Future.delayed( Duration(milliseconds: widget.delay??0), () {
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
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: widget.child,
        ),
      ):widget.child,
    );
  }
}
