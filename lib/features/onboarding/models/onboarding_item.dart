import 'package:flutter/material.dart';

// Model konten setiap halaman onboarding.
class OnboardingItem {
  final String title;
  final String description;
  final String badge;
  final String previewTitle;
  final String previewValue;
  final String previewSubtitle;
  final IconData icon;
  final Color color;

  const OnboardingItem({
    required this.title,
    required this.description,
    required this.badge,
    required this.previewTitle,
    required this.previewValue,
    required this.previewSubtitle,
    required this.icon,
    required this.color,
  });
}