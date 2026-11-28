import 'package:cattinder/services/cat_api_service.dart';
import 'package:cattinder/state/breeds_controller.dart';
import 'package:cattinder/state/swipe_controller.dart';
import 'package:cattinder/ui/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final catApiService = CatApiService();

  final swipeController = SwipeController(catApiService: catApiService);
  final breedsController = BreedsController(catApiService: catApiService);

  runApp(
    CatTinderApp(
      swipeController: swipeController,
      breedsController: breedsController,
    ),
  );
}
