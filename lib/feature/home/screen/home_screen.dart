import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/home/screen/extra_screens.dart';
import 'package:uas_duolingo/feature/home/widgets/learning_path.dart';
import 'package:uas_duolingo/feature/home/widgets/stats_header.dart';
import 'package:uas_duolingo/feature/languages/language_select/models/language.dart';
import 'package:uas_duolingo/feature/languages/language_select/providers/language_provider.dart';
import 'package:uas_duolingo/feature/progress/providers/progress_provider.dart';
import 'package:uas_duolingo/feature/profile/screen/profile_screen.dart';
import 'package:uas_duolingo/feature/achievement/widgets/achievement_watcher.dart';
import 'package:uas_duolingo/feature/statistic/statistics_screen.dart';
import 'package:uas_duolingo/feature/leaderboard/leaderboard_bubble.dart';
import 'package:uas_duolingo/feature/leaderboard/leaderboard_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _controller = PageController();
  int _tab = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = languageByCode(ref.watch(selectedLanguageProvider));
    final progress = ref.watch(progressProvider).value;
    final pages = [
      Column(
        children: [
          StatsHeader(
            leading: _LanguageBadge(language: language),
            xp: progress?.xp ?? 0,
            hearts: progress?.hearts ?? 0,
            level: progress?.level ?? 1,
            streak: progress?.currentStreak ?? 0,
            streakActive: progress?.studiedToday ?? false,
          ),
          const Divider(height: 1, color: AppColors.border),
          const Expanded(child: LearningPath()),
        ],
      ),
      const VocabularyScreen(),
      const StatisticsScreen(),
      const ProfileScreen(),
    ];

    final inset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      endDrawer: const LeaderboardDrawer(),
      // Nav bar dibuat sebagai overlay (bukan bottomNavigationBar) supaya area
      // di belakang benjolan transparan dan menampilkan isi halaman.
      body: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: _navBarHeight + inset),
            child: SafeArea(
              bottom: false,
              child: AchievementWatcher(
                child: Stack(
                  children: [
                    PageView(
                      controller: _controller,
                      onPageChanged: (index) => setState(() => _tab = index),
                      children: [
                        for (int i = 0; i < pages.length; i++)
                          _KeepAlivePage(
                            child: _FadePage(
                              controller: _controller,
                              index: i,
                              selected: _tab,
                              child: pages[i],
                            ),
                          ),
                      ],
                    ),
                    const LeaderboardBubble(),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _CircleNavBar(
              controller: _controller,
              selected: _tab,
              onTap: _goTo,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageBadge extends StatelessWidget {
  const _LanguageBadge({required this.language});
  final Language? language;

  @override
  Widget build(BuildContext context) {
    final flag = language?.flag;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        (flag != null && flag.isNotEmpty)
            ? Text(flag, style: const TextStyle(fontSize: 28))
            : const Icon(Icons.public, size: 28),
        const SizedBox(width: 5),
        Text(
          language?.name ?? 'language',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

const _bubbleLight = Color(0xFFB7A6FF);
const _bubbleDark = Color(0xFF8266FF);
const _pressedCircle = Color(0x226C4DF6);

const double _navBarHeight = 64;
const double _navLift = 16;

double _pageOf(PageController controller, int fallback) {
  if (controller.hasClients &&
      controller.position.hasPixels &&
      controller.position.hasContentDimensions) {
    return controller.page ?? fallback.toDouble();
  }
  return fallback.toDouble();
}

/// Menggambar seluruh nav bar sebagai SATU bentuk: bar putih dengan
/// "benjolan" yang bergerak mengikuti tab terpilih (seperti perut ulat yang
/// menelan mangsa). Warna ungu memudar halus sampai putih.
class _NavBarPainter extends CustomPainter {
  const _NavBarPainter({
    required this.centerX,
    required this.motion,
    required this.lift,
  });

  final double centerX;

  /// 0 = diam di tab, 1 = sedang di tengah perpindahan
  final double motion;

  /// tinggi benjolan di atas bar
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final yT = lift; // garis atas bar
    final yTop = 3 * motion; // puncak benjolan (turun sedikit saat bergerak)
    final bw = 56 + 14 * motion; // lebar dasar benjolan (melebar saat bergerak)
    const corner = 24.0;

    final bar = Path()
      ..addRRect(
        RRect.fromLTRBAndCorners(
          0,
          yT,
          w,
          h,
          topLeft: const Radius.circular(corner),
          topRight: const Radius.circular(corner),
        ),
      );

    final hill = Path()
      ..moveTo(centerX - bw, yT + 0.5)
      ..cubicTo(
        centerX - bw * 0.6, yT + 0.5,
        centerX - 36, yTop,
        centerX, yTop,
      )
      ..cubicTo(
        centerX + 36, yTop,
        centerX + bw * 0.6, yT + 0.5,
        centerX + bw, yT + 0.5,
      )
      ..lineTo(centerX + bw, yT + 12)
      ..lineTo(centerX - bw, yT + 12)
      ..close();

    // satu bentuk menyatu (bar + benjolan)
    final shape = Path.combine(PathOperation.union, bar, hill);

    // bayangan lembut
    canvas.drawPath(
      shape.shift(const Offset(0, -4)),
      Paint()
        ..color = const Color(0x1A6C4DF6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // dasar putih
    canvas.drawPath(shape, Paint()..color = Colors.white);

    // ungu gradient yang memudar halus sampai putih
    canvas.drawPath(
      shape,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(centerX, lift + 4),
          66,
          const [
            _bubbleDark,
            _bubbleLight,
            Color(0xFFEDE8FF),
            Colors.white,
          ],
          const [0.0, 0.45, 0.78, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(_NavBarPainter old) =>
      old.centerX != centerX || old.motion != motion || old.lift != lift;
}

class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});
  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _FadePage extends StatelessWidget {
  const _FadePage({
    required this.controller,
    required this.index,
    required this.selected,
    required this.child,
  });
  final PageController controller;
  final int index;
  final int selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final page = _pageOf(controller, selected);
        final distance = (page - index).abs().clamp(0.0, 1.0).toDouble();
        return Opacity(
          opacity: 1 - distance,
          child: Transform.scale(scale: 1 - distance * 0.08, child: child),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _CircleNavBar extends StatefulWidget {
  const _CircleNavBar({
    required this.controller,
    required this.selected,
    required this.onTap,
  });
  final PageController controller;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  State<_CircleNavBar> createState() => _CircleNavBarState();
}

class _CircleNavBarState extends State<_CircleNavBar> {
  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home, 'Learn'),
    _NavItem(Icons.menu_book_outlined, Icons.menu_book, 'Dictionary'),
    _NavItem(Icons.bar_chart_outlined, Icons.bar_chart, 'Stats'),
    _NavItem(Icons.person_outline, Icons.person, 'Profile'),
  ];
  static const double _barHeight = _navBarHeight;
  static const double _lift = _navLift;
  static const double _iconSize = 28;

  int? _pressed;

  Widget _buildCell(int i, double page) {
    final t = (1 - (page - i).abs()).clamp(0.0, 1.0).toDouble();
    final pressed = _pressed == i && t < 0.5;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = i),
      onTapUp: (_) => setState(() => _pressed = null),
      onTapCancel: () => setState(() => _pressed = null),
      onTap: () => widget.onTap(i),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 5,
            child: AnimatedScale(
              scale: pressed ? 1 : 0.4,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              child: AnimatedOpacity(
                opacity: pressed ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: _pressedCircle,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.elliptical(22, 18),
                      topRight: Radius.elliptical(18, 22),
                      bottomRight: Radius.elliptical(22, 16),
                      bottomLeft: Radius.elliptical(16, 22),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            child: Opacity(
              opacity: 1 - t,
              child: Transform.translate(
                offset: Offset(0, -12 * t),
                child: Icon(
                  _items[i].icon,
                  size: 26,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            child: Text(
              _items[i].label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color.lerp(AppColors.textSecondary, AppColors.primary, t),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final page = _pageOf(widget.controller, widget.selected);
        final nearest = page.round().clamp(0, _items.length - 1).toInt();
        final motion = ((page - nearest).abs() * 2).clamp(0.0, 1.0).toDouble();
        return SizedBox(
          height: _lift + _barHeight + bottom,
          child: LayoutBuilder(
            builder: (context, box) {
              final cell = box.maxWidth / _items.length;
              final centerX = (page + 0.5) * cell;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _NavBarPainter(
                        centerX: centerX,
                        motion: motion,
                        lift: _lift,
                      ),
                    ),
                  ),
                  for (int i = 0; i < _items.length; i++)
                    Positioned(
                      left: i * cell,
                      width: cell,
                      top: _lift,
                      height: _barHeight,
                      child: _buildCell(i, page),
                    ),
                  Positioned(
                    left: centerX - _iconSize / 2,
                    top: _lift + 4 - _iconSize / 2,
                    width: _iconSize,
                    height: _iconSize,
                    child: IgnorePointer(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 150),
                        child: Icon(
                          _items[nearest].selectedIcon,
                          key: ValueKey(nearest),
                          color: Colors.white,
                          size: _iconSize,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}