import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_theme.dart';
import '../models/app_usage.dart';
import '../models/user.dart';
import '../providers/alert_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/location_provider.dart';
import '../providers/session_actions.dart';
import '../providers/student_provider.dart';
import '../providers/usage_provider.dart';
import '../utils/formatters.dart';
import 'alerts_screen.dart';
import 'camp_boundary_screen.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';
import 'students_list_screen.dart';
import 'usage_analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) loadSessionData(context);
    });
  }

  Future<void> _refresh() async {
    final user = context.read<AuthProvider>().user;
    final usage = context.read<UsageProvider>();
    final location = context.read<LocationProvider>();
    final alerts = context.read<AlertProvider>();
    final students = context.read<StudentProvider>();
    if (user == null) return;
    await Future.wait([
      alerts.load(user),
      if (user.isStudent) usage.refresh(),
      if (user.isStudent) location.refresh(),
      if (user.isStaff) students.load(),
    ]);
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
    final unread = context.watch<AlertProvider>().unreadCount;

    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.cardBackground,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Text(
                user.initials.substring(0, 1),
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user.firstName}! 👋',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(user.subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary),
                onPressed: () => _open(const AlertsScreen()),
              ),
              if (unread > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppTheme.errorColor, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: user.isStaff ? _buildStaffHome(unread) : _buildStudentHome(unread),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(user),
    );
  }

  // ------------------------------------------------------------------ student

  Widget _buildStudentHome(int unread) {
    final usage = context.watch<UsageProvider>();
    final location = context.watch<LocationProvider>();
    final today = usage.today;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMonitoringBanner(),
        const SizedBox(height: 20),
        const Text(
          "Today's Usage",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 12),
        _card(
          padding: const EdgeInsets.all(20),
          child: today == null
              ? SizedBox(
                  height: 200,
                  child: Center(
                    child: usage.error != null
                        ? Text(usage.error!, style: const TextStyle(color: AppTheme.errorColor))
                        : const CircularProgressIndicator(color: AppTheme.primaryColor),
                  ),
                )
              : _buildUsageCard(today),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                icon: Icons.notifications_active,
                iconColor: AppTheme.errorColor,
                title: 'Notifications',
                value: '$unread',
                subtitle: unread == 0 ? 'All caught up' : 'Requires attention',
                onTap: () => _open(const AlertsScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                icon: location.isOutside
                    ? Icons.warning_amber_rounded
                    : location.isInside
                    ? Icons.check_circle
                    : Icons.help_outline,
                iconColor: location.isOutside
                    ? AppTheme.errorColor
                    : location.isInside
                    ? AppTheme.successColor
                    : AppTheme.textSecondary,
                title: 'Camp Status',
                value: location.isOutside
                    ? 'Outside camp'
                    : location.isInside
                    ? 'You are inside'
                    : 'Checking...',
                subtitle: location.updatedAt != null
                    ? 'Updated ${Formatters.timeAgo(location.updatedAt!).toLowerCase()}'
                    : (location.error ?? ''),
                onTap: () => _open(const CampBoundaryScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                icon: Icons.apps,
                iconColor: AppTheme.primaryColor,
                title: 'Apps Used',
                value: today == null ? '-' : '${today.apps.length}',
                subtitle: 'Today',
                onTap: () => _open(const UsageAnalyticsScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                icon: Icons.screen_lock_portrait,
                iconColor: AppTheme.chartProductivity,
                title: 'Screen Time',
                value: today == null ? '-' : Formatters.duration(today.total),
                subtitle: today == null ? 'Today' : 'Limit ${Formatters.duration(today.dailyLimit)}',
                onTap: () => _open(const UsageAnalyticsScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMonitoringBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.infoColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.infoColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.infoColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.phone_android, color: AppTheme.infoColor, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Device Monitoring',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                SizedBox(height: 2),
                Text(
                  'Your device is being monitored during the camp period.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageCard(UsageSummary today) {
    final change = today.changeFromPrevious;
    final less = change <= 0;
    final maxY = (today.dailyHours.fold<double>(0, (m, v) => v > m ? v : m) + 0.5).ceilToDouble();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              Formatters.duration(today.total),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: (today.isOverLimit ? AppTheme.errorColor : AppTheme.primaryColor).withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                today.isOverLimit ? 'Over limit' : 'Today',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: today.isOverLimit ? AppTheme.errorColor : AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${(change.abs() * 100).round()}% ${less ? 'less' : 'more'} than yesterday',
            style: TextStyle(fontSize: 13, color: less ? AppTheme.successColor : AppTheme.errorColor),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 150,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= today.dailyLabels.length) return const Text('');
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          today.dailyLabels[i],
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: [
                for (var i = 0; i < today.dailyHours.length; i++)
                  _buildBarGroup(i, today.dailyHours[i], isToday: i == today.dailyHours.length - 1),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BarChartGroupData _buildBarGroup(int x, double value, {required bool isToday}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value,
          color: isToday ? AppTheme.primaryColor : AppTheme.primaryColor.withValues(alpha: 0.3),
          width: 12,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ staff

  Widget _buildStaffHome(int unread) {
    final students = context.watch<StudentProvider>();
    final alerts = context.watch<AlertProvider>();
    final urgent = alerts.all.where((a) => !a.isResolved && a.severityRank >= 2).toList()
      ..sort((a, b) => b.time.compareTo(a.time));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Camp Overview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                icon: Icons.groups,
                iconColor: AppTheme.primaryColor,
                title: 'Students',
                value: students.loading && students.total == 0 ? '-' : '${students.total}',
                subtitle: '${students.activeCount} active',
                onTap: () {
                  students.setFilter('All');
                  _open(const StudentsListScreen());
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                icon: Icons.notifications_active,
                iconColor: AppTheme.errorColor,
                title: 'Unread Alerts',
                value: '$unread',
                subtitle: '${urgent.length} high priority',
                onTap: () => _open(const AlertsScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                icon: Icons.check_circle,
                iconColor: AppTheme.successColor,
                title: 'Inside Camp',
                value: '${students.insideCount}',
                subtitle: 'Students',
                onTap: () {
                  students.setFilter('Inside');
                  _open(const StudentsListScreen());
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                icon: Icons.warning_amber_rounded,
                iconColor: AppTheme.errorColor,
                title: 'Outside Camp',
                value: '${students.outsideCount}',
                subtitle: 'Need attention',
                onTap: () {
                  students.setFilter('Outside');
                  _open(const StudentsListScreen());
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'High Priority Alerts',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 12),
        _card(
          child: urgent.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No high priority alerts.', style: TextStyle(color: AppTheme.textSecondary)),
                )
              : Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      for (final a in urgent.take(4))
                        ListTile(
                          leading: const Icon(Icons.priority_high, color: AppTheme.errorColor),
                          title: Text(
                            a.title,
                            style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                          ),
                          subtitle: Text('${a.severity} • ${Formatters.timeAgo(a.time)}'),
                          onTap: () => _open(const AlertsScreen()),
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _open(const ReportsScreen()),
            icon: const Icon(Icons.assessment_outlined, color: AppTheme.primaryColor),
            label: const Text('Open Reports', style: TextStyle(color: AppTheme.primaryColor)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: AppTheme.primaryColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ shared

  Widget _card({required Widget child, EdgeInsets padding = EdgeInsets.zero}) {
    return Container(
      width: double.infinity,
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

  Widget _buildStatusCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(User user) {
    final items = user.isStaff
        ? const [
            (Icons.home_outlined, Icons.home, 'Home'),
            (Icons.groups_outlined, Icons.groups, 'Students'),
            (Icons.assessment_outlined, Icons.assessment, 'Reports'),
            (Icons.notifications_outlined, Icons.notifications, 'Alerts'),
            (Icons.person_outline, Icons.person, 'Profile'),
          ]
        : const [
            (Icons.home_outlined, Icons.home, 'Home'),
            (Icons.bar_chart_outlined, Icons.bar_chart, 'Usage'),
            (Icons.location_on_outlined, Icons.location_on, 'Location'),
            (Icons.notifications_outlined, Icons.notifications, 'Notifications'),
            (Icons.person_outline, Icons.person, 'Profile'),
          ];
    final List<Widget?> screens = user.isStaff
        ? const [null, StudentsListScreen(), ReportsScreen(), AlertsScreen(), ProfileScreen()]
        : const [null, UsageAnalyticsScreen(), CampBoundaryScreen(), AlertsScreen(), ProfileScreen()];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        currentIndex: 0, // Home is this screen; other tabs open on top of it.
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          final screen = screens[index];
          if (screen != null) {
            if (user.isStaff && index == 1) context.read<StudentProvider>().setFilter('All');
            _open(screen);
          }
        },
        items: [
          for (final (icon, active, label) in items)
            BottomNavigationBarItem(icon: Icon(icon), activeIcon: Icon(active), label: label),
        ],
      ),
    );
  }
}
