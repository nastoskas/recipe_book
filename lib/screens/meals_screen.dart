import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal_summary.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({
    super.key,
    required this.category,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealService _service = MealService();

  List<MealSummary> _allMeals = [];
  List<MealSummary> _displayed = [];
  bool _loading = true;

  Timer? _debounce;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _loading = true;
    });
    try {
      final meals = await _service.fetchMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        _allMeals = meals;
        _displayed = meals;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
          () => _search(value.trim()),
    );
  }

  Future<void> _search(String query) async {
    final requestId = ++_requestId;

    if (query.isEmpty) {
      setState(() {
        _displayed = _allMeals;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
    });
    try {
      final results = await _service.searchMealsInCategory(
        query: query,
        category: widget.category,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _displayed = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
      });
    }
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_displayed.isEmpty) {
      return const Center(child: Text('No recipes found'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _displayed.length,
      itemBuilder: (context, index) {
        final meal = _displayed[index];
        return MealCard(
          meal: meal,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: const [RandomRecipeButton()],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Search recipes in ${widget.category}',
            onChanged: _onSearchChanged,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}