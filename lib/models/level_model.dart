class Level {
  final int id;
  final bool isUnlocked;
  final bool isCompleted;
  final String? imageUrl; // Foto que el usuario ya usó

  const Level({
    required this.id,
    required this.isUnlocked,
    this.isCompleted = false,
    this.imageUrl,
  });

  factory Level.fromMap(Map<String, dynamic> map) {
    return Level(
      id: map['id'] as int,
      isUnlocked: map['isUnlocked'] as bool,
      isCompleted: map['isCompleted'] as bool? ?? false,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}