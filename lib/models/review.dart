class Review {
  final int id;
  final int movieId;
  final int userId;
  final int rating;
  final String reviewText;
  final DateTime? createdAt;
  final String? userEmail; 

  Review({
    required this.id,
    required this.movieId,
    required this.userId,
    required this.rating,
    required this.reviewText,
    this.createdAt,
    this.userEmail,
  });

  // From JSON (from API)
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as int,
      movieId: json['movieId'] as int,
      userId: json['userId'] as int,
      rating: json['rating'] as int,
      reviewText: json['reviewText'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      userEmail: json['userEmail'] as String?,
    );
  }

  // To JSON (for API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movieId': movieId,
      'userId': userId,
      'rating': rating,
      'reviewText': reviewText,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (userEmail != null) 'userEmail': userEmail,
    };
  }

  // Copy with method
  Review copyWith({
    int? id,
    int? movieId,
    int? userId,
    int? rating,
    String? reviewText,
    DateTime? createdAt,
    String? userEmail,
  }) {
    return Review(
      id: id ?? this.id,
      movieId: movieId ?? this.movieId,
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      createdAt: createdAt ?? this.createdAt,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}
