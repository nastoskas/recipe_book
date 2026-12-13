import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal_detail.dart';
import '../models/meal_summary.dart';

class MealService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$_baseUrl/$path'));
    if (response.statusCode != 200) {
      throw Exception('Error in loading (${response.statusCode})');
    }
    return json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> _meals(Map<String, dynamic> data) {
    final list = data['meals'] as List?;
    if (list == null) return [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _get('categories.php');
    final list = (data['categories'] as List?) ?? [];
    return list
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final data = await _get('filter.php?c=${Uri.encodeQueryComponent(category)}');
    return _meals(data).map(MealSummary.fromJson).toList();
  }

  Future<List<MealSummary>> searchMealsInCategory({required String query, required String category,}) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    return _meals(data)
        .where((m) => m['strCategory'] == category)
        .map(MealSummary.fromJson)
        .toList();
  }

  Future<MealDetail> fetchMealById(String id) async {
    final data = await _get('lookup.php?i=${Uri.encodeQueryComponent(id)}');
    final meals = _meals(data);
    if (meals.isEmpty) throw Exception('Recipe not found');
    return MealDetail.fromJson(meals.first);
  }

  Future<MealDetail> fetchRandomMeal() async {
    final data = await _get('random.php');
    final meals = _meals(data);
    if (meals.isEmpty) throw Exception('Recipe not found');
    return MealDetail.fromJson(meals.first);
  }
}