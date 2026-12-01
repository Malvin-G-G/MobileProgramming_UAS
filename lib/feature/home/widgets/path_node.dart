import 'package:flutter/material.dart';

import 'package:uas_duolingo/core/theme/app_colors.dart';
import 'package:uas_duolingo/feature/home/models/learning_node.dart';

// green ring colour
const Color _ringLight = Color(0xFF58D68D);
const Color _ringDark = Color(0xFF2E9E5B);

const double _ringGap = 1;
const double _ringStroke = 6;
const double _ringDepth = 4;
const double _stageEdge = 6;

class PathNode extends StatefulWidget {
  const PathNode({super.key, required this.node, required this.onTap});

  static const double width = 120;
  static const double circleSize = 72;

  final LessonNode node;
  final VoidCallback onTap;

  @override
  State<PathNode> createState() => _PathNodeState();
}

class _PathNodeState extends State<PathNode> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final node = widget.node;

    Color face;
    Color edge;
    Color iconColor;
    IconData icon;

    if (node.status == NodeStatus.done) {
      face = AppColors.accent;
      edge = AppColors.accentDark;
      iconColor = AppColors.primaryDark;
      icon = Icons.check_rounded;
    } else if (node.status == NodeStatus.active) {
      face = AppColors.primary;
      edge = AppColors.primaryDark;
      iconColor = Colors.white;
      icon = Icons.play_arrow_rounded;
    } else {
      face = AppColors.disabled;
      edge = AppColors.disabledEdge;
      iconColor = AppColors.textSecondary;
      icon = Icons.lock_rounded;
    }

    final locked = node.status == NodeStatus.locked;
    final done = node.status == NodeStatus.done;
    const ringInset = _stageEdge + _ringGap + _ringStroke + _ringDepth;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: SizedBox(
        width: PathNode.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              width: PathNode.circleSize,
              height: PathNode.circleSize,
              transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (done)
                    Positioned(
                      left: -ringInset,
                      top: -ringInset,
                      right: -ringInset,
                      bottom: -ringInset,
                      child: const CustomPaint(painter: _RingPainter()),
                    ),
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 80),
                      decoration: BoxDecoration(
                        color: face,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: edge,
                            offset: Offset(0, _pressed ? 2 : 6),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: iconColor, size: 36),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: done ? ringInset + 2 : 12),
            Text(
              node.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: locked ? AppColors.textSecondary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ring
class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - _ringStroke / 2 - _ringDepth;

    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = _ringStroke
      ..isAntiAlias = true;

    canvas.drawCircle(
      center + const Offset(0, _ringDepth),
      radius,
      stroke(_ringDark),
    );
    canvas.drawCircle(center, radius, stroke(_ringLight));
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => false;
}
