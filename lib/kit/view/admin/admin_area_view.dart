import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../../data/session.dart';

/// Dedicated admin route; colors and typography follow the regular kit screens.
class AdminAreaView extends StatelessWidget {
  const AdminAreaView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: TColor.white,
        appBar: AppBar(
          title: const Text('Admin workspace'),
          backgroundColor: TColor.white,
          foregroundColor: TColor.black,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Admin area', style: TextStyle(color: TColor.black, fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Signed in as ${Session.email ?? ''}', style: TextStyle(color: TColor.gray)),
            const SizedBox(height: 24),
            Card(
              color: TColor.card,
              child: const ListTile(
                leading: Icon(Icons.admin_panel_settings),
                title: Text('Admin workspace'),
                subtitle: Text('Add and customize admin features here.'),
              ),
            ),
          ]),
        ),
      );
}
