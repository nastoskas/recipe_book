import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../widgets/category_card.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealService _service = MealService();

  List<Category> _categories = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
    });
    try {
      final categories = await _service.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _categories
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('Category not found'));
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final category = filtered[index];
        return CategoryCard(
          category: category,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Category of meals'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: const [RandomRecipeButton()],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Search Categories',
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}