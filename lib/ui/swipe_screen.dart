import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cattinder/models/cat_image.dart';
import 'package:cattinder/state/swipe_controller.dart';
import 'package:cattinder/ui/cat_details_sheet.dart';
import 'package:cattinder/ui/widgets/error_state_view.dart';
import 'package:cattinder/ui/widgets/shimmer_skeleton.dart';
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
  final ValueNotifier<double> _dragProgress = ValueNotifier<double>(0.0);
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.swipeController.loadInitial();
    });
  }

  @override
  void dispose() {
    _dragProgress.dispose();
    _swiperController.dispose();
    super.dispose();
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
                child: _TopOverlayBar(likeCount: controller.likeCount),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, SwipeController controller) {
    if (controller.isLoading && !controller.hasCurrentCat) {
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
                if (index == controller.currentIndex) {
                  _scheduleDragProgress(horizontalThresholdPercentage / 100);
                }

                final cat = cats[index];
                return _CatSwipeCard(
                  catImage: cat,
                  horizontalThresholdPercentage: horizontalThresholdPercentage,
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
                  _GlassCircleButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Пропустить',
                    iconColor: Colors.white,
                    activeBackgroundColor: Colors.white,
                    activeIconColor: Colors.black,
                    highlightProgress: nopeHighlight,
                    onPressed: buttonsEnabled
                        ? () => _triggerButtonSwipe(CardSwiperDirection.left)
                        : null,
                  ),
                  const SizedBox(width: 28),
                  _GlassCircleButton(
                    icon: Icons.favorite_rounded,
                    tooltip: 'Лайк',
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

class _TopOverlayBar extends StatelessWidget {
  final int likeCount;

  const _TopOverlayBar({required this.likeCount});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xAA000000), Colors.transparent],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: const Text(
                      'Кототиндер',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_rounded,
                        color: Color(0xFFFF4D67),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$likeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    final breed = catImage.primaryBreed;
    final breedName = breed?.name ?? 'Порода не указана';
    final origin = breed?.origin;
    final lifeSpan = breed?.lifeSpan;
    final temperament = breed?.temperament;

    final likeProgress = (horizontalThresholdPercentage / 100).clamp(0.0, 1.0);
    final nopeProgress = (-horizontalThresholdPercentage / 100).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: ColoredBox(
          color: const Color(0xFF1A1A1F),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: catImage.url,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 250),
                fadeOutDuration: const Duration(milliseconds: 150),
                placeholder: (context, _) => const CatPhotoShimmer(),
                errorWidget: (context, _, _) => Container(
                  color: const Color(0xFF1C1D21),
                  padding: const EdgeInsets.all(24),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 56,
                        color: Colors.white54,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Не удалось загрузить фото котика',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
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
                      Color(0x99000000),
                      Color(0xE6000000),
                    ],
                    stops: [0.0, 0.48, 0.76, 1.0],
                  ),
                ),
              ),
              if (likeProgress > 0.03)
                _SwipeIconOverlay(
                  progress: likeProgress,
                  icon: Icons.favorite_rounded,
                  backgroundColor: const Color(0xFFFF4D67),
                  iconColor: Colors.white,
                ),
              if (nopeProgress > 0.03)
                _SwipeIconOverlay(
                  progress: nopeProgress,
                  icon: Icons.close_rounded,
                  backgroundColor: Colors.white,
                  iconColor: Colors.black,
                ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 102,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            breedName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          if (origin != null || lifeSpan != null) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                if (origin != null)
                                  _InfoMetaItem(
                                    icon: Icons.public_rounded,
                                    text: origin,
                                  ),
                                if (lifeSpan != null)
                                  _InfoMetaItem(
                                    icon: Icons.favorite_border_rounded,
                                    text: '$lifeSpan лет',
                                  ),
                              ],
                            ),
                          ],
                          if (temperament != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              temperament,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoMetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoMetaItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _SwipeIconOverlay extends StatelessWidget {
  final double progress;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const _SwipeIconOverlay({
    required this.progress,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final eased = Curves.easeOutCubic.transform(progress);
    final scale = 0.65 + (0.4 * eased);

    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: (eased * 0.92).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: backgroundColor.withValues(alpha: 0.9),
              ),
              child: Icon(icon, color: iconColor, size: 46),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color iconColor;
  final Color activeBackgroundColor;
  final Color activeIconColor;
  final double highlightProgress;
  final VoidCallback? onPressed;

  const _GlassCircleButton({
    required this.icon,
    required this.tooltip,
    required this.iconColor,
    required this.activeBackgroundColor,
    required this.activeIconColor,
    required this.highlightProgress,
    required this.onPressed,
  });

  @override
  State<_GlassCircleButton> createState() => _GlassCircleButtonState();
}

class _GlassCircleButtonState extends State<_GlassCircleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 140),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    _pressController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _pressController.reverse();
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: GestureDetector(
        onTapDown: isEnabled ? _handleTapDown : null,
        onTapUp: isEnabled ? _handleTapUp : null,
        onTapCancel: isEnabled ? _handleTapCancel : null,
        child: AnimatedBuilder(
          animation: _pressController,
          builder: (context, _) {
            final combined = math.max(
              widget.highlightProgress,
              _pressController.value,
            );
            final eased = Curves.easeOut.transform(combined);
            final scale = 1.0 + (0.16 * eased);

            final backgroundColor =
                Color.lerp(
                  Colors.black.withValues(alpha: 0.42),
                  widget.activeBackgroundColor,
                  eased,
                ) ??
                Colors.black.withValues(alpha: 0.42);

            final borderColor =
                Color.lerp(
                  Colors.white.withValues(alpha: 0.22),
                  widget.activeBackgroundColor,
                  eased,
                ) ??
                Colors.white.withValues(alpha: 0.22);

            final resolvedIconColor =
                Color.lerp(widget.iconColor, widget.activeIconColor, eased) ??
                widget.iconColor;

            return Opacity(
              opacity: isEnabled ? 1.0 : 0.45,
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: backgroundColor,
                    border: Border.all(color: borderColor, width: 1.2),
                  ),
                  child: Icon(widget.icon, color: resolvedIconColor, size: 30),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
