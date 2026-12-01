import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/leaderboard/leaderboard_panel.dart';

class LeaderboardBubble extends ConsumerStatefulWidget {
  const LeaderboardBubble({super.key, this.active = true});

  final bool active;

  @override
  ConsumerState<LeaderboardBubble> createState() => _LeaderboardBubbleState();
}

class _LeaderboardBubbleState extends ConsumerState<LeaderboardBubble>
    with SingleTickerProviderStateMixin {
  static const double _width = 54;
  static const double _height = 68;

  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  double? _top;

  @override
  void didUpdateWidget(covariant LeaderboardBubble old) {
    super.didUpdateWidget(old);
    if (!widget.active && old.active) _animateTo(0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    _ctrl.animateTo(
      target,
      curve: Curves.easeOutCubic,
      duration: const Duration(milliseconds: 350),
    );
  }

  void _toggle() => _animateTo(_ctrl.value > 0.5 ? 0 : 1);

  void _dragBy(double dx, double panelW) {
    _ctrl.stop();
    _ctrl.value = (_ctrl.value + dx / panelW).clamp(0.0, 1.0);
  }

  void _settle(double velocityX) {
    if (velocityX > 300) {
      _animateTo(1);
    } else if (velocityX < -300) {
      _animateTo(0);
    } else {
      _animateTo(_ctrl.value > 0.5 ? 1 : 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rank = ref.watch(myRankProvider);

    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final panelW = math.min(constraints.maxWidth * 0.9, 400.0);
          final maxTop = math.max(0.0, constraints.maxHeight - _height);
          final top = (_top ?? constraints.maxHeight * 0.38)
              .clamp(0.0, maxTop)
              .toDouble();

          return AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final v = _ctrl.value;
              final isOpen = v > 0.5;

              return PopScope(
                canPop: !isOpen,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) _animateTo(0);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (v > 0)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _animateTo(0),
                          onHorizontalDragUpdate: (d) =>
                              _dragBy(d.delta.dx, panelW),
                          onHorizontalDragEnd: (d) =>
                              _settle(d.primaryVelocity ?? 0),
                          child: ColoredBox(
                            color: Colors.black.withValues(alpha: 0.35 * v),
                          ),
                        ),
                      ),

                    if (v > 0)
                      Positioned(
                        left: panelW * v - panelW,
                        top: 0,
                        bottom: 0,
                        width: panelW,
                        child: GestureDetector(
                          onHorizontalDragUpdate: (d) =>
                              _dragBy(d.delta.dx, panelW),
                          onHorizontalDragEnd: (d) =>
                              _settle(d.primaryVelocity ?? 0),
                          child: Transform(
                            alignment: Alignment.centerRight,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateY(-(1 - v) * 0.9),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Material(
                                    color: AppColors.background,
                                    elevation: 12,
                                    clipBehavior: Clip.antiAlias,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.horizontal(
                                        right: Radius.circular(28),
                                      ),
                                    ),
                                    child: SafeArea(
                                      child: LeaderboardPanel(
                                        onClose: () => _animateTo(0),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                          right: Radius.circular(28),
                                        ),
                                        gradient: LinearGradient(
                                          begin: Alignment.centerRight,
                                          end: Alignment.centerLeft,
                                          colors: [
                                            Colors.black.withValues(
                                              alpha: 0.18 * (1 - v),
                                            ),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    Positioned(
                      left: panelW * v,
                      top: top,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _toggle,
                        onPanStart: (_) => _ctrl.stop(),
                        onPanUpdate: (d) {
                          _dragBy(d.delta.dx, panelW);
                          setState(() {
                            _top = (top + d.delta.dy)
                                .clamp(0.0, maxTop)
                                .toDouble();
                          });
                        },
                        onPanEnd: (d) => _settle(d.velocity.pixelsPerSecond.dx),
                        child: Semantics(
                          button: true,
                          label: isOpen ? 'Close Leaderboard' : 'Open Leaderboard',
                          child: _BubbleBody(rank: rank),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({required this.rank});

  final int? rank;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _LeaderboardBubbleState._width,
      height: _LeaderboardBubbleState._height,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.horizontal(right: Radius.circular(34)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(2, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: AppColors.accent,
            size: 28,
          ),
          const SizedBox(height: 2),
          Text(
            rank == null ? 'Leaderboard' : '#$rank',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}