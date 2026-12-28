import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppPageTransition {
  AppPageTransition._();

  // Transisi fade dan slide antarhalaman.
  static CustomTransitionPage<T> slide<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(
        milliseconds: 350,
      ),
      reverseTransitionDuration: const Duration(
        milliseconds: 250,
      ),
      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return child;
        }

        final curvedAnimation = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  // Transisi fade sederhana.
  static CustomTransitionPage<T> fade<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(
        milliseconds: 300,
      ),
      reverseTransitionDuration: const Duration(
        milliseconds: 200,
      ),
      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return child;
        }

        return FadeTransition(
          opacity: animation.drive(
            CurveTween(curve: Curves.easeOut),
          ),
          child: child,
        );
      },
    );
  }

  // Transisi scale untuk halaman tertentu.
  static CustomTransitionPage<T> scale<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(
        milliseconds: 300,
      ),
      reverseTransitionDuration: const Duration(
        milliseconds: 200,
      ),
      transitionsBuilder: (
        context,
        animation,
        secondaryAnimation,
        child,
      ) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return child;
        }

        final curvedAnimation = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.96,
              end: 1,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }
}