import 'package:flutter/material.dart';

class OnboardingModel {
  final IconData icon;
  final String title;
  final String description;

  const OnboardingModel({
    required this.icon,
    required this.title,
    required this.description,
  });

  static const List<OnboardingModel> pages = [
    OnboardingModel(
      icon: Icons.travel_explore_rounded,
      title: 'Search Flights Easily',
      description:
      'Compare hundreds of airlines in seconds and find the perfect fare for your journey.',
    ),
    OnboardingModel(
      icon: Icons.confirmation_number_rounded,
      title: 'Book Your Journey Quickly',
      description:
      'Secure checkout, instant confirmation, and your e-ticket ready in a single tap.',
    ),
    OnboardingModel(
      icon: Icons.luggage_rounded,
      title: 'Manage Trips Anywhere',
      description:
      'Track bookings, get flight reminders, and access your tickets even offline.',
    ),
  ];
}