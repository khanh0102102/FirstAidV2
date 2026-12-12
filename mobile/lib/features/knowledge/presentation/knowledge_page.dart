import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../first_aid/domain/library.dart';
import '../../first_aid/presentation/quick_aid_pages.dart';
import '../../first_aid/presentation/reference_article_view.dart';
import '../../settings/presentation/content_update_cubit.dart';
import '../../../core/widgets/feature_widgets.dart';
import 'lesson_card.dart';
import '../domain/lesson_scan.dart';
import 'scan_button.dart';
export '../../first_aid/domain/search.dart' show searchArticles;

const knowledgeGroups = {
  'CIRCULATION': 'Tuần hoàn & hô hấp',
  'TRAUMA': 'Chấn thương',
  'ENVIRONMENT': 'Môi trường',
  'OTHER': 'Tình huống khác',
};

class KnowledgePage extends StatefulWidget {
  const KnowledgePage({this.onSettings, super.key});
  final VoidCallback? onSettings;
  @override
  State<KnowledgePage> createState() => _KnowledgePageState();
}

class _KnowledgePageState extends State<KnowledgePage> {
  final search = TextEditingController();
  String? age, group;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: FeatureAppBar('Kiến thức', onSettings: widget.onSettings),
    body: BlocBuilder<ContentUpdateCubit, ContentState>(
      buildWhen: (a, b) =>
          a.library != b.library || (b.library == null && a.status != b.status),
      builder: (context, state) {
        final library = state.library;
        final scanner = context.read<LessonScanner?>();
        final articles = library == null
            ? <ReferenceArticle>[]
            : searchArticles(library, search.text, age: age, group: group);
        final header = <Widget>[
          const Text(
            'Thư viện sơ cứu',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: -.7,
            ),
          ),
          sectionGap,
          TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Tìm bài sơ cứu…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: search.text.isEmpty
                  ? scanner != null && scanner.available && library != null
                        ? ScanButton(
                            scanner: scanner,
                            titles: library.articles
                                .map((a) => a.title)
                                .toList(),
                            onSelected: (title) => setState(() {
                              search.text = title;
                              age = null;
                              group = null;
                            }),
                          )
                        : null
                  : IconButton(
                      tooltip: 'Xóa tìm kiếm',
                      onPressed: () => setState(search.clear),
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          sectionGap,
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final filter in [
                (null, 'Tất cả'),
                ('ADULT', 'Người lớn'),
                ('CHILD', 'Trẻ em'),
              ])
                ChoiceChip(
                  label: Text(filter.$2),
                  selected: age == filter.$1,
                  onSelected: (_) => setState(() => age = filter.$1),
                ),
            ],
          ),
          sectionGap,
          if (library == null)
            StatusCard(
              state.status == UpdateStatus.loading
                  ? 'Đang tải kiến thức…'
                  : 'Không tải được kiến thức',
              'Các bài trên thiết bị sẽ hiển thị tại đây.',
              loading: state.status == UpdateStatus.loading,
              action: state.status == UpdateStatus.failed ? 'Thử lại' : null,
              onAction: () => context.read<ContentUpdateCubit>().load(),
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final entry in knowledgeGroups.entries)
                  FilterChip(
                    label: Text(entry.value),
                    selected: group == entry.key,
                    onSelected: (selected) =>
                        setState(() => group = selected ? entry.key : null),
                  ),
              ],
            ),
            sectionGap,
            Text(
              '${articles.length} bài hướng dẫn',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            sectionGap,
            if (articles.isEmpty)
              StatusCard(
                'Không tìm thấy kết quả',
                'Thử từ khóa khác hoặc bỏ bộ lọc để xem toàn bộ bài.',
                action: 'Xem tất cả',
                onAction: () => setState(() {
                  search.clear();
                  age = null;
                  group = null;
                }),
              ),
          ],
        ];
        return ListView.builder(
          padding: pagePadding,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          key: const PageStorageKey('knowledge'),
          itemCount: header.length + articles.length,
          itemBuilder: (context, i) {
            if (i < header.length) return header[i];
            final article = articles[i - header.length];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: LessonCard(
                article: article,
                onTap: () => openPage(
                  context,
                  ReferenceArticleView(
                    article: article,
                    library: library!,
                    initialLearn: true,
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
