import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/movie_provider.dart';

class MovieDetailPage extends StatefulWidget {
  final int movieId;

  const MovieDetailPage({Key? key, required this.movieId}) : super(key: key);

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      movieProvider.loadReviewsForMovie(widget.movieId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);
    final movie = movieProvider.getMovieById(widget.movieId);
    final reviews = movieProvider.getReviewsForMovie(widget.movieId);
    final avgRating = movieProvider.getAverageRatingForMovie(widget.movieId);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (movie == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Movie Detail')),
        body: const Center(child: Text('Movie not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Movie Detail'),
      ),
      body: Column(
        children: [
          // Movie Info
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.primaryContainer, // adaptive background
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Genre: ${movie.genre}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.star, color: theme.colorScheme.secondary), // adaptive icon color
                    const SizedBox(width: 8),
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  movie.description,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Reviews Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reviews (${reviews.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: () => context.push('/addReview/${widget.movieId}'),
                  child: const Text('Add Review'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Reviews List
          Expanded(
            child: reviews.isEmpty
                ? const Center(
                    child: Text('No reviews yet. Be the first to review!'))
                : ListView.builder(
                    itemCount: reviews.length,
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return ReviewCard(review: review);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final dynamic review;

  const ReviewCard({Key? key, required this.review}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  Icons.star,
                  size: 16,
                  color:
                      index < review.rating ? Colors.amber : Colors.grey[300],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              review.reviewText,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
