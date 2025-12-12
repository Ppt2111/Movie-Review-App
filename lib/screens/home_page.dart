import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/movie_provider.dart';
import '../services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _authService = AuthService();
  String? _userRole;
  String? _selectedGenre; // Track selected genre

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final role = await _authService.getUserRole();
    if (mounted) {
      setState(() {
        _userRole = role;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);

    // Select filtered movie list
    final movies = _selectedGenre == null
        ? movieProvider.movies
        : _selectedGenre == 'Top Rated'
            ? movieProvider.getTrendingMovies()
            : movieProvider.getMoviesByGenre(_selectedGenre!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Film Reviews'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          if (_userRole == 'admin')
            IconButton(
              onPressed: () => context.push('/admin/movies'),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          IconButton(
            onPressed: () {
              _authService.logout();
              context.pushReplacement('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Featured Movies Carousel
            SizedBox(
              height: 200,
              child: PageView.builder(
                itemCount: movieProvider.movies.isEmpty
                    ? 1
                    : movieProvider.movies.length,
                itemBuilder: (context, index) {
                  if (movieProvider.movies.isEmpty) {
                    return Center(
                      child: Card(
                        child: Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Text('No movies available'),
                          ),
                        ),
                      ),
                    );
                  }
                  final movie = movieProvider.movies[index];
                  return GestureDetector(
                    onTap: () => context.push('/movie/${movie.id}'),
                    child: Card(
                      margin: const EdgeInsets.all(8),
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            movie.posterUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.broken_image,
                                  size: 48, color: Colors.grey),
                            ),
                          ),
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color.fromRGBO(0, 0, 0, 0.2),
                                  Color.fromRGBO(0, 0, 0, 0.2),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  movie.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(1, 1),
                                        blurRadius: 4,
                                        color: Colors.black54,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  movie.genre,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Movie Categories
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  CategoryChip(
                    label: 'Top Rated',
                    selected: _selectedGenre == 'Top Rated',
                    onSelected: (selected) {
                      setState(() {
                        _selectedGenre =
                            selected ? 'Top Rated' : null; // toggle filter
                      });
                    },
                  ),
                  CategoryChip(
                    label: 'Action',
                    selected: _selectedGenre == 'Action',
                    onSelected: (selected) {
                      setState(() {
                        _selectedGenre = selected ? 'Action' : null;
                      });
                    },
                  ),
                  CategoryChip(
                    label: 'Documentary',
                    selected: _selectedGenre == 'Documentary',
                    onSelected: (selected) {
                      setState(() {
                        _selectedGenre = selected ? 'Documentary' : null;
                      });
                    },
                  ),
                  CategoryChip(
                    label: 'Comedy',
                    selected: _selectedGenre == 'Comedy',
                    onSelected: (selected) {
                      setState(() {
                        _selectedGenre = selected ? 'Comedy' : null;
                      });
                    },
                  ),
                  CategoryChip(
                    label: 'Sci-Fi',
                    selected: _selectedGenre == 'Sci-Fi',
                    onSelected: (selected) {
                      setState(() {
                        _selectedGenre = selected ? 'Sci-Fi' : null;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Movies List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: movies.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                            'No movies found. Add some movies to get started!'),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        final avgRating =
                            movieProvider.getAverageRatingForMovie(movie.id);
                        return MovieCard(
                          movie: movie,
                          averageRating: avgRating,
                          onTap: () => context.push('/movie/${movie.id}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// Category Chip Widget
class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const CategoryChip({
    Key? key,
    required this.label,
    required this.selected,
    required this.onSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }
}

// Movie Card Widget
class MovieCard extends StatelessWidget {
  final dynamic movie;
  final double averageRating;
  final VoidCallback onTap;

  const MovieCard({
    Key? key,
    required this.movie,
    required this.averageRating,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  movie.posterUrl,
                  width: 80,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 120,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image,
                        size: 40, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movie.genre,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          averageRating.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
