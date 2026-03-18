import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../providers/song_provider.dart';
import '../models/song_model.dart';

class SongScreen extends StatefulWidget {
  final Song song;

  const SongScreen({super.key, required this.song});

  @override
  State<SongScreen> createState() => _SongScreenState();
}

class _SongScreenState extends State<SongScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<SongProvider>(context, listen: false);

    if (provider.currentSong?.id != widget.song.id) {
      provider.playSong(widget.song);
    }

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    if (provider.isPlaying) {
      _rotationController.repeat();
    }
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {

    return Consumer<SongProvider>(
      builder: (context, provider, child) {

        final song = provider.currentSong ?? widget.song;

        final maxDuration =
            provider.duration.inSeconds == 0
                ? 1
                : provider.duration.inSeconds;

        final position =
            provider.position.inSeconds.clamp(0, maxDuration).toDouble();

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.playerGradient,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [

                    // Top bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white, size: 32),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text("NOW PLAYING",
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2)),
                        IconButton(
                          icon: const Icon(Icons.more_vert,
                              color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Album art
                    RotationTransition(
                      turns: _rotationController,
                      child: Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(140),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(140),
                          child: song.imageUrl.isNotEmpty
                              ? (song.imageUrl.startsWith('http')
                                  ? Image.network(
                                      song.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.music_note,
                                              size: 100,
                                              color: AppColors.textHint),
                                    )
                                  : Image.file(
                                      File(song.imageUrl),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.music_note,
                                              size: 100,
                                              color: AppColors.textHint),
                                    ))
                              : const Icon(Icons.music_note,
                                  size: 100, color: AppColors.textHint),
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Song info
                    Column(
                      children: [
                        Text(
                          song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          song.artist,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                        if (song.genre.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              song.genre,
                              style: const TextStyle(
                                color: AppColors.textHint,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Slider
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6),
                        overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14),
                        activeTrackColor: Colors.white,
                        inactiveTrackColor: AppColors.surfaceVariant,
                        thumbColor: Colors.white,
                        overlayColor: Colors.white.withOpacity(0.2),
                      ),
                      child: Slider(
                        min: 0,
                        max: maxDuration.toDouble(),
                        value: position,
                        onChanged: (value) {
                          provider.seek(Duration(seconds: value.toInt()));
                        },
                      ),
                    ),

                    // Time labels
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_format(provider.position),
                              style: AppStyles.caption),
                          Text(_format(provider.duration),
                              style: AppStyles.caption),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [

                        IconButton(
                          icon: const Icon(Icons.shuffle,
                              color: AppColors.textSecondary),
                          iconSize: 24,
                          onPressed: () {},
                        ),

                        IconButton(
                          icon: const Icon(Icons.skip_previous,
                              color: Colors.white),
                          iconSize: 40,
                          onPressed: provider.playPrevious,
                        ),

                        // Play/Pause button
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              provider.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              size: 36,
                              color: Colors.black,
                            ),
                            onPressed: () {
                              provider.togglePlay();
                              if (provider.isPlaying) {
                                _rotationController.repeat();
                              } else {
                                _rotationController.stop();
                              }
                            },
                          ),
                        ),

                        IconButton(
                          icon: const Icon(Icons.skip_next,
                              color: Colors.white),
                          iconSize: 40,
                          onPressed: provider.playNext,
                        ),

                        IconButton(
                          icon: const Icon(Icons.repeat,
                              color: AppColors.textSecondary),
                          iconSize: 24,
                          onPressed: () {},
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }
}