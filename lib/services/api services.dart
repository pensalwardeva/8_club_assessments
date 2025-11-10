import 'package:dio/dio.dart';

import '../models/experience.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<List<Experience>> getExperiences() async {
    try {
      final response = await _dio.get(
        'https://staging.chamberofsecrets.8club.co/v1/experiences?active=true',
      );
      return (response.data['data']['experiences'] as List)
          .map((e) => Experience.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to load experiences');
    }
  }
}