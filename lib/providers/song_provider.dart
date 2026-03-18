import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/database_service.dart';

class SongProvider extends ChangeNotifier {

  final AudioPlayer _player = AudioPlayer();
  final DatabaseService _dbService = DatabaseService();

  List<Song> _songs = [];
  Song? _currentSong;

  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  bool isLoading = false;

  bool get isPlaying => _player.playing;

  List<Song> get songs => _songs;
  Song? get currentSong => _currentSong;

  SongProvider() {

    _player.positionStream.listen((p) {
      position = p;
      notifyListeners();
    });

    _player.durationStream.listen((d) {
      duration = d ?? Duration.zero;
      notifyListeners();
    });

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        playNext();
      }
    });

    // Load danh sách bài hát từ SQLite khi khởi tạo
    loadSongs();
  }

  // LOAD SONGS từ SQLite
  Future<void> loadSongs() async {
    isLoading = true;
    notifyListeners();

    try {
      _songs = await _dbService.getSongs();
    } catch (e) {
      debugPrint("Load songs error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // ADD SONG → lưu vào SQLite
  Future<void> addSong(
    String title,
    String artist,
    String url, {
    String imageUrl = "",
    String genre = "",
  }) async {

    final newSong = Song(
      title: title,
      artist: artist,
      url: url,
      imageUrl: imageUrl,
      genre: genre,
    );

    // Insert vào SQLite và lấy id tự sinh
    final id = await _dbService.insertSong(newSong);

    // Thêm vào list với id từ SQLite
    _songs.insert(0, newSong.copyWith(id: id));

    notifyListeners();
  }

  // PLAY SONG
  Future<void> playSong(Song song) async {

    if (_currentSong?.id == song.id) return;

    _currentSong = song;

    try {
      if (song.url.startsWith("http")) {
        await _player.setUrl(song.url);
      } else {
        await _player.setFilePath(song.url);
      }

      await _player.play();

    } catch (e) {
      debugPrint("Play error: $e");
    }

    notifyListeners();
  }

  // PLAY / PAUSE
  void togglePlay() {

    if (_player.playing) {
      _player.pause();
    } else {
      _player.play();
    }

    notifyListeners();
  }

  // NEXT SONG
  void playNext() {

    if (_songs.isEmpty || _currentSong == null) return;

    int index = _songs.indexWhere((s) => s.id == _currentSong!.id);

    index++;

    if (index >= _songs.length) index = 0;

    playSong(_songs[index]);
  }

  // PREVIOUS SONG
  void playPrevious() {

    if (_songs.isEmpty || _currentSong == null) return;

    int index = _songs.indexWhere((s) => s.id == _currentSong!.id);

    index--;

    if (index < 0) index = _songs.length - 1;

    playSong(_songs[index]);
  }

  // STOP SONG
  Future<void> stopSong() async {
    await _player.stop();
    _currentSong = null;
    position = Duration.zero;
    duration = Duration.zero;
    notifyListeners();
  }

  // SEEK
  void seek(Duration d) {
    _player.seek(d);
  }

  // UPDATE SONG → cập nhật SQLite
  Future<void> updateSong(Song song) async {

    await _dbService.updateSong(song);

    final index = _songs.indexWhere((s) => s.id == song.id);

    if (index != -1) {
      _songs[index] = song;
      notifyListeners();
    }
  }

  // DELETE SONG → xóa khỏi SQLite
  Future<void> deleteSong(int id) async {

    await _dbService.deleteSong(id);

    _songs.removeWhere((s) => s.id == id);

    // nếu xoá đúng bài đang phát
    if (_currentSong?.id == id) {

      await _player.stop();
      _currentSong = null;

      position = Duration.zero;
      duration = Duration.zero;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

}