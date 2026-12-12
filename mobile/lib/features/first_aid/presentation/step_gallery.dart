import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/media.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/library.dart';

class StepGallery extends StatefulWidget {
  const StepGallery({required this.step, super.key});
  final ReferenceStep step;
  @override
  State<StepGallery> createState() => _StepGalleryState();
}

class _StepGalleryState extends State<StepGallery> {
  int current = 0;
  final _pictures = <String, Future<Uint8List?>>{};
  @override
  void didUpdateWidget(covariant StepGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.json['id'] != widget.step.json['id'] ||
        oldWidget.step.images.length != widget.step.images.length ||
        oldWidget.step.json['image_layout'] !=
            widget.step.json['image_layout'] ||
        current >= widget.step.images.length) {
      _pictures.clear();
      current = 0;
    }
  }

  Widget picture(Map<String, dynamic> image) {
    final path = image['url'] as String? ?? '';
    final id = image['media_id'] as String? ?? '';
    final valid =
        RegExp(r'^[a-f0-9-]{36}$').hasMatch(id) && path == '/api/v1/media/$id';
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: !valid
            ? unavailable()
            : FutureBuilder<Uint8List?>(
                future: _pictures.putIfAbsent(
                  id,
                  () => context.read<LessonMedia>().read(id),
                ),
                builder: (_, result) {
                  if (result.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final bytes = result.data;
                  if (bytes == null) return unavailable();
                  return Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    cacheWidth: 1200,
                    semanticLabel:
                        image['alt_text'] as String? ?? 'Ảnh hướng dẫn',
                    errorBuilder: (_, _, _) => unavailable(),
                  );
                },
              ),
      ),
    );
  }

  Widget unavailable() => ColoredBox(
    color: context.palette.tint,
    child: const Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Chưa tải được ảnh.\nBạn vẫn có thể đọc hướng dẫn bằng chữ.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
  Widget caption(Map<String, dynamic> image) =>
      (image['caption'] as String? ?? '').isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            image['caption'] as String,
            style: TextStyle(
              fontSize: 14,
              color: context.palette.textSecondary,
            ),
          ),
        );
  @override
  Widget build(BuildContext context) {
    final images = widget.step.images;
    if (images.isEmpty) return const SizedBox.shrink();
    final layout = widget.step.json['image_layout'] as String? ?? 'stacked';
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: layout == 'carousel' && images.length > 1
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: PageView.builder(
                    key: ValueKey('${widget.step.json['id']}-${images.length}'),
                    itemCount: images.length,
                    onPageChanged: (value) => setState(() => current = value),
                    itemBuilder: (_, i) => picture(images[i]),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ảnh ${current + 1}/${images.length} · Vuốt để xem',
                  style: TextStyle(
                    color: context.palette.primary,
                    fontSize: 14,
                  ),
                ),
                caption(images[current]),
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final grid =
                    layout == 'grid' &&
                    constraints.maxWidth >= 260 &&
                    MediaQuery.textScalerOf(context).scale(16) <= 24;
                return Wrap(
                  spacing: 12,
                  runSpacing: 16,
                  children: [
                    for (final image in images)
                      SizedBox(
                        width: grid
                            ? (constraints.maxWidth - 12) / 2
                            : constraints.maxWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [picture(image), caption(image)],
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
