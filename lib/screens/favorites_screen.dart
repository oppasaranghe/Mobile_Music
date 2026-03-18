import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../providers/song_provider.dart';
import '../models/song_model.dart';
import 'song_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text("Your Library", style: AppStyles.heading),

              const SizedBox(height: 16),

              // Chips filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(label: "All", selected: true),
                    const SizedBox(width: 8),
                    _FilterChip(label: "Songs", selected: false),
                    const SizedBox(width: 8),
                    _FilterChip(label: "Recently", selected: false),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Consumer<SongProvider>(
                  builder: (context, provider, child) {

                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.songs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.library_music,
                                size: 64, color: AppColors.textHint),
                            const SizedBox(height: 16),
                            Text("No songs in your library",
                                style: AppStyles.bodySecondary),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: provider.songs.length,
                      itemBuilder: (context, index) {
                        final song = provider.songs[index];
                        return _SongTile(song: song);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _FilterChip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _SongTile extends StatelessWidget {
  final Song song;

  const _SongTile({required this.song});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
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
      title: Text(song.title, style: AppStyles.body),
      subtitle: Text(song.artist, style: AppStyles.caption),
      onTap: () async {
        final provider = Provider.of<SongProvider>(context, listen: false);
        await provider.playSong(song);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SongScreen(song: song)),
        );
      },
    );
  }
}
