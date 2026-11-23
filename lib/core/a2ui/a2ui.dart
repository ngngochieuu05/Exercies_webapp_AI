import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Renderer A2UI v0.10 tối giản: createSurface / updateComponents với
/// Column, Row, Card, Text(variant), Button(action.event), Divider.
class A2uiSurface {
  final comps = <String, Map<String, dynamic>>{};
  String? surfaceId;

  void process(String msg) {
    final m = jsonDecode(msg) as Map<String, dynamic>;
    final cs = m['createSurface'] as Map?;
    if (cs != null) surfaceId = cs['surfaceId'];
    final uc = m['updateComponents'] as Map?;
    if (uc != null) {
      for (final c in uc['components'] as List) {
        comps[c['id']] = Map<String, dynamic>.from(c as Map);
      }
    }
  }

  bool get hasRoot => comps.containsKey('root');
}

typedef A2uiEvent = void Function(String name, Map<String, dynamic> context);

class A2uiView extends StatelessWidget {
  final A2uiSurface surface;
  final A2uiEvent onEvent;
  const A2uiView({super.key, required this.surface, required this.onEvent});

  @override
  Widget build(BuildContext context) => _node(context, 'root');

  Widget _node(BuildContext context, String id) {
    final c = surface.comps[id];
    if (c == null) return const SizedBox.shrink();
    final t = Theme.of(context);
    List<Widget> kids() => [for (final k in (c['children'] as List? ?? [])) _node(context, '$k')];
    switch (c['component']) {
      case 'Column':
        return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: _cross(c['align']),
            mainAxisAlignment: _main(c['justify']),
            children: kids());
      case 'Row':
        return Row(crossAxisAlignment: _cross(c['align']), mainAxisAlignment: _main(c['justify']), children: kids());
      case 'Card':
        return Card(child: Padding(padding: const EdgeInsets.all(12), child: _node(context, '${c['child']}')));
      case 'Divider':
        return const Divider();
      case 'Text':
        final style = switch (c['variant']) {
          'h1' => t.textTheme.headlineLarge,
          'h2' => t.textTheme.headlineSmall,
          'h3' => t.textTheme.titleLarge,
          'subtitle' => t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          'caption' => t.textTheme.bodySmall,
          _ => t.textTheme.bodyMedium,
        };
        return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text('${c['text'] ?? ''}', style: style));
      case 'Button':
        final ev = (c['action'] as Map?)?['event'] as Map?;
        return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton(
                onPressed: ev == null
                    ? null
                    : () => onEvent('${ev['name']}', Map<String, dynamic>.from((ev['context'] as Map?) ?? {})),
                child: Text('${c['text'] ?? ''}')));
      default:
        return const SizedBox.shrink();
    }
  }

  CrossAxisAlignment _cross(Object? a) => switch (a) {
        'center' => CrossAxisAlignment.center,
        'end' => CrossAxisAlignment.end,
        'start' => CrossAxisAlignment.start,
        _ => CrossAxisAlignment.stretch,
      };

  MainAxisAlignment _main(Object? j) => switch (j) {
        'center' => MainAxisAlignment.center,
        'end' => MainAxisAlignment.end,
        'spaceBetween' => MainAxisAlignment.spaceBetween,
        _ => MainAxisAlignment.start,
      };
}
