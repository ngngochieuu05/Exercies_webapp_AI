import 'package:material_ui/material_ui.dart';
import 'package:exercies_app_vlm/data/food_repository.dart';
import 'food_info_details_view.dart';

List<Map<String, dynamic>> foodCatalog(BuildContext context) => [
  for (final f in FoodRepository.foods.value)
    f.portion(Localizations.localeOf(context).languageCode == 'vi', 100),
];

class MealFoodDetailsView extends StatefulWidget {
  final Map eObj;
  const MealFoodDetailsView({super.key, required this.eObj});
  @override
  State<MealFoodDetailsView> createState() => _MealFoodDetailsViewState();
}
class _MealFoodDetailsViewState extends State<MealFoodDetailsView> {
  String _query = '';
  String? _error;
  bool _loading = true;
  bool get vi => Localizations.localeOf(context).languageCode == 'vi';
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try { await FoodRepository.load(); }
    catch (_) { _error = 'Không tải được danh mục món ăn / Could not load food catalog'; }
    if (mounted) setState(() => _loading = false);
  }
  @override
  Widget build(BuildContext context) {
    final rows = foodCatalog(context).where((f) => '${f['name']}'.toLowerCase().contains(_query.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: Text('${widget.eObj['name']}')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : _error != null
        ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!), TextButton(onPressed: _load, child: Text(vi ? 'Thử lại' : 'Retry'))]))
        : Column(children: [
          Padding(padding: const EdgeInsets.all(16), child: TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: vi ? 'Tìm món ăn' : 'Search foods'),
            onChanged: (s) => setState(() => _query = s))),
          Text(vi ? 'USDA • Dinh dưỡng trên 100 g • Ảnh minh họa' : 'USDA • Nutrition per 100 g • Illustrations'),
          Expanded(child: rows.isEmpty ? Center(child: Text(vi ? 'Không có món phù hợp' : 'No matching foods')) : ListView.builder(
            itemCount: rows.length, itemBuilder: (context, i) {
              final f = rows[i];
              return ListTile(leading: Image.asset(f['image'], width: 48, errorBuilder: (_, _, _) => const Icon(Icons.restaurant)),
                title: Text(f['name']), subtitle: Text('${f['kcal']} / 100 g'), trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FoodInfoDetailsView(dObj: f, mObj: widget.eObj))));
            })),
        ]));
  }
}
