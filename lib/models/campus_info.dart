/// Model data informasi kampus (BAB 8 - API/Data Extension v1.1).
///
/// Satu model dipakai untuk dua bentuk JSON:
/// - local JSON buatan sendiri : {id, category, title, description}
/// - REST API JSONPlaceholder  : {userId, id, title, body}
/// Field `description` pada local JSON dan field `body` pada API
/// sama-sama dipetakan ke [description].
class CampusInfo {
  final int id;
  final String title;
  final String description;
  final String category;

  const CampusInfo({
    required this.id,
    required this.title,
    required this.description,
    this.category = 'Umum',
  });

  factory CampusInfo.fromJson(Map<String, dynamic> json) {
    final rawDescription = json['description'] ?? json['body'] ?? '';
    return CampusInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString().trim(),
      description:
          rawDescription.toString().replaceAll('\n', ' ').trim(),
      category: (json['category'] ?? 'Umum').toString(),
    );
  }
}
