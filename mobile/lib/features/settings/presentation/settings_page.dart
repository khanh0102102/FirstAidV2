import '../../../core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'content_update_cubit.dart';
import '../domain/appearance.dart';
import 'appearance_cubit.dart';
import '../../first_aid/presentation/quick_aid_pages.dart';
import '../../../core/widgets/feature_widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const FeatureAppBar('Cài đặt và dữ liệu'),
    body: BlocBuilder<ContentUpdateCubit, ContentState>(
      builder: (context, state) {
        final busy =
            state.status == UpdateStatus.updating ||
            state.status == UpdateStatus.loading;
        final (title, message) = switch (state.status) {
          UpdateStatus.updating => (
            'Đang tải bản cập nhật…',
            'Giữ ứng dụng mở. Bộ hiện tại vẫn được giữ nguyên.',
          ),
          UpdateStatus.success => (
            'Cập nhật thành công',
            'Bộ nội dung mới đã được lưu trên thiết bị.',
          ),
          UpdateStatus.unchanged => (
            'Đã là bản mới nhất',
            'Bạn đang sử dụng phiên bản mới nhất từ máy chủ.',
          ),
          UpdateStatus.failed => (
            'Cập nhật chưa thành công',
            state.message ?? 'Hãy thử lại khi có mạng.',
          ),
          UpdateStatus.loading => (
            'Đang đọc dữ liệu…',
            'Đang mở bộ nội dung trên thiết bị.',
          ),
          UpdateStatus.idle => (
            'Tra cứu ngoại tuyến',
            'Bài hướng dẫn và nguồn đã lưu có thể đọc khi không có mạng.',
          ),
        };
        return ListView(
          padding: pagePadding,
          children: [
            const FeatureHeader(
              'Dữ liệu ngoại tuyến',
              icon: Icons.cloud_done_outlined,
            ),
            sectionGap,
            AidCard(
              'Bộ nội dung trên thiết bị',
              'Phiên bản: ${state.version ?? 'Đang đọc…'}\nNgày phát hành: ${displayDate(state.generatedAt)}\nNgày tải: ${state.downloadedAt == null ? 'Đi kèm ứng dụng' : displayDate(state.downloadedAt)}\n${state.library?.categories.length ?? 0} nhóm • ${state.library?.articles.length ?? 0} bài',
              color: context.palette.tint,
            ),
            sectionGap,
            StatusCard(
              title,
              message,
              warning: state.status == UpdateStatus.failed,
              loading: busy,
            ),
            sectionGap,
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: busy
                    ? null
                    : () => state.library == null
                          ? context.read<ContentUpdateCubit>().load()
                          : context.read<ContentUpdateCubit>().update(),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    state.status == UpdateStatus.failed
                        ? 'Thử lại'
                        : busy
                        ? 'Đang xử lý…'
                        : 'Kiểm tra cập nhật',
                  ),
                ),
              ),
            ),
            sectionGap,
            if (state.library?.articles.any((a) => !a.isPublic) ?? false) ...[
              const StatusCard(
                'Nội dung đang rà soát',
                'Bản phát triển có các bài tham khảo chưa được duyệt để phát hành.',
                warning: true,
              ),
              sectionGap,
            ],
            const _AppearanceSettings(),
            sectionGap,
            const AidCard(
              'Thông tin ứng dụng',
              'FirstAid V2 • Phiên bản 2.0.0\nĐồ án môn học: kiến thức sơ cứu cho người lớn và trẻ em.\nNội dung được biên soạn, đối chiếu tài liệu; không có thẩm định y khoa độc lập.',
            ),
          ],
        );
      },
    ),
  );
}

class _AppearanceSettings extends StatelessWidget {
  const _AppearanceSettings();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Giao diện', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in const [
                (Appearance.system, 'Hệ thống'),
                (Appearance.light, 'Sáng'),
                (Appearance.dark, 'Tối'),
              ])
                ChoiceChip(
                  label: Text(option.$2),
                  selected: context.watch<AppearanceCubit>().state == option.$1,
                  onSelected: (_) async {
                    final saved = await context.read<AppearanceCubit>().choose(
                      option.$1,
                    );
                    if (!saved && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Không thể lưu lựa chọn trên thiết bị.',
                          ),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
