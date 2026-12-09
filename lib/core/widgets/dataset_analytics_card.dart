import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/dashboard_chart_data.dart';
import 'analytics_donut_chart.dart';
import 'analytics_line_chart.dart';

class DatasetAnalyticsCard extends StatelessWidget {
  final String title;
  final String summaryBadge;
  final IconData icon;
  final Color iconColor;
  final DatasetChartPair charts;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String actionLabel;
  final VoidCallback onActionTap;

  const DatasetAnalyticsCard({
    super.key,
    required this.title,
    required this.summaryBadge,
    required this.icon,
    required this.iconColor,
    required this.charts,
    required this.actionLabel,
    required this.onActionTap,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, headerConstraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(10) / 10.0;
              final compactHeader = headerConstraints.maxWidth < 290 || textScale > 1.35;

              final titlePart = Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          summaryBadge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final actionButton = ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: TextButton(
                  onPressed: onActionTap,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );

              if (compactHeader) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titlePart,
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: actionButton,
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: titlePart),
                  const SizedBox(width: 8),
                  Flexible(flex: 0, child: actionButton),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final lineWidget = AnalyticsLineChart(
                data: charts.line,
                isLoading: isLoading,
                errorMessage: errorMessage,
                onRetry: onRetry,
                emptyActionLabel: actionLabel,
                onEmptyAction: onActionTap,
              );
              final donutWidget = AnalyticsDonutChart(
                data: charts.donut,
                isLoading: isLoading,
                errorMessage: errorMessage,
                onRetry: onRetry,
                emptyActionLabel: actionLabel,
                onEmptyAction: onActionTap,
              );

              if (constraints.maxWidth >= 680) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: lineWidget),
                    const SizedBox(width: 12),
                    Expanded(flex: 10, child: donutWidget),
                  ],
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  lineWidget,
                  const SizedBox(height: 12),
                  donutWidget,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
