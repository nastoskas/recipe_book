import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/meal_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String? mealId;

  const RecipeDetailScreen({
    super.key,
    this.mealId,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final MealService _service = MealService();
  late Future<MealDetail> _future;

  bool get _isRandom => widget.mealId == null;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<MealDetail> _load() {
    final id = widget.mealId;
    return id == null ? _service.fetchRandomMeal() : _service.fetchMealById(id);
  }

  void _reload() {
    setState(() => _future = _load());
  }

  Future<void> _openYoutube(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Линкот не може да се отвори')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRandom ? 'Recipe of the day' : 'Recipe'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_isRandom)
            IconButton(
              icon: const Icon(Icons.casino),
              tooltip: 'Another random recipe',
              onPressed: _reload,
            ),
        ],
      ),
      body: FutureBuilder<MealDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildRecipe(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildRecipe(MealDetail meal) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            meal.thumbnail,
            height: 250,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
            const SizedBox(height: 250, child: Icon(Icons.restaurant, size: 64)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          meal.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (meal.category.isNotEmpty)
              Chip(avatar: const Icon(Icons.category, size: 18), label: Text(meal.category)),
            if (meal.area.isNotEmpty)
              Chip(avatar: const Icon(Icons.public, size: 18), label: Text(meal.area)),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Ingredients',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                for (final ingredient in meal.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(ingredient.name)),
                        Text(
                          ingredient.measure,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Instructions',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(meal.instructions, style: const TextStyle(height: 1.4)),
        if (meal.youtubeUrl.isNotEmpty) ...[
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _openYoutube(meal.youtubeUrl),
            icon: const Icon(Icons.play_circle_fill),
            label: const Text('Watch on YouTube'),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}