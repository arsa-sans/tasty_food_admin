import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/dashboard_chart_data.dart';

class AnalyticsDonutChart extends StatefulWidget {
  final DonutChartSeriesData data;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  const AnalyticsDonutChart({
    super.key,
    required this.data,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  @override
  State<AnalyticsDonutChart> createState() => _AnalyticsDonutChartState();
}

class _AnalyticsDonutChartState extends State<AnalyticsDonutChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant AnalyticsDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.data.segments.length) {
      _selectedIndex = null;
    }
  }

  void _toggleSegment(int index) {
    setState(() {
      _selectedIndex = _selectedIndex == index ? null : index;
    });
  }

  void _handleRingTap(Offset localPosition, double size) {
    final segments = widget.data.segments;
    if (segments.isEmpty) return;

    final center = Offset(size / 2, size / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    final outerR = size / 2;
    final innerR = outerR - 30;
    if (dist < innerR * 0.6 || dist > outerR) return;

    double angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    final total = segments.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    double start = 0;
    for (int i = 0; i < segments.length; i++) {
      final sweep = (segments[i].value / total) * 2 * math.pi;
      if (angle >= start && angle <= start + sweep) {
        _toggleSegment(i);
        return;
      }
      start += sweep;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.data.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.data.subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF475569),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.donut_large_rounded,
                      size: 13,
                      color: AppColors.secondary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Donut',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (widget.isLoading) {
      return const SizedBox(
        height: 168,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(height: 8),
              Text(
                'Memuat data grafik donat...',
                style: TextStyle(fontSize: 11, color: Color(0xFF475569)),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.dangerLight.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.errorMessage!,
              style: const TextStyle(fontSize: 11, color: AppColors.dangerDark),
              textAlign: TextAlign.center,
            ),
            if (widget.onRetry != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: widget.onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: const Text('Muat Ulang', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final segments = widget.data.segments;
    if (segments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pie_chart_outline_rounded, size: 28, color: Color(0xFF475569)),
            const SizedBox(height: 6),
            Text(
              widget.data.subtitle,
              style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
              textAlign: TextAlign.center,
            ),
            if (widget.emptyActionLabel != null && widget.onEmptyAction != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: TextButton(
                  onPressed: widget.onEmptyAction,
                  child: Text(
                    widget.emptyActionLabel!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final total = segments.fold<double>(0, (sum, s) => sum + s.value);

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(10) / 10.0;
        final useHorizontal = constraints.maxWidth >= 350 && textScale <= 1.25;
        const ringSize = 122.0;

        final ringWidget = _buildDonutRing(ringSize, total);
        final legendWidget = _buildLegendList(segments, total);

        if (useHorizontal) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ringWidget,
              const SizedBox(width: 14),
              Expanded(child: legendWidget),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: ringWidget),
            const SizedBox(height: 12),
            legendWidget,
          ],
        );
      },
    );
  }

  Widget _buildDonutRing(double size, double total) {
    final segments = widget.data.segments;
    final selected = _selectedIndex != null && _selectedIndex! < segments.length
        ? segments[_selectedIndex!]
        : null;

    final centerVal = selected != null && total > 0
        ? '${((selected.value / total) * 100).round()}%'
        : widget.data.centerValue;
    final centerSub = selected != null
        ? selected.label
        : widget.data.centerLabel;

    return TweenAnimationBuilder<double>(
      key: ValueKey('${widget.data.title}_${segments.length}_$total'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => _handleRingTap(details.localPosition, size),
          child: Semantics(
            label: '${widget.data.title}, total ${widget.data.centerValue} ${widget.data.centerLabel}',
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(size, size),
                    painter: _DonutChartPainter(
                      segments: segments,
                      total: total,
                      selectedIndex: _selectedIndex,
                      progress: progress,
                    ),
                  ),
                  SizedBox(
                    width: size - 46,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            centerVal,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.05,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          centerSub,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendList(List<DonutSegment> segments, double total) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: segments.asMap().entries.map((entry) {
        final idx = entry.key;
        final seg = entry.value;
        final isSelected = _selectedIndex == idx;
        final pct = total > 0 ? ((seg.value / total) * 100).round() : 0;

        return Padding(
          padding: EdgeInsets.only(bottom: idx < segments.length - 1 ? 4 : 0),
          child: InkWell(
            onTap: () => _toggleSegment(idx),
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surfaceVariant : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.border : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: seg.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        seg.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${seg.value.round()} ($pct%)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double total;
  final int? selectedIndex;
  final double progress;

  _DonutChartPainter({
    required this.segments,
    required this.total,
    required this.selectedIndex,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0 || segments.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    const baseStroke = 17.0;
    const selectedStroke = 21.0;
    final radius = (size.width - selectedStroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track ring behind animated reveal.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.borderLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = baseStroke,
    );

    final totalAngle = 2 * math.pi * progress;
    final gapAngle = segments.length > 1 ? 0.045 : 0.0;
    double currentStart = -math.pi / 2;

    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final rawSweep = (seg.value / total) * totalAngle;
      if (rawSweep <= 0) continue;

      final sweep = math.max(0.02, rawSweep - gapAngle);
      final isSelected = selectedIndex == i;

      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? selectedStroke : baseStroke
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, currentStart + gapAngle / 2, sweep, false, paint);
      currentStart += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.total != total;
  }
}
