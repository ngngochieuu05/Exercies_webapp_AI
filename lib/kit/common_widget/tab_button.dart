import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Mục của thanh tab dạng viên thuốc: đang chọn = pill gradient + icon + nhãn, còn lại chỉ icon.
class TabButton extends StatelessWidget {
  final String icon;
  final String selectIcon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  const TabButton(
      {super.key,
      required this.icon,
      required this.selectIcon,
      required this.label,
      required this.isActive,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: isActive ? 16 : 12),
        decoration: BoxDecoration(
            gradient: isActive ? LinearGradient(colors: TColor.primaryG) : null,
            borderRadius: BorderRadius.circular(24)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Image.asset(icon,
              width: 24, height: 24, fit: BoxFit.contain, color: isActive ? TColor.white : TColor.gray),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: isActive
                ? Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(label,
                        style: TextStyle(
                            color: TColor.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  )
                : const SizedBox.shrink(),
          ),
        ]),
      ),
    );
  }
}
