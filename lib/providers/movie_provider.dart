import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/review.dart';
import '../services/movie_service.dart';
import '../services/review_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class MovieProvider extends ChangeNotifier {
  List<Movie> _movies = [];
  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _error;
  bool _notificationsEnabled = true;

  final MovieService _movieService = MovieService();
  final ReviewService _reviewService = ReviewService();
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  List<Movie> get movies => _movies;
  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get notificationsEnabled => _notificationsEnabled;

  MovieProvider() {
    _initializeProvider();
  }

  Future<void> _initializeProvider() async {
    await loadMovies();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  //movie functions

  /// Load all movies from server
  Future<void> loadMovies(
      {String? genre, String? search, String? title}) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _movieService.getAllMovies(
        genre: genre,
        search: search,
        title: title,
      );

      if (result['success'] == true) {
        _movies = result['movies'] as List<Movie>;
      } else {
        _setError(result['message'] as String?);
      }
    } catch (e) {
      _setError('Failed to load movies: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Get movie by ID
  Movie? getMovieById(int movieId) {
    try {
      return _movies.firstWhere((movie) => movie.id == movieId);
    } catch (e) {
      return null;
    }
  }

  /// Fetch single movie from server
  Future<Movie?> fetchMovieById(int movieId) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _movieService.getMovieById(movieId);

      if (result['success'] == true) {
        final movie = result['movie'] as Movie;

        // Update local list if movie exists
        final index = _movies.indexWhere((m) => m.id == movieId);
        if (index != -1) {
          _movies[index] = movie;
        } else {
          _movies.add(movie);
        }

        notifyListeners();
        return movie;
      } else {
        _setError(result['message'] as String?);
        return null;
      }
    } catch (e) {
      _setError('Failed to fetch movie: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Add a new movie (admin only)
  Future<String?> addMovie(Movie movie) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _movieService.createMovie(
        title: movie.title,
        description: movie.description,
        genre: movie.genre,
        posterUrl: movie.posterUrl,
      );

      if (result['success'] == true) {
        final createdMovie = result['movie'] as Movie;

        await loadMovies();

        if (_notificationsEnabled) {
          await _notificationService.showNewMovieNotification(
            movieTitle: createdMovie.title,
            movieId: createdMovie.id,
          );
        }

        return null;
      } else {
        final message = result['message'] as String? ?? "Unknown error";
        _setError(message);
        return message;
      }
    } catch (e) {
      final errorMsg = 'Failed to create movie: ${e.toString()}';
      _setError(errorMsg);
      return errorMsg;
    } finally {
      _setLoading(false);
    }
  }

  /// Update a movie (admin only)
  Future<String?> updateMovie(Movie movie) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _movieService.updateMovie(
        id: movie.id,
        title: movie.title,
        description: movie.description,
        genre: movie.genre,
        posterUrl: movie.posterUrl,
      );

      if (result['success'] == true) {
        await loadMovies();
        return null;
      } else {
        final message = result['message'] as String? ?? "Unknown error";
        _setError(message);
        return message;
      }
    } catch (e) {
      final errorMsg = 'Failed to update movie: ${e.toString()}';
      _setError(errorMsg);
      return errorMsg;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a movie (admin only)
  Future<bool> deleteMovie(int movieId) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _movieService.deleteMovie(movieId);

      if (result['success'] == true) {
        _movies.removeWhere((movie) => movie.id == movieId);
        _reviews.removeWhere((review) => review.movieId == movieId);
        notifyListeners();
        return true;
      } else {
        _setError(result['message'] as String?);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete movie: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Search movies by title or genre
  List<Movie> searchMovies(String query) {
    if (query.isEmpty) return _movies;
    return _movies
        .where((movie) =>
            movie.title.toLowerCase().contains(query.toLowerCase()) ||
            movie.genre.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  /// Get movies by genre
  List<Movie> getMoviesByGenre(String genre) {
    return _movies.where((movie) => movie.genre == genre).toList();
  }

  /// Get trending movies
  List<Movie> getTrendingMovies({int limit = 5}) {
    final sorted = _movies.toList();
    sorted.sort((a, b) {
      final ratingA = getAverageRatingForMovie(a.id);
      final ratingB = getAverageRatingForMovie(b.id);
      return ratingB.compareTo(ratingA);
    });
    return sorted.take(limit).toList();
  }

  void _recalculateMovieRating(int movieId) {
    final reviews = getReviewsForMovie(movieId);
    if (reviews.isEmpty) return;

    final avgRating =
        reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    final index = _movies.indexWhere((m) => m.id == movieId);
    if (index != -1) {
      final oldMovie = _movies[index];
      _movies[index] = oldMovie.copyWith(rating: avgRating);
      notifyListeners();
    }
  }

  // review functions

  /// Load reviews for a specific movie
  Future<void> loadReviewsForMovie(int movieId) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _reviewService.getReviewsByMovie(movieId);

      if (result['success'] == true) {
        // Update reviews for this movie
        _reviews.removeWhere((r) => r.movieId == movieId);
        _reviews.addAll(result['reviews'] as List<Review>);
        _recalculateMovieRating(movieId);
        notifyListeners();
      } else {
        _setError(result['message'] as String?);
      }
    } catch (e) {
      _setError('Failed to load reviews: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Add a new review
  Future<bool> addReview({
    required int movieId,
    required int userId,
    required int rating,
    String? reviewText,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _reviewService.createReview(
        movieId: movieId,
        userId: userId,
        rating: rating,
        reviewText: reviewText,
      );

      if (result['success'] == true) {
        await loadReviewsForMovie(movieId); // reload reviews for this movie
        return true;
      } else {
        _setError(result['message'] as String?);
        return false;
      }
    } catch (e) {
      _setError('Failed to create review: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get all reviews for a specific movie
  List<Review> getReviewsForMovie(int movieId) {
    return _reviews.where((review) => review.movieId == movieId).toList();
  }

  // Get all reviews of current user
  Future<List<Review>> getUserReviews() async {
    _isLoading = true;
    notifyListeners();

    final userId = await _authService.getUserId();

    // Handle null userId safely
    if (userId == null) {
      _isLoading = false;
      notifyListeners();
      return [];
    }

    final result = await _reviewService.getReviewsByUser(userId);

    if (result['success']) {
      _reviews = result['reviews'];
    } else {
      _reviews = [];
    }

    _isLoading = false;
    notifyListeners();

    return _reviews;
  }

  /// Delete a review
  Future<bool> deleteReview(int reviewId, int movieId) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _reviewService.deleteReview(reviewId);

      if (result['success'] == true) {
        _reviews.removeWhere((review) => review.id == reviewId);
        notifyListeners();
        return true;
      } else {
        _setError(result['message'] as String?);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete review: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get average rating for a movie
  double getAverageRatingForMovie(int movieId) {
    try {
      final movie = _movies.firstWhere((m) => m.id == movieId);
      return movie.rating;
    } catch (e) {
      return 0.0;
    }
  }

  /// Get review count for a movie
  int getReviewCountForMovie(int movieId) {
    return getReviewsForMovie(movieId).length;
  }

  /// Get top rated movies
  List<Movie> getTopRatedMovies({int limit = 5}) {
    final moviesWithRatings = _movies.map((movie) {
      return {
        'movie': movie,
        'rating': getAverageRatingForMovie(movie.id),
      };
    }).toList();

    moviesWithRatings.sort((a, b) {
      final ratingA = a['rating'] as double;
      final ratingB = b['rating'] as double;
      return ratingB.compareTo(ratingA);
    });

    return moviesWithRatings
        .take(limit)
        .map((item) => item['movie'] as Movie)
        .toList();
  }

  /// Clear all data (logout)
  Future<void> clearAllData() async {
    _movies.clear();
    _reviews.clear();
    _error = null;
    await _authService.logout();
    notifyListeners();
  }

  /// Check if user is admin
  Future<bool> isAdmin() async {
    final role = await _authService.getUserRole();
    return role == 'admin';
  }

  /// Get current user ID
  Future<int?> getCurrentUserId() async {
    return await _authService.getUserId();
  }
}
