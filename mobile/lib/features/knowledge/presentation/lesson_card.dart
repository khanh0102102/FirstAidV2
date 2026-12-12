import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../first_aid/domain/library.dart';
import '../../first_aid/presentation/quick_aid_pages.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({required this.article, required this.onTap, super.key});
  final ReferenceArticle article;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(16) > 24;
    final palette = context.palette.dark
        ? (context.palette.accentSoft, context.palette.accentInk)
        : switch (article.categoryCode) {
            'FA01' ||
            'FA02' ||
            'FA03' ||
            'FA04' => (const Color(0xfff7e4df), const Color(0xff853a30)),
            'FA05' ||
            'FA06' ||
            'FA07' ||
            'FA08' ||
            'FA09' ||
            'FA10' => (const Color(0xffdaefea), const Color(0xff176358)),
            'FA11' ||
            'FA12' ||
            'FA13' => (const Color(0xfff7eace), const Color(0xff785315)),
            _ => (context.palette.tint, context.palette.primary),
          };
    final artwork = Container(
      width: large ? double.infinity : 82,
      height: large ? 88 : 96,
      decoration: BoxDecoration(
        color: palette.$1,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: -18,
            right: -14,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 8,
                  color: palette.$2.withValues(alpha: .09),
                ),
              ),
            ),
          ),
          Icon(
            situationIcon(article.categoryCode),
            color: palette.$2,
            size: 38,
          ),
        ],
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${article.ageLabel} · ${article.steps.length} bước',
          style: TextStyle(
            fontSize: 12,
            color: context.palette.accentInk,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          article.title,
          style: const TextStyle(
            fontSize: 17,
            height: 1.4,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          article.summary,
          maxLines: large ? null : 3,
          overflow: large ? null : TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, color: context.palette.textSecondary),
        ),
      ],
    );
    return Material(
      color: context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: large
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [artwork, const SizedBox(height: 16), details],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    artwork,
                    const SizedBox(width: 16),
                    Expanded(child: details),
                  ],
                ),
        ),
      ),
    );
  }
}
