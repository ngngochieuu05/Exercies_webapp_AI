import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../core/theme.dart';

export 'settings_buttons.dart';

/// Widget dùng chung phong cách "neon sports"; màu lấy từ theme (sáng/tối).

/// Thẻ nền theo theme, viền mảnh, tùy chọn bấm.
class NeonCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  const NeonCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.fit.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: context.fit.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Nút gradient lime -> cyan. [onPressed] null = vô hiệu.
class GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final IconData? icon;
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final on = onPressed != null;
    final f = context.fit;
    return Opacity(
      opacity: on ? 1 : 0.45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: f.gradient),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: f.onGradient, fontWeight: FontWeight.w700),
              child: IconTheme(
                data: IconThemeData(color: f.onGradient, size: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip lọc dạng viên thuốc, chọn = nền lime (chữ tối ở cả hai theme).
class NeonChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const NeonChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final f = context.fit;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? electricLime : f.cardAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? electricLime : f.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? f.onGradient : f.text,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Placeholder ảnh bài tập (khi chưa có ảnh/lỗi tải).
class ImagePlaceholder extends StatelessWidget {
  final double size;
  final IconData icon;
  const ImagePlaceholder({
    super.key,
    this.size = 72,
    this.icon = Icons.fitness_center,
  });

  @override
  Widget build(BuildContext context) {
    final f = context.fit;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [f.cardAlt, f.card],
        ),
        border: Border.all(color: f.border),
      ),
      child: Icon(
        icon,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
        size: size * 0.42,
      ),
    );
  }
}

/// Khối xương loading nhấp nháy.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  const SkeletonBox({super.key, this.width, this.height = 16});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat(reverse: true);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (_, _) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Color.lerp(context.fit.card, context.fit.cardAlt, c.value),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}

/// Danh sách thẻ xương khi đang tải.
class SkeletonList extends StatelessWidget {
  final int count;
  const SkeletonList({super.key, this.count = 6});

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    itemCount: count,
    separatorBuilder: (_, _) => const SizedBox(height: 12),
    itemBuilder: (_, _) => const NeonCard(
      child: Row(
        children: [
          SkeletonBox(width: 72, height: 72),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 16),
                SizedBox(height: 10),
                SkeletonBox(width: 120, height: 12),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Thông báo lỗi / trống có icon và nút thử lại tùy chọn.
class StateMessage extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isError;
  final VoidCallback? onRetry;
  final String? retryLabel;
  const StateMessage({
    super.key,
    required this.text,
    this.icon = Icons.search_off,
    this.isError = false,
    this.onRetry,
    this.retryLabel,
  });

  @override
  Widget build(BuildContext context) {
    final f = context.fit;
    final c = isError ? f.danger : f.muted;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: c),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: TextStyle(color: c)),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              GradientButton(
                onPressed: onRetry,
                icon: Icons.refresh,
                child: Text(retryLabel ?? context.l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tiêu đề màn hình lớn + phụ đề.
class ScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const ScreenHeader(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(fontWeight: FontWeight.w800, color: context.fit.text),
      ),
      if (subtitle != null)
        Text(subtitle!, style: TextStyle(color: context.fit.muted, fontSize: 13)),
    ],
  );
}
