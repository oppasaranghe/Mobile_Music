import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/song_model.dart';
import '../providers/song_provider.dart';

class AddEditSongScreen extends StatefulWidget {
  final Song? song;

  const AddEditSongScreen({super.key, this.song});

  @override
  State<AddEditSongScreen> createState() => _AddEditSongScreenState();
}

class _AddEditSongScreenState extends State<AddEditSongScreen> {

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _artistController;
  late TextEditingController _genreController;

  String? _filePath;
  String? _imagePath;

  bool get isEdit => widget.song != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.song?.title ?? "",
    );

    _artistController = TextEditingController(
      text: widget.song?.artist ?? "",
    );

    _genreController = TextEditingController(
      text: widget.song?.genre ?? "",
    );

    if (widget.song != null) {
      _filePath = widget.song!.url;
      if (widget.song!.imageUrl.isNotEmpty) {
        _imagePath = widget.song!.imageUrl;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  Future<void> _pickAudio() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac'],
      );

      if (result == null) return;

      final path = result.files.single.path;

      if (path == null) return;

      setState(() {
        _filePath = path;
      });
    } catch (e) {
      debugPrint("FilePicker error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot pick audio file")),
      );
    }
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'gif'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _imagePath = result.files.single.path;
        });
      }
    } catch (e) {
      debugPrint("FilePicker error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot pick image file")),
      );
    }
  }

  Future<void> _saveSong() async {
    if (!_formKey.currentState!.validate()) return;

    if (_filePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select audio file")),
      );
      return;
    }

    final provider = context.read<SongProvider>();

    final title = _titleController.text.trim();
    final artist = _artistController.text.trim();
    final genre = _genreController.text.trim();

    if (isEdit) {
      final updatedSong = Song(
        id: widget.song!.id,
        title: title,
        artist: artist,
        url: _filePath!,
        imageUrl: _imagePath ?? "",
        genre: genre,
      );

      await provider.updateSong(updatedSong);
    } else {
      await provider.addSong(title, artist, _filePath!, imageUrl: _imagePath ?? "", genre: genre);
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: Text(isEdit ? "Edit Song" : "Add Song"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Album art placeholder
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(_imagePath!),
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.add_a_photo,
                            size: 60, color: AppColors.textHint),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Title
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: AppStyles.inputDecoration(
                  "Song Title",
                  icon: Icons.title,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Enter title" : null,
              ),

              const SizedBox(height: 16),

              // Artist
              TextFormField(
                controller: _artistController,
                style: const TextStyle(color: Colors.white),
                decoration: AppStyles.inputDecoration(
                  "Artist",
                  icon: Icons.person,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Enter artist" : null,
              ),

              const SizedBox(height: 16),

              // Genre
              TextFormField(
                controller: _genreController,
                style: const TextStyle(color: Colors.white),
                decoration: AppStyles.inputDecoration(
                  "Genre (e.g. Pop, Lofi, Rock)",
                  icon: Icons.category,
                ),
                // Genre is optional, so no validator needed
              ),

              const SizedBox(height: 24),

              // File picker button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(
                    color: _filePath != null
                        ? AppColors.primary
                        : AppColors.textHint,
                  ),
                ),
                icon: Icon(
                  _filePath != null ? Icons.check_circle : Icons.audio_file,
                  color: _filePath != null
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                label: Text(
                  _filePath == null
                      ? "Choose Audio File"
                      : _filePath!.split('/').last,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: _pickAudio,
              ),

              const SizedBox(height: 32),

              // Save button
              ElevatedButton(
                style: AppStyles.primaryButton,
                onPressed: _saveSong,
                child: Text(isEdit ? "UPDATE SONG" : "ADD SONG"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}