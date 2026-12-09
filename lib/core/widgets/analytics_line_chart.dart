import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/dashboard_chart_data.dart';

class AnalyticsLineChart extends StatefulWidget {
  final LineChartSeriesData data;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  const AnalyticsLineChart({
    super.key,
    required this.data,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  @override
  State<AnalyticsLineChart> createState() => _AnalyticsLineChartState();
}

class _AnalyticsLineChartState extends State<AnalyticsLineChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant AnalyticsLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.data.points.length) {
      _selectedIndex = null;
    }
  }

  String _formatPointValue(double val) {
    if (widget.data.integerValues) {
      return '${val.round()} ${widget.data.unitSuffix}';
    }
    final text = val == val.roundToDouble()
        ? val.round().toString()
        : val.toStringAsFixed(1);
    return '$text ${widget.data.unitSuffix}';
  }

  void _selectByDx(double dx, double plotLeft, double plotWidth, int count) {
    if (count <= 0) return;
    if (count == 1) {
      setState(() => _selectedIndex = 0);
      return;
    }
    final clamped = (dx - plotLeft).clamp(0.0, plotWidth);
    final step = plotWidth / (count - 1);
    final idx = (clamped / step).round().clamp(0, count - 1);
    if (_selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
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
                  color: widget.data.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.show_chart_rounded,
                      size: 13,
                      color: widget.data.accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Line',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: widget.data.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildBody(context),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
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
                'Memuat data grafik garis...',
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

    final points = widget.data.points;
    if (points.isEmpty) {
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
            const Icon(Icons.insights_rounded, size: 28, color: Color(0xFF475569)),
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

    final activeIdx = (_selectedIndex ?? (points.length - 1)).clamp(0, points.length - 1);
    final activePoint = points[activeIdx];
    final textScaler = MediaQuery.textScalerOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Inline selected-point readout prevents tooltip clipping on narrow edges.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.data.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${activePoint.fullLabel}: ${activePoint.detailText}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (points.length > 1) ...[
                const SizedBox(width: 4),
                _StepPointButton(
                  tooltip: 'Titik sebelumnya',
                  icon: Icons.chevron_left_rounded,
                  onPressed: activeIdx > 0
                      ? () => setState(() => _selectedIndex = activeIdx - 1)
                      : null,
                ),
                _StepPointButton(
                  tooltip: 'Titik berikutnya',
                  icon: Icons.chevron_right_rounded,
                  onPressed: activeIdx < points.length - 1
                      ? () => setState(() => _selectedIndex = activeIdx + 1)
                      : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final leftAxisWidth = _computeLeftAxisWidth(points, textScaler);
            final xAxisHeight = _computeXAxisHeight(textScaler);
            const rightPadding = 12.0;
            final plotWidth = math.max(1.0, width - leftAxisWidth - rightPadding);
            final canvasHeight = 132.0 + xAxisHeight;

            return TweenAnimationBuilder<double>(
              key: ValueKey('${widget.data.title}_${points.length}_${points.last.value}'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, animValue, _) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => _selectByDx(
                    details.localPosition.dx,
                    leftAxisWidth,
                    plotWidth,
                    points.length,
                  ),
                  onHorizontalDragUpdate: (details) => _selectByDx(
                    details.localPosition.dx,
                    leftAxisWidth,
                    plotWidth,
                    points.length,
                  ),
                  child: Semantics(
                    label: '${widget.data.title}, titik aktif ${activePoint.fullLabel}, nilai ${_formatPointValue(activePoint.value)}',
                    child: SizedBox(
                      width: width,
                      height: canvasHeight,
                      child: CustomPaint(
                        painter: _LineChartPainter(
                          points: points,
                          accentColor: widget.data.accentColor,
                          selectedIndex: activeIdx,
                          revealProgress: animValue,
                          leftAxisWidth: leftAxisWidth,
                          bottomAxisHeight: xAxisHeight,
                          rightPadding: rightPadding,
                          integerValues: widget.data.integerValues,
                          textScaler: textScaler,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  double _computeXAxisHeight(TextScaler textScaler) {
    final tp = TextPainter(
      text: const TextSpan(
        text: '00/00',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    return tp.height + 10.0;
  }

  double _computeLeftAxisWidth(List<ChartPoint> points, TextScaler textScaler) {
    final maxVal = points.fold<double>(0, (m, p) => math.max(m, p.value));
    final niceMax = _computeNiceMax(maxVal, widget.data.integerValues);
    final label = widget.data.integerValues
        ? niceMax.round().toString()
        : (niceMax == niceMax.roundToDouble()
            ? niceMax.round().toString()
            : niceMax.toStringAsFixed(1));
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    return (tp.width + 10).clamp(26.0, 54.0);
  }
}

class _StepPointButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _StepPointButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: 22,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Icon(
            icon,
            size: 18,
            color: onPressed != null ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

double _computeNiceMax(double maxVal, bool integerValues) {
  if (maxVal <= 0) return 4;
  if (integerValues) {
    if (maxVal <= 4) return 4;
    final step = (maxVal / 4).ceil();
    return (step * 4).toDouble();
  }
  final rawStep = maxVal / 4;
  final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor()).toDouble();
  final normalized = rawStep / magnitude;
  double niceNormalized;
  if (normalized <= 1) {
    niceNormalized = 1;
  } else if (normalized <= 2) {
    niceNormalized = 2;
  } else if (normalized <= 5) {
    niceNormalized = 5;
  } else {
    niceNormalized = 10;
  }
  return niceNormalized * magnitude * 4;
}

class _LineChartPainter extends CustomPainter {
  final List<ChartPoint> points;
  final Color accentColor;
  final int selectedIndex;
  final double revealProgress;
  final double leftAxisWidth;
  final double bottomAxisHeight;
  final double rightPadding;
  final bool integerValues;
  final TextScaler textScaler;

  _LineChartPainter({
    required this.points,
    required this.accentColor,
    required this.selectedIndex,
    required this.revealProgress,
    required this.leftAxisWidth,
    required this.bottomAxisHeight,
    required this.rightPadding,
    required this.integerValues,
    required this.textScaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const topPadding = 12.0;
    final bottomPadding = bottomAxisHeight;
    final plotLeft = leftAxisWidth;
    final plotRight = math.max(plotLeft + 1, size.width - rightPadding);
    final plotTop = topPadding;
    final plotBottom = math.max(plotTop + 1, size.height - bottomPadding);
    final plotWidth = plotRight - plotLeft;
    final plotHeight = plotBottom - plotTop;

    final maxVal = points.fold<double>(0, (m, p) => math.max(m, p.value));
    final yMax = _computeNiceMax(maxVal, integerValues);

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    const tickCount = 4;
    const labelStyle = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: Color(0xFF475569),
    );

    for (int i = 0; i <= tickCount; i++) {
      final ratio = i / tickCount;
      final y = plotBottom - ratio * plotHeight;
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), gridPaint);

      final tickVal = yMax * ratio;
      final tickText = integerValues
          ? tickVal.round().toString()
          : (tickVal == tickVal.roundToDouble()
              ? tickVal.round().toString()
              : tickVal.toStringAsFixed(1));
      final tp = TextPainter(
        text: TextSpan(text: tickText, style: labelStyle),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout(maxWidth: leftAxisWidth - 6);
      tp.paint(
        canvas,
        Offset(leftAxisWidth - tp.width - 6, y - tp.height / 2),
      );
    }

    final offsets = <Offset>[];
    if (points.length == 1) {
      final yRatio = (points.first.value / yMax).clamp(0.0, 1.0);
      offsets.add(
        Offset(plotLeft + plotWidth / 2, plotBottom - yRatio * plotHeight),
      );
    } else {
      for (int i = 0; i < points.length; i++) {
        final x = plotLeft + (i / (points.length - 1)) * plotWidth;
        final yRatio = (points[i].value / yMax).clamp(0.0, 1.0);
        final y = plotBottom - yRatio * plotHeight;
        offsets.add(Offset(x, y));
      }
    }

    // Draw X-axis labels with automatic stride so adjacent labels never collide.
    final minSlotWidth = 44.0;
    final maxVisibleLabels = math.max(2, (plotWidth / minSlotWidth).floor());
    final stride = points.length <= maxVisibleLabels
        ? 1
        : (points.length / maxVisibleLabels).ceil();
    final maxLabelWidth = points.length == 1
        ? plotWidth
        : math.max(32.0, (plotWidth / math.min(points.length, maxVisibleLabels)) - 4);

    for (int i = 0; i < points.length; i++) {
      final isEdge = i == 0 || i == points.length - 1;
      if (!isEdge && i % stride != 0) continue;
      if (!isEdge && points.length > maxVisibleLabels && (points.length - 1 - i) < stride) {
        continue;
      }

      final isSelected = i == selectedIndex;
      final tp = TextPainter(
        text: TextSpan(
          text: points[i].label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.textPrimary : const Color(0xFF475569),
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
        textScaler: textScaler,
      )..layout(maxWidth: maxLabelWidth);

      double dx = offsets[i].dx - tp.width / 2;
      dx = dx.clamp(plotLeft, math.max(plotLeft, size.width - tp.width - 2));
      tp.paint(canvas, Offset(dx, plotBottom + 6));
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(
        plotLeft - 8,
        0,
        (plotWidth + 16) * revealProgress,
        size.height,
      ),
    );

    if (offsets.length >= 2) {
      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 0; i < offsets.length - 1; i++) {
        final curr = offsets[i];
        final next = offsets[i + 1];
        final ctrlX = (curr.dx + next.dx) / 2;
        linePath.cubicTo(ctrlX, curr.dy, ctrlX, next.dy, next.dx, next.dy);
      }

      final areaPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, plotBottom)
        ..lineTo(offsets.first.dx, plotBottom)
        ..close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: 0.18),
            accentColor.withValues(alpha: 0.01),
          ],
        ).createShader(Rect.fromLTRB(plotLeft, plotTop, plotRight, plotBottom));
      canvas.drawPath(areaPath, areaPaint);

      final linePaint = Paint()
        ..color = accentColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);
    } else if (offsets.length == 1) {
      final guidePaint = Paint()
        ..color = accentColor.withValues(alpha: 0.35)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(plotLeft, offsets.first.dy),
        Offset(plotRight, offsets.first.dy),
        guidePaint,
      );
    }

    // Guide vertical line for active point.
    final activeOffset = offsets[selectedIndex.clamp(0, offsets.length - 1)];
    final activeGuidePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(activeOffset.dx, plotTop),
      Offset(activeOffset.dx, plotBottom),
      activeGuidePaint,
    );

    for (int i = 0; i < offsets.length; i++) {
      final center = offsets[i];
      final isSelected = i == selectedIndex;
      if (isSelected) {
        canvas.drawCircle(
          center,
          8,
          Paint()..color = accentColor.withValues(alpha: 0.16),
        );
        canvas.drawCircle(center, 4.5, Paint()..color = accentColor);
        canvas.drawCircle(
          center,
          4.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      } else {
        canvas.drawCircle(center, 3.5, Paint()..color = Colors.white);
        canvas.drawCircle(
          center,
          3.5,
          Paint()
            ..color = accentColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.revealProgress != revealProgress ||
        oldDelegate.accentColor != accentColor;
  }
}
