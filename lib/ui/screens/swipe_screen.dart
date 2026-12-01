import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/state/swipe_controller.dart';
import 'package:cattinder/ui/sheets/cat_details_sheet.dart';
import 'package:cattinder/ui/widgets/common/error_state_view.dart';
import 'package:cattinder/ui/widgets/common/shimmer_skeleton.dart';
import 'package:cattinder/ui/widgets/swipe/cat_swipe_card.dart';
import 'package:cattinder/ui/widgets/swipe/swipe_action_button.dart';
import 'package:cattinder/ui/widgets/swipe/swipe_top_bar.dart';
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
  static const int _precacheAheadCount = 3;

  final CardSwiperController _swiperController = CardSwiperController();
  final ValueNotifier<double> _dragProgress = ValueNotifier<double>(0.0);
  final Set<String> _precachedUrls = {};
  double _pendingDragProgress = 0.0;
  bool _dragUpdateScheduled = false;

  DateTime? _lastButtonTap;
  late int _lastDeckEpoch;
  late int _deckInitialIndex;

  @override
  void initState() {
    super.initState();
    _lastDeckEpoch = widget.swipeController.deckEpoch;
    _deckInitialIndex = widget.swipeController.currentIndex;
    widget.swipeController.addListener(_schedulePrecacheUpcoming);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.swipeController.loadInitial();
      _precacheUpcomingImages();
    });
  }

  @override
  void didUpdateWidget(covariant SwipeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.swipeController != widget.swipeController) {
      oldWidget.swipeController.removeListener(_schedulePrecacheUpcoming);
      widget.swipeController.addListener(_schedulePrecacheUpcoming);
      _schedulePrecacheUpcoming();
    }
  }

  @override
  void dispose() {
    widget.swipeController.removeListener(_schedulePrecacheUpcoming);
    _dragProgress.dispose();
    _swiperController.dispose();
    super.dispose();
  }

  void _schedulePrecacheUpcoming() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheUpcomingImages();
    });
  }

  void _precacheUpcomingImages() {
    final controller = widget.swipeController;
    final cats = controller.cats;
    if (cats.isEmpty || !controller.hasCurrentCat) return;

    if (_precachedUrls.length > 60) {
      _precachedUrls.clear();
    }

    final start = controller.currentIndex;
    final end = math.min(cats.length, start + _precacheAheadCount + 1);
    for (var i = start; i < end; i++) {
      final url = cats[i].url;
      if (_precachedUrls.add(url)) {
        precacheImage(
          CachedNetworkImageProvider(url),
          context,
          onError: (_, _) {
            _precachedUrls.remove(url);
          },
        );
      }
    }
  }

  void _scheduleDragProgress(double progress) {
    final clamped = progress.clamp(-1.0, 1.0);
    if ((clamped - _pendingDragProgress).abs() < 0.005) return;
    _pendingDragProgress = clamped;

    if (_dragUpdateScheduled) return;
    _dragUpdateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dragUpdateScheduled = false;
      if (!mounted) return;
      _dragProgress.value = _pendingDragProgress;
    });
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
    _pendingDragProgress = 0.0;
    _dragProgress.value = 0.0;

    final isLike = direction == CardSwiperDirection.right;
    return widget.swipeController.handleSwipe(
      index: previousIndex,
      isLike: isLike,
    );
  }

  void _openDetails(CatImage catImage) {
    showCatDetailsSheet(context, catImage);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.swipeController;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildContent(context, controller),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SwipeTopBar(likeCount: controller.likeCount),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, SwipeController controller) {
    if ((controller.isLoading || !controller.hasRequestedInitial) &&
        !controller.hasCurrentCat) {
      return const SwipeCardSkeleton();
    }

    final errorMessage = controller.errorMessage;
    if (errorMessage != null && !controller.hasCurrentCat) {
      return ErrorStateView(message: errorMessage, onRetry: controller.retry);
    }

    if (!controller.hasCurrentCat) {
      return ErrorStateView(
        message: 'Котики закончились. Попробуйте загрузить ещё.',
        onRetry: controller.retry,
      );
    }

    if (_lastDeckEpoch != controller.deckEpoch) {
      _lastDeckEpoch = controller.deckEpoch;
      _deckInitialIndex = controller.currentIndex;
      _pendingDragProgress = 0.0;
      _dragProgress.value = 0.0;
    }

    final cats = controller.cats;
    final visibleCards = math.min(2, cats.length);
    final buttonsEnabled = !controller.isLoading;

    return Stack(
      fit: StackFit.expand,
      children: [
        CardSwiper(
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
          backCardOffset: Offset.zero,
          scale: 1.0,
          padding: EdgeInsets.zero,
          onSwipe: _onSwipe,
          cardBuilder:
              (
                context,
                index,
                horizontalThresholdPercentage,
                verticalThresholdPercentage,
              ) {
                final isCurrent = index == controller.currentIndex;
                if (isCurrent) {
                  _scheduleDragProgress(horizontalThresholdPercentage / 100);
                }

                final cat = cats[index];
                return CatSwipeCard(
                  catImage: cat,
                  horizontalThresholdPercentage: horizontalThresholdPercentage,
                  isCurrentCard: isCurrent,
                  onTap: () => _openDetails(cat),
                );
              },
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 20,
          child: ValueListenableBuilder<double>(
            valueListenable: _dragProgress,
            builder: (context, progress, _) {
              final nopeHighlight = (-progress).clamp(0.0, 1.0);
              final likeHighlight = progress.clamp(0.0, 1.0);

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SwipeActionButton(
                    key: const Key('dislike_button'),
                    semanticIdentifier: 'dislike_button',
                    icon: Icons.close_rounded,
                    label: 'Пропустить',
                    iconColor: Colors.white,
                    activeBackgroundColor: Colors.white,
                    activeIconColor: Colors.black,
                    highlightProgress: nopeHighlight,
                    onPressed: buttonsEnabled
                        ? () => _triggerButtonSwipe(CardSwiperDirection.left)
                        : null,
                  ),
                  const SizedBox(width: 28),
                  SwipeActionButton(
                    key: const Key('like_button'),
                    semanticIdentifier: 'like_button',
                    icon: Icons.favorite_rounded,
                    label: 'Лайк',
                    iconColor: const Color(0xFFFF4D67),
                    activeBackgroundColor: const Color(0xFFFF4D67),
                    activeIconColor: Colors.white,
                    highlightProgress: likeHighlight,
                    onPressed: buttonsEnabled
                        ? () => _triggerButtonSwipe(CardSwiperDirection.right)
                        : null,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
