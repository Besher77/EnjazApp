import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/core/theme/app_theme.dart';
import 'package:enjaz_app/modules/achievements/controller/achievement_stats_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// إحصائيات الإنجازات — pie حسب النوع + أعمدة زمنية.
class AchievementStatsView extends GetView<AchievementStatsController> {
  const AchievementStatsView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('achievement_stats_title'.tr),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => controller.loading.value
                ? LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: scheme.surfaceContainerHighest,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Obx(() {
              if (controller.loading.value && controller.totalCount == 0) {
                return Center(
                  child: Text(
                    'splash_loading'.tr,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                );
              }

              final byType = controller.countsByType();
              final byMonth = controller.countsByMonth();
              final total = controller.totalCount;

              if (total == 0) {
                return Center(
                  child: Text(
                    'achievement_stats_empty'.tr,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                );
              }

              final typeEntries = byType.entries.toList();
              final palette = AppTheme.chartSliceColors(scheme);

              return ListView(
                padding: AppSpacing.pagePadding(context),
                children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'achievement_stats_total'.trParams({'count': '$total'}),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'achievement_stats_by_type'.tr,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 200,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 36,
                                sections: List.generate(typeEntries.length, (i) {
                                  final e = typeEntries[i];
                                  final color =
                                      palette[i % palette.length];
                                  final titleOnSlice =
                                      ThemeData.estimateBrightnessForColor(
                                                color,
                                              ) ==
                                              Brightness.light
                                          ? const Color(0xFF1C1B1F)
                                          : Colors.white;
                                  return PieChartSectionData(
                                    color: color,
                                    value: e.value.toDouble(),
                                    title: '${e.value}',
                                    radius: 52,
                                    titleStyle: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: titleOnSlice,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  );
                                }),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(typeEntries.length, (i) {
                                final e = typeEntries[i];
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: palette[i % palette.length],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          e.key.trKey.tr,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'achievement_stats_over_time'.tr,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (byMonth.values.isEmpty
                                  ? 0
                                  : byMonth.values.reduce(
                                      (a, b) => a > b ? a : b,
                                    )) +
                              1.0,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, meta) {
                                  final keys = byMonth.keys.toList();
                                  final i = value.toInt();
                                  if (i < 0 || i >= keys.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final parts = keys[i].split('-');
                                  final label =
                                      parts.length >= 2 ? '${parts[1]}/${parts[0].substring(2)}' : keys[i];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 32,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  if (value != value.roundToDouble()) {
                                    return const SizedBox.shrink();
                                  }
                                  return Text(
                                    '${value.toInt()}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall,
                                  );
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 1,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: scheme.outlineVariant.withValues(alpha: 0.35),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: List.generate(byMonth.length, (i) {
                            final v = byMonth.values.elementAt(i);
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: v.toDouble(),
                                  width: 18,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                  color: scheme.primary.withValues(alpha: 0.9),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
