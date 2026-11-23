import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exercies_app_vlm/core/theme.dart';
import 'package:exercies_app_vlm/ui/floating_nav_bar.dart';

class _Host extends StatefulWidget {
  const _Host();
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int i = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(child: Text('Nội dung $i')),
        bottomNavigationBar: FloatingNavBar(
          selectedIndex: i,
          onSelected: (v) => setState(() => i = v),
          items: const [
            FloatingNavItem(Icons.home, 'Một'),
            FloatingNavItem(Icons.search, 'Hai'),
            FloatingNavItem(Icons.person, 'Ba'),
          ],
        ),
      );
}

void main() {
  for (final (name, theme) in [('sáng', lightTheme), ('tối', darkTheme)]) {
    testWidgets('chọn tab đổi nội dung và nhãn, theme $name', (tester) async {
      await tester.pumpWidget(MaterialApp(theme: theme, home: const _Host()));
      expect(find.text('Nội dung 0'), findsOneWidget);
      expect(find.text('Một'), findsOneWidget);
      expect(find.text('Hai'), findsNothing);

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.text('Nội dung 1'), findsOneWidget);
      expect(find.text('Hai'), findsOneWidget);
      expect(find.text('Một'), findsNothing);
      expect(tester.getSize(find.byIcon(Icons.person).hitTestable()).shortestSide, greaterThan(0));
      expect(tester.takeException(), isNull);
    });
  }
}
