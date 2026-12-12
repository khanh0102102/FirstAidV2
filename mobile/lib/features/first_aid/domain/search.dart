import 'library.dart';

const situations = [
  'Bất tỉnh / không đáp ứng',
  'Ngừng tim • CPR / AED',
  'Hóc dị vật',
  'Đuối nước',
  'Chảy máu ngoài',
  'Vết thương nhỏ / trầy xước',
  'Chảy máu cam',
  'Nghi gãy xương',
  'Bong gân / trật khớp',
  'Chấn thương đầu, cổ, cột sống',
  'Bỏng',
  'Điện giật',
  'Say nóng / sốc nhiệt',
  'Nghi đột quỵ',
  'Co giật',
  'Dị ứng nặng / phản vệ',
  'Nghi ngộ độc',
  'Động vật cắn / côn trùng đốt',
];

String searchKey(String value) {
  const groups = [
    'àáạảãâầấậẩẫăằắặẳẵ',
    'èéẹẻẽêềếệểễ',
    'ìíịỉĩ',
    'òóọỏõôồốộổỗơờớợởỡ',
    'ùúụủũưừứựửữ',
    'ỳýỵỷỹ',
    'đ',
  ];
  var result = value.toLowerCase();
  for (var i = 0; i < groups.length; i++) {
    for (final rune in groups[i].runes) {
      result = result.replaceAll(String.fromCharCode(rune), 'aeiouyd'[i]);
    }
  }
  return result;
}

final _searchText = Expando<String>();
List<ReferenceArticle> searchArticles(
  ReferenceLibrary library,
  String query, {
  String? age,
  String? group,
}) {
  final words = searchKey(
    query.trim(),
  ).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList(growable: false);
  final matches = library.articles
      .where((a) {
        final category = library.categories[a.categoryCode]!;
        if (age != null && a.ageGroup != age && a.ageGroup != 'ALL') {
          return false;
        }
        if (group != null && category.json['group_code'] != group) return false;
        final haystack = _searchText[a] ??= searchKey(
          '${a.title} ${a.summary} ${category.name} ${(category.json['keywords'] as List).join(' ')}',
        );
        return words.every(haystack.contains);
      })
      .toList(growable: false);
  final order = {
    for (final (index, article) in library.articles.indexed) article.id: index,
  };
  matches.sort((a, b) {
    final category = a.categoryCode.compareTo(b.categoryCode);
    return category != 0 ? category : order[a.id]!.compareTo(order[b.id]!);
  });
  return matches;
}
