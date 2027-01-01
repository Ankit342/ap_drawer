import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Lightweight live FPS and average frame-time badge for the Playground.
class FpsBadge extends StatefulWidget {
  /// Creates a live frame-timing readout.
  const FpsBadge({super.key});

  @override
  State<FpsBadge> createState() => _FpsBadgeState();
}

class _FpsBadgeState extends State<FpsBadge> {
  double _fps = 60;
  double _ms = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted || timings.isEmpty) return;
    var totalUs = 0;
    for (final t in timings) {
      totalUs += t.totalSpan.inMicroseconds;
    }
    final avgMs = (totalUs / timings.length) / 1000.0;
    if (avgMs <= 0) return;
    final fps = (1000.0 / avgMs).clamp(0.0, 120.0);
    setState(() {
      _ms = avgMs;
      _fps = fps;
    });
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final good = _fps >= 50;
    final color = good ? const Color(0xFF34D399) : const Color(0xFFFBBF24);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            _ms == 0
                ? 'Live FPS'
                : '${_fps.round()} FPS · ${_ms.toStringAsFixed(1)} ms',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
