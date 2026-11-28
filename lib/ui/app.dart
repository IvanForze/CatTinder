import 'package:cattinder/state/swipe_controller.dart';
import 'package:cattinder/ui/swipe_screen.dart';
import 'package:material_ui/material_ui.dart';

class CatTinderApp extends StatelessWidget {
  final SwipeController swipeController;

  const CatTinderApp({super.key, required this.swipeController});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CatTinder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: SwipeScreen(swipeController: swipeController),
    );
  }
}
