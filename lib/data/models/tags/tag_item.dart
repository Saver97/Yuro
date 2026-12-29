class TagItem {
  final int? id;
  final String name;
  final int count;
  final Map<String, dynamic> i18n;
  const TagItem({this.id, required this.name, this.count = 0, this.i18n = const {}});
  factory TagItem.fromJson(Map<String, dynamic> json) => TagItem(
    id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
    name: '${json['name'] ?? ''}',
    count: json['count'] is int ? json['count'] as int : int.tryParse('${json['count']}') ?? 0,
    i18n: json['i18n'] is Map ? Map<String, dynamic>.from(json['i18n'] as Map) : const {},
  );
  String get displayName {
    for (final locale in const ['zh-cn', 'ja-jp', 'en-us']) {
      final value = i18n[locale];
      if (value is Map && '${value['name'] ?? ''}'.isNotEmpty) return '${value['name']}';
      if (value is String && value.isNotEmpty) return value;
    }
    return name;
  }
}

