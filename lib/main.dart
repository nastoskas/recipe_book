import 'package:flutter/material.dart';

import 'screens/categories_screen.dart';
import 'screens/meals_screen.dart';
import 'screens/recipe_detail_screen.dart';

void main() {
  runApp(const RecipesApp());
}

class RecipesApp extends StatelessWidget {
  const RecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const CategoriesScreen(),
        '/meals': (context) {
          final category = ModalRoute.of(context)!.settings.arguments as String;
          return MealsScreen(category: category);
        },
        '/recipe': (context) {
          final mealId = ModalRoute.of(context)?.settings.arguments as String?;
          return RecipeDetailScreen(mealId: mealId);
        },
      },
    );
  }
}