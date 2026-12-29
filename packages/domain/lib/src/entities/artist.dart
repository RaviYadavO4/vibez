class Artist {
  final String id;
  final String name;
  final String avatarUrl;
  final String bio;

  const Artist({
    required this.id,
    required this.name,
    required this.avatarUrl,
    this.bio = '',
  });
}
