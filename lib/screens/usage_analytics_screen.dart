import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../constants/app_theme.dart';
import '../models/app_usage.dart';
import '../providers/usage_provider.dart';
import '../utils/formatters.dart';
import 'app_details_screen.dart';

/// Colour and icon for each usage category and known app.
Color categoryColor(String category) => switch (category) {
      AppConstants.categoryEducation => AppTheme.chartEducation,
      AppConstants.categoryProductivity => AppTheme.chartProductivity,
      AppConstants.categorySocialMedia => AppTheme.chartSocialMedia,
      AppConstants.categoryEntertainment => AppTheme.chartEntertainment,
      AppConstants.categoryGaming => AppTheme.chartGaming,
      AppConstants.categoryCommunication => const Color(0xFF5B7DB1),
      _ => AppTheme.chartOther,
    };

IconData appIcon(String appName) => switch (appName.toLowerCase()) {
      'youtube' => Icons.play_circle,
      'chrome' => Icons.language,
      'tiktok' => Icons.music_note,
      'instagram' => Icons.camera_alt,
      'telegram' => Icons.send,
      _ => Icons.apps,
    };

class UsageAnalyticsScreen extends StatefulWidget {
  const UsageAnalyticsScreen({super.key});

  @override
  State<UsageAnalyticsScreen> createState() => _UsageAnalyticsScreenState();
}

class _UsageAnalyticsScreenState extends State<UsageAnalyticsScreen> {
  bool _showAllApps = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<UsageProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UsageProvider>();
    final summary = provider.current;

    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Usage (My Usage)',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        onRefresh: provider.refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final p in UsageProvider.periods) ...[
                      _buildTab(p, provider),
                      const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (summary == null)
                SizedBox(
                  height: 300,
                  child: Center(
                    child: provider.error != null
                        ? Text(provider.error!, style: const TextStyle(color: AppTheme.errorColor))
                        : const CircularProgressIndicator(color: AppTheme.primaryColor),
                  ),
                )
              else ...[
                _buildTotalCard(summary),
                const SizedBox(height: 20),
                _sectionTitle('Usage Trend'),
                _card(child: SizedBox(height: 180, child: _buildTrendChart(summary))),
                const SizedBox(height: 20),
                _sectionTitle('By Category'),
                _card(child: _buildCategories(summary)),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Most Used Apps',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      if (summary.apps.length > 4)
                        TextButton(
                          onPressed: () => setState(() => _showAllApps = !_showAllApps),
                          child: Text(_showAllApps ? 'Show Less' : 'See All',
                              style: const TextStyle(fontSize: 14, color: AppTheme.primaryColor)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                _card(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, app) in summary.topApps.take(_showAllApps ? 99 : 4).indexed) ...[
                        if (i > 0) Divider(height: 1, color: Colors.grey.shade200),
                        _buildAppItem(app, summary.period),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Text(text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
      );

  Widget _card({required Widget child, EdgeInsets padding = const EdgeInsets.all(20)}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTotalCard(UsageSummary s) {
    final progress = s.limitProgress;
    final over = s.isOverLimit;
    final label = switch (s.period) {
      'Weekly' => 'This week',
      'Monthly' => 'This month',
      _ => "Today's usage",
    };
    final change = s.changeFromPrevious;
    final top = s.topApps.isEmpty ? null : s.topApps.first;

    return _card(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 20,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(over ? AppTheme.errorColor : AppTheme.primaryColor),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                    const SizedBox(height: 8),
                    Text(
                      Formatters.duration(s.total),
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Formatters.percent(progress)} of daily limit',
                      style: TextStyle(
                          fontSize: 12, color: over ? AppTheme.errorColor : AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (top != null) ...[
                Icon(appIcon(top.appName), size: 16, color: AppTheme.textSecondary),
                Text(
                  '${top.appName} ${Formatters.duration(top.duration)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                const Text('top app', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
              ],
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (change <= 0 ? AppTheme.successColor : AppTheme.errorColor).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${Formatters.percentChange(change)} vs last ${s.period == 'Daily' ? 'day' : s.period == 'Weekly' ? 'week' : 'month'}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: change <= 0 ? AppTheme.successColor : AppTheme.errorColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart(UsageSummary s) {
    final maxY = (s.dailyHours.fold<double>(0, (m, v) => v > m ? v : m) + 1).ceilToDouble();
    final limitHours = s.dailyLimit.inMinutes / 60;
    final step = (s.dailyLabels.length / 7).ceil();
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY < limitHours + 0.5 ? limitHours + 0.5 : maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.shade200, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(horizontalLines: [
          HorizontalLine(
            y: limitHours,
            color: AppTheme.errorColor.withValues(alpha: 0.6),
            strokeWidth: 1,
            dashArray: [6, 4],
            label: HorizontalLineLabel(
              show: true,
              alignment: Alignment.topRight,
              style: const TextStyle(fontSize: 10, color: AppTheme.errorColor),
              labelResolver: (_) => 'Limit',
            ),
          ),
        ]),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (v, _) => Text('${v.toInt()}h',
                  style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= s.dailyLabels.length || i % step != 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(s.dailyLabels[i],
                      style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (var i = 0; i < s.dailyHours.length; i++) FlSpot(i.toDouble(), s.dailyHours[i])],
            isCurved: true,
            color: AppTheme.primaryColor,
            barWidth: 3,
            dotData: FlDotData(show: s.dailyHours.length <= 7),
            belowBarData: BarAreaData(show: true, color: AppTheme.primaryColor.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(UsageSummary s) {
    final share = s.categoryShare;
    return Row(
      children: [
        SizedBox(
          width: 90,
          height: 90,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 24,
              sectionsSpace: 2,
              sections: [
                for (final e in share.entries)
                  PieChartSectionData(
                    value: e.value,
                    color: categoryColor(e.key),
                    radius: 18,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            children: [
              for (final e in share.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: categoryColor(e.key), shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(e.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
                      ),

                      SizedBox(
                        width: 38,
                        child: Text(
                          Formatters.percent(e.value),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String title, UsageProvider provider) {
    final isSelected = provider.period == title;
    return GestureDetector(
      onTap: () => provider.setPeriod(title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildAppItem(AppUsage app, String period) {
    final color = categoryColor(app.category);
    final icon = appIcon(app.appName);
    final up = app.trend > 0;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AppDetailsScreen(
              appName: app.appName,
              appIcon: icon,
              appColor: color,
              usageTime: Formatters.duration(app.duration),
              category: app.category,
              usage: app,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.appName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(app.category, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Formatters.duration(app.duration),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                if (app.trend != 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(up ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 12, color: up ? AppTheme.errorColor : AppTheme.successColor),
                      Text(Formatters.percent(app.trend.abs()),
                          style: TextStyle(fontSize: 11, color: up ? AppTheme.errorColor : AppTheme.successColor)),
                    ],
                  ),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
