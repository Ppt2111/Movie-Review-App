import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/review.dart';
import 'auth_service.dart';

class ReviewService {
  final AuthService _authService = AuthService();

  // Get all reviews for a movie
  Future<Map<String, dynamic>> getReviewsByMovie(int movieId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.reviews}/$movieId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final List<Review> reviews = (data['data']['reviews'] as List)
            .map((json) => Review.fromJson(json))
            .toList();

        return {
          'success': true,
          'reviews': reviews,
          'total': data['data']['total'],
          'averageRating': data['data']['averageRating'],
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to load reviews',
          'reviews': <Review>[],
          'averageRating': 0.0,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'reviews': <Review>[],
        'averageRating': 0.0,
      };
    }
  }

  // Get all reviews by userId
  Future<Map<String, dynamic>> getReviewsByUser(int userId) async {
    try {
      final headers = await _authService.getAuthHeaders();
      final response = await http
          .get(
            Uri.parse('${ApiConfig.reviews}/user/$userId'),
            headers: headers,
          )
          .timeout(ApiConfig.timeoutDuration);

      final decoded = json.decode(response.body);

      if (decoded is Map<String, dynamic>) {
        final data = decoded['data'];
        if (data != null && data['reviews'] is List) {
          final reviews =
              (data['reviews'] as List).map((e) => Review.fromJson(e)).toList();

          return {
            'success': true,
            'message': 'Reviews fetched successfully',
            'reviews': reviews,
          };
        }
      }

      return {
        'success': false,
        'message': 'Invalid response format',
        'reviews': <Review>[],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
        'reviews': <Review>[],
      };
    }
  }


  // Create a review (Authenticated users only)
  Future<Map<String, dynamic>> createReview({
    required int movieId,
    required int rating,
    required int userId,
    String? reviewText,
  }) async {
    try {
      final headers = await _authService.getAuthHeaders();

      final response = await http
          .post(
            Uri.parse(ApiConfig.reviews),
            headers: headers,
            body: jsonEncode({
              'movieId': movieId,
              'userId': userId,
              'rating': rating,
              'reviewText': reviewText,
            }),
          )
          .timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['status'] == 'success') {
        return {
          'success': true,
          'review': Review.fromJson(data['data']),
          'message': 'Review created successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to create review',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Delete a review (Owner or admin only)
  Future<Map<String, dynamic>> deleteReview(int reviewId) async {
    try {
      final headers = await _authService.getAuthHeaders();

      final response = await http
          .delete(
            Uri.parse('${ApiConfig.reviews}/$reviewId'),
            headers: headers,
          )
          .timeout(ApiConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return {
          'success': true,
          'message': 'Review deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['data'] ?? 'Failed to delete review',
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
