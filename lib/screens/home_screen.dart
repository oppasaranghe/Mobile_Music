import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../providers/song_provider.dart';
import '../providers/auth_provider.dart';
import '../models/song_model.dart';
import 'song_screen.dart';
import 'add_edit_song_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good morning";
    if (hour < 17) return "Good afternoon";
    return "Good evening";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SongProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                    slivers: [
                      // Header
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_getGreeting(), style: AppStyles.heading),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline,
                                        color: Colors.white, size: 28),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const AddEditSongScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.settings_outlined,
                                        color: Colors.white, size: 28),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const SettingsScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Recently played grid (nếu có bài)
                      if (provider.songs.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 3.5,
                              ),
                              itemCount: provider.songs.length > 6
                                  ? 6
                                  : provider.songs.length,
                              itemBuilder: (context, index) {
                                final song = provider.songs[index];
                                return _QuickPlayCard(
                                  song: song,
                                  onTap: () async {
                                    await provider.playSong(song);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SongScreen(song: song),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),

                      // Section: Your Songs
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                          child: Text("Your Songs", style: AppStyles.title),
                        ),
                      ),

                      // Horizontal song list
                      if (provider.songs.isNotEmpty)
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 200,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: provider.songs.length,
                              itemBuilder: (context, index) {
                                final song = provider.songs[index];
                                return _SongCard(
                                  song: song,
                                  onTap: () async {
                                    await provider.playSong(song);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SongScreen(song: song),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),

                      // Section: Songs by Genre
                      if (provider.songs.isEmpty)
                        const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(48),
                              child: Column(
                                children: [
                                  Icon(Icons.library_music,
                                      size: 64, color: AppColors.textHint),
                                  SizedBox(height: 16),
                                  Text("No songs yet",
                                      style: AppStyles.bodySecondary),
                                  SizedBox(height: 8),
                                  Text("Tap + to add your first song",
                                      style: AppStyles.caption),
                                ],
                              ),
                            ),
                          ),
                        )
                      else ..._buildGenreGroups(provider),

                      // Bottom padding
                      const SliverToBoxAdapter(
                        child: SizedBox(height: 16),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  List<Widget> _buildGenreGroups(SongProvider provider) {
    // Nhóm bài hát theo thể loại
    final Map<String, List<Song>> songsByGenre = {};
    for (var song in provider.songs) {
      final genre = song.genre.trim().isEmpty ? "Unknown" : song.genre.trim();
      if (!songsByGenre.containsKey(genre)) {
        songsByGenre[genre] = [];
      }
      songsByGenre[genre]!.add(song);
    }

    // Sort the genres alphabetically
    final sortedGenres = songsByGenre.keys.toList()..sort();

    final List<Widget> slivers = [];

    for (var genre in sortedGenres) {
      final genreSongs = songsByGenre[genre]!;

      // Header thể loại
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(genre, style: AppStyles.title),
          ),
        ),
      );

      // Danh sách bài hát trong thể loại đó
      slivers.add(
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final song = genreSongs[index];
              return _SongListTile(
                song: song,
                provider: provider,
              );
            },
            childCount: genreSongs.length,
          ),
        ),
      );
    }

    return slivers;
  }
}

// ============================
// Widgets
// ============================

class _QuickPlayCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const _QuickPlayCard({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  bottomLeft: Radius.circular(6),
                ),
              ),
              child: song.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                        bottomLeft: Radius.circular(6),
                      ),
                      child: song.imageUrl.startsWith('http')
                          ? Image.network(song.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.music_note,
                                  color: AppColors.textHint,
                                  size: 20))
                          : Image.file(File(song.imageUrl),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.music_note,
                                  color: AppColors.textHint,
                                  size: 20)),
                    )
                  : const Icon(Icons.music_note,
                      color: AppColors.textHint, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                song.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SongCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const _SongCard({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: song.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: song.imageUrl.startsWith('http')
                          ? Image.network(song.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.music_note,
                                  color: AppColors.textHint,
                                  size: 50))
                          : Image.file(File(song.imageUrl),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.music_note,
                                  color: AppColors.textHint,
                                  size: 50)),
                    )
                  : const Icon(Icons.music_note,
                      color: AppColors.textHint, size: 50),
            ),
            const SizedBox(height: 8),
            Text(
              song.title,
              style: AppStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              song.artist,
              style: AppStyles.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SongListTile extends StatelessWidget {
  final Song song;
  final SongProvider provider;

  const _SongListTile({required this.song, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isPlaying = provider.currentSong?.id == song.id;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
        ),
        child: song.imageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: song.imageUrl.startsWith('http')
                    ? Image.network(song.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.music_note,
                            color: AppColors.textHint))
                    : Image.file(File(song.imageUrl),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.music_note,
                            color: AppColors.textHint)),
              )
            : const Icon(Icons.music_note, color: AppColors.textHint),
      ),
      title: Text(
        song.title,
        style: TextStyle(
          color: isPlaying ? AppColors.primary : Colors.white,
          fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        song.genre.isNotEmpty ? '${song.artist} • ${song.genre}' : song.artist,
        style: AppStyles.caption,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                color: AppColors.textHint, size: 20),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditSongScreen(song: song),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.textHint, size: 20),
            onPressed: () async {
              final confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Song"),
                  content: const Text("Do you want to delete this song?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                provider.deleteSong(song.id!);
              }
            },
          ),
        ],
      ),
      onTap: () async {
        await provider.playSong(song);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SongScreen(song: song)),
        );
      },
    );
  }
}
