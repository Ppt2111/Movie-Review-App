import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/movie.dart';
import 'auth_service.dart';

class MovieService {
  final AuthService _authService = AuthService();

  // Get all movies with optional filters
  Future<Map<String, dynamic>> getAllMovies({
    String? genre,
    String? search,
    String? title,
  }) async {
    try {
      // Build query parameters
      final queryParams = <String, String>{};
      if (genre != null) queryParams['genre'] = genre;
      if (search != null) queryParams['search'] = search;
      if (title != null) queryParams['title'] = title;

      final uri =
          Uri.parse(ApiConfig.movies).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: {
        'Content-Type': 'application/json'
      }).timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final List<Movie> movies = (data['data']['movies'] as List)
            .map((json) => Movie.fromJson(json))
            .toList();

        return {
          'success': true,
          'movies': movies,
          'total': data['data']['total'],
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to load movies',
          'movies': <Movie>[],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'movies': <Movie>[],
      };
    }
  }

  // Get movie by ID
  Future<Map<String, dynamic>> getMovieById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.movies}/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return {
          'success': true,
          'movie': Movie.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Movie not found',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Create movie (Admin only)
  Future<Map<String, dynamic>> createMovie({
    required String title,
    String? description,
    String? genre,
    String? posterUrl,
  }) async {
    try {
      final headers = await _authService.getAuthHeaders();

      final response = await http
          .post(
            Uri.parse(ApiConfig.movies),
            headers: headers,
            body: jsonEncode({
              'title': title,
              'description': description,
              'genre': genre,
              'posterUrl': posterUrl,
            }),
          )
          .timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['status'] == 'success') {
        return {
          'success': true,
          'movie': Movie.fromJson(data['data']),
          'message': 'Movie created successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to create movie',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Update movie (Admin only)
  Future<Map<String, dynamic>> updateMovie({
    required int id,
    String? title,
    String? description,
    String? genre,
    String? posterUrl,
  }) async {
    try {
      final headers = await _authService.getAuthHeaders();

      final body = <String, dynamic>{};
      body['id'] = id;
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (genre != null) body['genre'] = genre;
      if (posterUrl != null) body['posterUrl'] = posterUrl;

      final response = await http
          .put(
            Uri.parse('${ApiConfig.movies}/$id'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return {
          'success': true,
          'movie': Movie.fromJson(data['data']),
          'message': 'Movie updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to update movie',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Delete movie (Admin only)
  Future<Map<String, dynamic>> deleteMovie(int id) async {
    try {
      final headers = await _authService.getAuthHeaders();

      final response = await http
          .delete(
            Uri.parse('${ApiConfig.movies}/$id'),
            headers: headers,
          )
          .timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return {
          'success': true,
          'message': 'Movie deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to delete movie',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }
}
