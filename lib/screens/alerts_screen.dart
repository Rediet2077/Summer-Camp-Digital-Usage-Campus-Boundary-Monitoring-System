import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../constants/app_theme.dart';
import '../models/alert.dart';
import '../providers/alert_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/formatters.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlertProvider>();
    final alerts = provider.visible;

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
          'Notifications',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Filter by severity',
            icon: Icon(
              Icons.filter_list,
              color: provider.severity == null ? AppTheme.textPrimary : AppTheme.primaryColor,
            ),
            onSelected: (v) => provider.setSeverity(v.isEmpty ? null : v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: '', child: Text('All severities')),
              for (final s in AlertProvider.severities)
                PopupMenuItem(
                  value: s,
                  child: Row(children: [
                    Icon(Icons.circle, size: 10, color: _severityColor(s)),
                    const SizedBox(width: 8),
                    Text(s),
                  ]),
                ),
            ],
          ),
          TextButton(
            onPressed: provider.unreadCount == 0
                ? null
                : () {
                    provider.markAllRead();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All notifications marked as read')),
                    );
                  },
            child: const Text('Mark all read', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final c in AlertProvider.categories) ...[
                  _Tab(
                    title: c,
                    count: provider.countFor(c),
                    selected: provider.category == c,
                    onTap: () => provider.setCategory(c),
                  ),
                  const SizedBox(width: 12),
                ],
              ],
            ),
          ),
          if (provider.severity != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text('Severity: ${provider.severity}'),
                  onDeleted: () => provider.setSeverity(null),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () async {
                final user = context.read<AuthProvider>().user;
                if (user != null) await provider.load(user);
              },
              child: provider.loading && alerts.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                  : alerts.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Icon(Icons.notifications_none, size: 56, color: AppTheme.textSecondary),
                            SizedBox(height: 12),
                            Center(
                              child: Text('No notifications here',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: alerts.length,
                          itemBuilder: (context, index) => _AlertTile(alert: alerts[index]),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _severityColor(String severity) => switch (severity) {
      AppConstants.severityCritical => AppTheme.errorColor,
      AppConstants.severityHigh => const Color(0xFFE07A2E),
      AppConstants.severityMedium => AppTheme.warningColor,
      _ => AppTheme.successColor,
    };

({IconData icon, Color color}) _look(Alert a) {
  if (a.category == 'Location') {
    return a.type == AppConstants.alertLeftCamp
        ? (icon: Icons.location_off, color: AppTheme.errorColor)
        : (icon: Icons.location_on, color: AppTheme.successColor);
  }
  if (a.category == 'Usage') return (icon: Icons.warning, color: AppTheme.warningColor);
  return switch (a.type) {
    AppConstants.alertDeviceOffline => (icon: Icons.battery_alert, color: AppTheme.errorColor),
    AppConstants.alertPermissionRemoved ||
    AppConstants.alertMonitoringDisabled =>
      (icon: Icons.gpp_maybe, color: AppTheme.errorColor),
    'Report' => (icon: Icons.description, color: AppTheme.chartProductivity),
    _ => (icon: Icons.lightbulb_outline, color: AppTheme.infoColor),
  };
}

class _Tab extends StatelessWidget {
  final String title;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({required this.title, required this.count, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.primaryColor : Colors.grey.shade300),
        ),
        child: Text(
          '$title ($count)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final Alert alert;

  const _AlertTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AlertProvider>();
    final look = _look(alert);

    return Dismissible(
      key: ValueKey(alert.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppTheme.errorColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        provider.dismiss(alert);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notification removed'),
            action: SnackBarAction(label: 'Undo', onPressed: () => provider.add(alert)),
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          provider.markRead(alert);
          _showDetails(context, alert);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: alert.isRead ? Colors.white : const Color(0xFFFFFBF2),
            borderRadius: BorderRadius.circular(12),
            border: alert.isRead
                ? null
                : Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: look.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(look.icon, color: look.color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alert.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: alert.isRead ? FontWeight.w500 : FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        if (!alert.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(alert.message, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          Formatters.timeAgo(alert.time),
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary.withValues(alpha: 0.8)),
                        ),
                        const SizedBox(width: 8),
                        _SeverityBadge(severity: alert.severity),
                        if (alert.isResolved) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.check_circle, size: 14, color: AppTheme.successColor),
                          const Text(' Resolved',
                              style: TextStyle(fontSize: 11, color: AppTheme.successColor)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, Alert alert) {
    final provider = context.read<AlertProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(alert.title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                ),
                _SeverityBadge(severity: alert.severity),
              ],
            ),
            const SizedBox(height: 12),
            Text(alert.message, style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            _detail('Category', alert.category),
            _detail('Type', alert.type),
            _detail('Time', Formatters.dayAndTime(alert.time)),
            if (alert.studentId != null) _detail('Student', alert.studentId!),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      provider.dismiss(alert);
                      Navigator.pop(sheet);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.errorColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: alert.isResolved
                        ? null
                        : () {
                            provider.resolve(alert);
                            Navigator.pop(sheet);
                          },
                    icon: const Icon(Icons.check),
                    label: Text(alert.isResolved ? 'Resolved' : 'Mark resolved'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            ),
            Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

class _SeverityBadge extends StatelessWidget {
  final String severity;

  const _SeverityBadge({required this.severity});

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(severity, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
