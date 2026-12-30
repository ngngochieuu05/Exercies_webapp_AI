import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../models/food_repository.dart';

const _photoIds = <int>{
  171477, 169967, 170394, 169704, 173424,
  173944, 173905, 168484, 170894, 175168,
};

const foodPhotoCredits = <int, ({String author, String page})>{
  171477: (author: 'Sarkar Sayantan', page: 'https://commons.wikimedia.org/wiki/File:Pan_grilled_chicken_Breast.jpg'),
  169967: (author: 'Horacio Cambeiro', page: 'https://commons.wikimedia.org/wiki/File:Br%C3%B3coli.jpg'),
  169704: (author: 'Ceeseven', page: 'https://commons.wikimedia.org/wiki/File:Bowl_of_Cooked_Brown_Rice.jpg'),
  168484: (author: 'Baoothersks', page: 'https://commons.wikimedia.org/wiki/File:Khoai_lang_lu%E1%BB%99c.jpg'),
};

class FoodPhoto extends StatelessWidget {
  static final Map<int, Future<Uint8List>> _photos = {};

  final int? foodId;
  final String image;
  final double width;
  final double height;
  final BoxFit fit;

  FoodPhoto({
    super.key,
    required Food food,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
  }) : foodId = food.id, image = food.image;

  const FoodPhoto.fromMeal({
    super.key,
    required this.foodId,
    required this.image,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
  });

  static Future<Uint8List> _load(int id) => _photos.putIfAbsent(id, () async {
    final encoded = await rootBundle.loadString('assets/data/food_photo_$id.b64');
    return base64Decode(encoded.trim());
  });

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Image.asset(
      image,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Icon(Icons.restaurant),
    );
    final id = foodId;
    final photo = id == null || !_photoIds.contains(id)
        ? fallback()
        : FutureBuilder<Uint8List>(
            future: _load(id),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Image.memory(snapshot.data!, width: width, height: height, fit: fit);
              }
              if (snapshot.hasError) return fallback();
              return const ColoredBox(color: Color(0xFFF2F4F7));
            },
          );
    return ClipOval(
      child: SizedBox(width: width, height: height, child: photo),
    );
  }
}
