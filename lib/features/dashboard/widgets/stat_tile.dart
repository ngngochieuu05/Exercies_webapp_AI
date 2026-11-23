import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../ui/ui.dart';

/// Thẻ chỉ số: icon, giá trị lớn, nhãn.
class StatTile extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const StatTile({super.key, required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final f = context.fit;
    return NeonCard(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(color: f.text, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(color: f.muted, fontSize: 12)),
      ]),
    );
  }
}
