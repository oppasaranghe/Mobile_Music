import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../providers/song_provider.dart';
import '../models/song_model.dart';
import 'song_screen.dart';

class CategorySongsScreen extends StatelessWidget {
  final String genre;
  final Color color;

  const CategorySongsScreen({
    super.key,
    required this.genre,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: color,
        title: Text(genre, style: AppStyles.heading.copyWith(fontSize: 24)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<SongProvider>(
        builder: (context, provider, child) {
          // Filter songs by genre (case-insensitive)
          final filteredSongs = provider.songs.where((song) {
            final songGenre = song.genre.trim().toLowerCase();
            final targetGenre = genre.trim().toLowerCase();
            return songGenre == targetGenre;
          }).toList();

          if (filteredSongs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.music_note, size: 64, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text("No $genre songs yet", style: AppStyles.bodySecondary),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 16, bottom: 80),
            itemCount: filteredSongs.length,
            itemBuilder: (context, index) {
              final song = filteredSongs[index];
              final isPlaying = provider.currentSong?.id == song.id;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: song.imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: song.imageUrl.startsWith('http')
                              ? Image.network(song.imageUrl, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.music_note, color: AppColors.textHint))
                              : Image.file(File(song.imageUrl), fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.music_note, color: AppColors.textHint)),
                        )
                      : const Icon(Icons.music_note, color: AppColors.textHint),
                ),
                title: Text(
                  song.title,
                  style: TextStyle(
                    color: isPlaying ? AppColors.primary : Colors.white,
                    fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(song.artist, style: AppStyles.caption),
                onTap: () async {
                  await provider.playSong(song);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SongScreen(song: song)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
