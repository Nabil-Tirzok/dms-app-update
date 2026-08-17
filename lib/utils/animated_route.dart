import 'package:flutter/material.dart';

class FadeRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  FadeRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 800),
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => page,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return FadeTransition(opacity: animation, child: child);
         },
         transitionDuration: duration,
       );
}

class RotateScaleRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  RotateScaleRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 600),
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => page,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return RotationTransition(
             turns: Tween<double>(begin: -0.1, end: 0.0).animate(
               CurvedAnimation(parent: animation, curve: Curves.easeOut),
             ),
             child: ScaleTransition(
               scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                 CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
               ),
               child: child,
             ),
           );
         },
         transitionDuration: duration,
       );
}

class ScaleRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  ScaleRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 500),
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => page,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
             CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
           );
           return ScaleTransition(scale: scaleAnimation, child: child);
         },
         transitionDuration: duration,
       );
}
