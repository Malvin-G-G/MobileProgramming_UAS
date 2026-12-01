import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/leaderboard/leaderboard_panel.dart';

/// Bubble Liga yang menempel di sisi kanan layar.
/// Ketuk untuk membuka panel peringkat, geser naik-turun untuk memindahkan.
/// Harus diletakkan sebagai anak langsung dari Stack di dalam body Scaffold
/// yang punya endDrawer = LeaderboardDrawer.
class LeaderboardBubble extends ConsumerStatefulWidget {
  const LeaderboardBubble({super.key});

  @override
  ConsumerState<LeaderboardBubble> createState() => _LeaderboardBubbleState();
}

class _LeaderboardBubbleState extends ConsumerState<LeaderboardBubble> {
  static const double _width = 54;
  static const double _height = 68;

  double? _top; //posistioning

  @override
  Widget build(BuildContext context) {
    final rank = ref.watch(myRankProvider);

    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxTop = math.max(0.0, constraints.maxHeight - _height);
          final top = (_top ?? constraints.maxHeight * 0.38)
              .clamp(0.0, maxTop)
              .toDouble();

          return Stack(
            children: [
              Positioned(
                right: 0,
                top: top,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Scaffold.of(context).openEndDrawer(),
                  onVerticalDragUpdate: (d) => setState(
                    () => _top = (top + d.delta.dy).clamp(0.0, maxTop).toDouble(),
                  ),
                  child: Semantics(
                    button: true,
                    label: 'Open Leaderboard',
                    child: _BubbleBody(rank: rank),
                  ),
                ),
              ),
            ],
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
        borderRadius: BorderRadius.horizontal(left: Radius.circular(34)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(-2, 3),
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