///short version of the meal, for the grid
class MealSummary {
  final String id;
  final String name;
  final String thumbnail;

  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  MealSummary.fromJson(Map<String, dynamic> json) :
      id = json['idMeal'] ?? '',
      name = json['strMeal'] ?? '',
      thumbnail = json['strMealThumb'] ?? '';

}