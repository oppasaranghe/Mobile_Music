class Song {
  final int? id;
  final String title;
  final String artist;
  final String url;
  final String imageUrl;
  final String genre;

  Song({
    this.id,
    required this.title,
    required this.artist,
    required this.url,
    required this.imageUrl,
    this.genre = "",
  });

  /// Chuyển thành Map để INSERT vào SQLite (không bao gồm id vì AUTOINCREMENT)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artist': artist,
      'url': url,
      'imageUrl': imageUrl,
      'genre': genre,
    };
  }

  /// Tạo Song từ Map lấy từ SQLite (bao gồm id)
  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      artist: map['artist'] as String? ?? '',
      url: map['url'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      genre: map['genre'] as String? ?? '',
    );
  }

  Song copyWith({
    int? id,
    String? title,
    String? artist,
    String? url,
    String? imageUrl,
    String? genre,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      url: url ?? this.url,
      imageUrl: imageUrl ?? this.imageUrl,
      genre: genre ?? this.genre,
    );
  }
}
