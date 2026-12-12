import 'package:flutter/material.dart';
import '../domain/lesson_scan.dart';

class ScanButton extends StatefulWidget {
  const ScanButton({
    super.key,
    required this.scanner,
    required this.titles,
    required this.onSelected,
  });
  final LessonScanner scanner;
  final List<String> titles;
  final ValueChanged<String> onSelected;
  @override
  State<ScanButton> createState() => _ScanButtonState();
}

class _ScanButtonState extends State<ScanButton> {
  bool busy = false;
  int request = 0;

  Future<void> scan() async {
    final current = ++request;
    if (busy) {
      setState(() => busy = false);
      return;
    }
    setState(() => busy = true);
    try {
      final matches = await ScanLessonTitles(widget.scanner)(widget.titles);
      if (!mounted || current != request || matches == null) return;
      if (matches.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không thấy tên bài trong thư viện. Thử ảnh rõ hơn hoặc nhập từ khóa.',
            ),
          ),
        );
        return;
      }
      // Stop animating as soon as recognition finishes, including behind the modal.
      setState(() => busy = false);
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Chọn tên bài để tìm'),
          children: [
            for (final title in matches)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, title),
                child: Text(title),
              ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ],
        ),
      );
      if (mounted &&
          current == request &&
          choice != null &&
          widget.titles.contains(choice)) {
        widget.onSelected(choice);
      }
    } catch (_) {
      if (mounted && current == request) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Chưa đọc được ảnh. Dùng JPEG hoặc PNG tối đa 5 MiB, hoặc nhập từ khóa.',
            ),
          ),
        );
      }
    } finally {
      if (mounted && current == request && busy) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: busy ? 'Hủy quét' : 'Quét tên bài từ ảnh trên thiết bị',
    onPressed: scan,
    icon: busy
        ? const SizedBox.square(
            dimension: 24,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(strokeWidth: 2),
                Icon(Icons.close, size: 16),
              ],
            ),
          )
        : const Icon(Icons.document_scanner_outlined),
  );
}
