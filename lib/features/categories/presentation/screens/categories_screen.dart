import 'package:flutter/material.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/widgets/category_card.dart';
import '../../../categories/domain/entities/category_entity.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Categories',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: CategoryEntity.all.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (context, index) {
            final category = CategoryEntity.all[index];
            return CategoryCard(
              category: category,
              onTap: () => Navigator.pushNamed(
                context,
                AppRouter.category,
                arguments: category,
              ),
            );
          },
        ),
      ),
    );
  }
}