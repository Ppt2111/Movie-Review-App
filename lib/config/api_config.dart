class ApiConfig {
  // Laptop's IP
  static const String baseUrl = 'http://13.210.112.241:3000/api';

  // Auth endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';

  // Movie endpoints
  static const String movies = '$baseUrl/movies';

  // Review endpoints
  static const String reviews = '$baseUrl/reviews';

  // Timeout duration
  static const Duration timeoutDuration = Duration(seconds: 10);
}
