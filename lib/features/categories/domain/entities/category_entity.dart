import 'package:flutter/material.dart';

class CategoryEntity {
  final String id;       // used as API query param
  final String label;
  final IconData icon;
  final Color color;

  const CategoryEntity({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  static const List<CategoryEntity> all = [
    CategoryEntity(
      id: 'business',
      label: 'Business',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF1A73E8),
    ),
    CategoryEntity(
      id: 'technology',
      label: 'Technology',
      icon: Icons.computer_rounded,
      color: Color(0xFF6F42C1),
    ),
    CategoryEntity(
      id: 'sports',
      label: 'Sports',
      icon: Icons.sports_soccer_rounded,
      color: Color(0xFF2DA44E),
    ),
    CategoryEntity(
      id: 'health',
      label: 'Health',
      icon: Icons.favorite_rounded,
      color: Color(0xFFE36209),
    ),
    CategoryEntity(
      id: 'entertainment',
      label: 'Entertainment',
      icon: Icons.movie_rounded,
      color: Color(0xFFCF222E),
    ),
    CategoryEntity(
      id: 'science',
      label: 'Science',
      icon: Icons.science_rounded,
      color: Color(0xFF0969DA),
    ),
  ];
}