import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/state/swipe_controller.dart';
import 'package:cattinder/ui/cat_details_screen.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:material_ui/material_ui.dart';

class SwipeScreen extends StatefulWidget {
  final SwipeController swipeController;

  const SwipeScreen({super.key, required this.swipeController});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  static const Duration _buttonSwipeCooldown = Duration(milliseconds: 300);

  final CardSwiperController _swiperController = CardSwiperController();
  DateTime? _lastButtonTap;
  late int _lastDeckEpoch;
  late int _deckInitialIndex;

  @override
  void initState() {
    super.initState();
    _lastDeckEpoch = widget.swipeController.deckEpoch;
    _deckInitialIndex = widget.swipeController.currentIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.swipeController.loadInitial();
    });
  }

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  void _triggerButtonSwipe(CardSwiperDirection direction) {
    final controller = widget.swipeController;
    if (controller.isLoading || !controller.hasCurrentCat) {
      return;
    }

    final now = DateTime.now();
    final lastTap = _lastButtonTap;
    if (lastTap != null && now.difference(lastTap) < _buttonSwipeCooldown) {
      return;
    }
    _lastButtonTap = now;

    _swiperController.swipe(direction);
  }

  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    final isLike = direction == CardSwiperDirection.right;
    return widget.swipeController.handleSwipe(
      index: previousIndex,
      isLike: isLike,
    );
  }

  void _openDetails(CatImage catImage) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CatDetailsScreen(catImage: catImage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.swipeController;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Кототиндер'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Chip(
                  avatar: Icon(
                    Icons.favorite,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  label: Text(
                    '${controller.likeCount}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(child: _buildBody(context, controller)),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, SwipeController controller) {
    if (controller.isLoading && !controller.hasCurrentCat) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Ищем котиков...'),
          ],
        ),
      );
    }

    final errorMessage = controller.errorMessage;
    if (errorMessage != null && !controller.hasCurrentCat) {
      return _ErrorStateView(message: errorMessage, onRetry: controller.retry);
    }

    if (!controller.hasCurrentCat) {
      return _ErrorStateView(
        message: 'Котики закончились. Попробуйте загрузить ещё.',
        onRetry: controller.retry,
      );
    }

    if (_lastDeckEpoch != controller.deckEpoch) {
      _lastDeckEpoch = controller.deckEpoch;
      _deckInitialIndex = controller.currentIndex;
    }

    final cats = controller.cats;
    final visibleCards = math.min(2, cats.length);
    final buttonsEnabled = !controller.isLoading;

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: CardSwiper(
              key: ValueKey(controller.deckEpoch),
              controller: _swiperController,
              cardsCount: cats.length,
              initialIndex: _deckInitialIndex,
              numberOfCardsDisplayed: visibleCards,
              isLoop: false,
              allowedSwipeDirection: const AllowedSwipeDirection.only(
                left: true,
                right: true,
              ),
              backCardOffset: const Offset(0, 24),
              padding: EdgeInsets.zero,
              onSwipe: _onSwipe,
              cardBuilder:
                  (
                    context,
                    index,
                    horizontalThresholdPercentage,
                    verticalThresholdPercentage,
                  ) {
                    final cat = cats[index];
                    return _CatSwipeCard(
                      catImage: cat,
                      horizontalThresholdPercentage:
                          horizontalThresholdPercentage,
                      onTap: () => _openDetails(cat),
                    );
                  },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionCircleButton(
                icon: Icons.close_rounded,
                tooltip: 'Пропустить',
                color: Colors.redAccent,
                onPressed: buttonsEnabled
                    ? () => _triggerButtonSwipe(CardSwiperDirection.left)
                    : null,
              ),
              _ActionCircleButton(
                icon: Icons.favorite_rounded,
                tooltip: 'Лайк',
                color: Colors.green,
                onPressed: buttonsEnabled
                    ? () => _triggerButtonSwipe(CardSwiperDirection.right)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CatSwipeCard extends StatelessWidget {
  final CatImage catImage;
  final int horizontalThresholdPercentage;
  final VoidCallback onTap;

  const _CatSwipeCard({
    required this.catImage,
    required this.horizontalThresholdPercentage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final breed = catImage.primaryBreed;
    final breedName = breed?.name ?? 'Порода не указана';
    final origin = breed?.origin;

    final likeOpacity = (horizontalThresholdPercentage / 100).clamp(0.0, 1.0);
    final nopeOpacity = (-horizontalThresholdPercentage / 100).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: catImage.url,
              fit: BoxFit.cover,
              placeholder: (context, _) => Container(
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, _, _) => Container(
                color: theme.colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.all(24),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image_outlined, size: 56),
                    SizedBox(height: 12),
                    Text(
                      'Не удалось загрузить фото котика',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xCC000000),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),
            if (likeOpacity > 0.05)
              Positioned(
                top: 24,
                left: 24,
                child: Opacity(
                  opacity: likeOpacity,
                  child: const _SwipeStamp(label: 'LIKE', color: Colors.green),
                ),
              ),
            if (nopeOpacity > 0.05)
              Positioned(
                top: 24,
                right: 24,
                child: Opacity(
                  opacity: nopeOpacity,
                  child: const _SwipeStamp(
                    label: 'NOPE',
                    color: Colors.redAccent,
                  ),
                ),
              ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    breedName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (origin != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      origin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'Нажмите на фото, чтобы узнать подробнее',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeStamp extends StatelessWidget {
  final String label;
  final Color color;

  const _SwipeStamp({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 3),
        borderRadius: BorderRadius.circular(10),
        color: Colors.black26,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _ActionCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  const _ActionCircleButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(18),
          backgroundColor: Theme.of(context).colorScheme.surface,
          foregroundColor: color,
          elevation: 4,
        ),
        child: Icon(icon, size: 32),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorStateView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}
