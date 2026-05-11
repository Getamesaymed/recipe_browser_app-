import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/meal_category.dart';
import '../models/meal.dart';
import 'api_exception.dart';

class MealApiService {
  static const String _baseUrl = 'www.themealdb.com';
  static const String _apiPath = '/api/json/v1/1';
  static const Duration _timeout = Duration(seconds: 10);
  
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  void _checkResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw ApiException(
        'Server returned error ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  // GET /categories.php - Fetch all meal categories
  Future<List<MealCategory>> fetchCategories() async {
    try {
      final uri = Uri.https(_baseUrl, '$_apiPath/categories.php');
      
      final response = await http
          .get(uri, headers: _headers)
          .timeout(_timeout);
      
      _checkResponse(response);
      
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> categories = data['categories'] as List<dynamic>;
      
      return categories
          .map((json) => MealCategory.fromJson(json as Map<String, dynamic>))
          .toList();
    } on http.ClientException {
      throw const ApiException('No internet connection. Please check your network.');
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } on FormatException {
      throw const ApiException('Unexpected data format received.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  // GET /filter.php?c={category} - Fetch meals in a category
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    try {
      final uri = Uri.https(
        _baseUrl,
        '$_apiPath/filter.php',
        {'c': category},
      );
      
      final response = await http
          .get(uri, headers: _headers)
          .timeout(_timeout);
      
      _checkResponse(response);
      
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> meals = data['meals'] as List<dynamic>? ?? [];
      
      return meals.map((json) {
        final mealJson = json as Map<String, dynamic>;
        return Meal(
          id: mealJson['idMeal'] as String? ?? '',
          name: mealJson['strMeal'] as String? ?? '',
          thumbnailUrl: mealJson['strMealThumb'] as String? ?? '',
          category: category,
          area: '',
          instructions: '',
          youtubeUrl: '',
          ingredients: [],
          measures: [],
        );
      }).toList();
    } on http.ClientException {
      throw const ApiException('No internet connection. Please check your network.');
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch meals: ${e.toString()}');
    }
  }

  // GET /lookup.php?i={mealId} - Fetch full meal details
  Future<Meal> fetchMealDetails(String mealId) async {
    try {
      final uri = Uri.https(
        _baseUrl,
        '$_apiPath/lookup.php',
        {'i': mealId},
      );
      
      final response = await http
          .get(uri, headers: _headers)
          .timeout(_timeout);
      
      _checkResponse(response);
      
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> meals = data['meals'] as List<dynamic>;
      
      if (meals.isEmpty) {
        throw const ApiException('Meal not found');
      }
      
      return Meal.fromJson(meals[0] as Map<String, dynamic>);
    } on http.ClientException {
      throw const ApiException('No internet connection. Please check your network.');
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch meal details: ${e.toString()}');
    }
  }
}