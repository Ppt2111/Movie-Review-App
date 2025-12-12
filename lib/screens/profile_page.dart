import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/review.dart';
import '../services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<List<Review>> _userReviewsFuture = Future.value([]);
  final _authService = AuthService();
  String? userEmail;

  @override
  void initState() {
    super.initState();

    _loadUserInfo();

    // access provider after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      final reviews = await movieProvider.getUserReviews();
      if (mounted) {
        setState(() {
          _userReviewsFuture = Future.value(reviews);
        });
      }
    });
  }

  Future<void> _loadUserInfo() async {
    final email = await _authService.getUserEmail();
    if (mounted) {
      setState(() {
        userEmail = email;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                // Display user email
                userEmail == null
                    ? const CircularProgressIndicator()
                    : Text(
                        userEmail!,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                const SizedBox(height: 4),
                const SizedBox(height: 16),
                // Total Reviews
                FutureBuilder<List<Review>>(
                  future: _userReviewsFuture,
                  builder: (context, snapshot) {
                    final textStyle = Theme.of(context).textTheme.bodySmall;

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Text('Total Reviews: ...', style: textStyle);
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return Text('Total Reviews: 0', style: textStyle);
                    }
                    return Text(
                      'Total Reviews: ${snapshot.data!.length}',
                      style: textStyle,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Your Reviews',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Review>>(
              future: _userReviewsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final userReviews = snapshot.data;
                if (userReviews == null || userReviews.isEmpty) {
                  return const Center(child: Text('No reviews yet'));
                }

                return ListView.builder(
                  itemCount: userReviews.length,
                  itemBuilder: (context, index) {
                    final review = userReviews[index];
                    final movie = movieProvider.getMovieById(review.movieId);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie?.title ?? 'Unknown Movie',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  Icons.star,
                                  size: 16,
                                  color: i < review.rating
                                      ? Colors.amber
                                      : Colors.grey[300],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              review.reviewText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
