import '../../first_aid/domain/library.dart';

class Catalogue {
  const Catalogue(
    this.library,
    this.version,
    this.generatedAt,
    this.downloadedAt, [
    this.cloudRevision,
  ]);
  final ReferenceLibrary library;
  final String version, generatedAt;
  final String? downloadedAt;
  final int? cloudRevision;

  void validateSuccessor(Catalogue next) {
    if (cloudRevision != null && (next.cloudRevision ?? 0) <= cloudRevision!) {
      throw const FormatException('Cloud revision went backwards');
    }
    if ((downloadedAt != null || next.cloudRevision != null) &&
        DateTime.parse(
          next.generatedAt,
        ).isBefore(DateTime.parse(generatedAt))) {
      throw const FormatException('Older publication');
    }
    final current = {
      for (final item in library.articles)
        item.id: item.json['content_revision'] as int,
    };
    for (final item in next.library.articles) {
      if ((current[item.id] ?? 0) > (item.json['content_revision'] as int)) {
        throw const FormatException('Older article');
      }
    }
    for (final item in next.library.sources.values) {
      if ((library.sources[item.id]?.json['revision'] as int? ?? 0) >
          (item.json['revision'] as int)) {
        throw const FormatException('Older source');
      }
    }
  }
}

abstract interface class ContentRepository {
  Future<Catalogue> load();
  Future<Catalogue?> refresh(Catalogue before);
}

class LoadContent {
  const LoadContent(this.repository);
  final ContentRepository repository;
  Future<Catalogue> call() => repository.load();
}

class SyncContent {
  const SyncContent(this.repository);
  final ContentRepository repository;
  Future<Catalogue?> call(Catalogue current) => repository.refresh(current);
}
