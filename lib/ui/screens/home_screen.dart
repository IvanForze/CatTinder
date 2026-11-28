import 'package:cattinder/state/breeds_controller.dart';
import 'package:cattinder/state/swipe_controller.dart';
import 'package:cattinder/ui/screens/breeds_screen.dart';
import 'package:cattinder/ui/screens/swipe_screen.dart';
import 'package:cattinder/ui/widgets/common/floating_pill_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  final SwipeController swipeController;
  final BreedsController breedsController;

  const HomeScreen({
    super.key,
    required this.swipeController,
    required this.breedsController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onTabSelected(int index) {
    if (index == 1) {
      widget.breedsController.loadBreeds();
    }
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              SwipeScreen(swipeController: widget.swipeController),
              BreedsScreen(breedsController: widget.breedsController),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FloatingPillTabBar(
        selectedIndex: _selectedIndex,
        onSelected: _onTabSelected,
      ),
    );
  }
}
