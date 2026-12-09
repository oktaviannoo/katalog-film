import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/genre.dart';
import '../services/notification_service.dart';

class MovieDetailPage extends StatelessWidget {
  final Movie movie;

  const MovieDetailPage({super.key, required this.movie});

  // Mengubah list ID genre menjadi list nama genre
  List<String> _getGenreNames() {
    return movie.genreIds.map((id) {
      final found = movieGenres.firstWhere(
            (g) => g.id == id,
        orElse: () => const Genre(id: 0, name: ''),
      );
      return found.name;
    }).where((name) => name.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final genres = _getGenreNames();

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Backdrop dengan Gradasi Gelap
            Stack(
              children: [
                Image.network(
                  movie.backdropPath,
                  width: double.infinity,
                  height: 260,
                  fit: BoxFit.cover,
                ),
                Container(
                  height: 260,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0xFF121212),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Informasi Detail Film
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster Kecil di Samping Judul
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          movie.posterPath,
                          width: 100,
                          height: 150,
                          fit: BoxFit.cover,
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
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  '${movie.voteAverage.toStringAsFixed(1)} / 10',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 16, color: Colors.grey[400]),
                                const SizedBox(width: 6),
                                Text(
                                  'Rilis: ${movie.releaseDate}',
                                  style: TextStyle(color: Colors.grey[300]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Badge Genre Film
                  if (genres.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: genres.map((name) {
                        return Chip(
                          label: Text(
                            name,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          backgroundColor: const Color(0xFF1E1E2C),
                          side: const BorderSide(color: Color(0xFFE50914)),
                        );
                      }).toList(),
                    ),

                  const Divider(height: 28, color: Colors.white24),

                  // Sinopsis
                  const Text(
                    'Sinopsis',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.grey[300],
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 28),

                  // Tombol Notifikasi Pengingat
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.notifications_active, color: Colors.white),
                      label: const Text(
                        'Ingatkan Saya untuk Menonton',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE50914),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        await NotificationService.showNotification(
                          id: movie.id,
                          title: 'Pengingat Watchlist 🎬',
                          body:
                          'Jangan lupa tonton "${movie.title}" (Rating: ${movie.voteAverage.toStringAsFixed(1)})!',
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF1E1E2C),
                              content: Text(
                                'Notifikasi pengingat untuk "${movie.title}" berhasil dikirim!',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}