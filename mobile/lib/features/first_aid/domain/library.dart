class ReferenceSource {
  ReferenceSource(this.json);
  final Map<String, dynamic> json;
  String get id => json['id'] as String;
  String get title => json['title'] as String;
  String get publisher => json['publisher'] as String;
  int? get year => json['publication_year'] as int?;
  int? get pageCount => json['page_count'] as int?;
  bool get isPdf => json['media_type'] == 'PDF';
}

class ArticleReference {
  ArticleReference(this.json);
  final Map<String, dynamic> json;
  String get sourceId => json['source_id'] as String;
  int? get firstPage => json['page_start'] as int?;
  int? get lastPage => json['page_end'] as int?;
  String get note => json['note'] as String;
}

class ReferenceStep {
  ReferenceStep(this.json);
  final Map<String, dynamic> json;
  int get position => json['position'] as int;
  String get title => json['title'] as String;
  String get instruction => json['instruction'] as String;
  String? get assetKey => json['asset_key'] as String?;
  String? get altText => json['alt_text'] as String?;
  List<Map<String, dynamic>> get images => (json['images'] as List? ?? [])
      .map((image) => Map<String, dynamic>.from(image as Map))
      .toList();
}

class ReferenceArticle {
  ReferenceArticle(this.json);
  final Map<String, dynamic> json;
  String get id => json['id'] as String;
  String get categoryCode => json['category_code'] as String;
  String get variantKey => json['variant_key'] as String;
  String get title => json['title'] as String;
  String get ageGroup => json['age_group'] as String;
  String get scope => json['applies_to'] as String;
  String get summary => json['summary'] as String;
  bool get isPublic =>
      json['status'] == 'PUBLISHED' &&
      json['content_checked'] == true &&
      json['checked_at'] != null;
  String get ageLabel => switch (ageGroup) {
    'ADULT' => 'Người lớn',
    'CHILD' => 'Trẻ em',
    _ => 'Người lớn và trẻ em',
  };
  List<String> texts(String field) => List<String>.from(json[field] as List);
  late final List<ReferenceStep> steps = (json['steps'] as List)
      .map((s) => ReferenceStep(Map<String, dynamic>.from(s as Map)))
      .toList(growable: false);
  late final List<ArticleReference> references = (json['references'] as List)
      .map((r) => ArticleReference(Map<String, dynamic>.from(r as Map)))
      .toList(growable: false);
}

class ReferenceCategory {
  ReferenceCategory(this.json);
  final Map<String, dynamic> json;
  String get id => json['id'] as String;
  String get code => json['code'] as String;
  String get name => json['name'] as String;
}

class ReferenceLibrary {
  ReferenceLibrary(
    this.articles,
    this.sources,
    this.categories,
    this.reviewNotice,
  );
  final List<ReferenceArticle> articles;
  final Map<String, ReferenceSource> sources;
  final Map<String, ReferenceCategory> categories;
  final String reviewNotice;
  List<ReferenceArticle> forCategory(String code) =>
      articles.where((a) => a.categoryCode == code).toList(growable: false);
}
