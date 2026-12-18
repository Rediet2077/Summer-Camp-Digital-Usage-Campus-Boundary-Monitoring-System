import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_theme.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/session_actions.dart';
import '../providers/student_provider.dart';
import '../utils/formatters.dart';
import 'add_student_screen.dart';
import 'device_registration_screen.dart';
import 'permissions_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'students_list_screen.dart';
import 'usage_analytics_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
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
          'My Profile',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Profile Header
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user.status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Menu Items
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.person_outline,
                    title: 'My Information',
                    onTap: () => _showInfo(context, user),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  _buildMenuItem(
                    context,
                    icon: Icons.phone_android,
                    title: 'My Devices',
                    onTap: () => _showDevices(context),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  _buildMenuItem(
                    context,
                    icon: Icons.bar_chart,
                    title: 'My Usage Summary',
                    onTap: () => _push(context, const UsageAnalyticsScreen()),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  _buildMenuItem(
                    context,
                    icon: Icons.calendar_today,
                    title: 'Camp Schedule',
                    onTap: () => _showSchedule(context),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  _buildMenuItem(
                    context,
                    icon: Icons.security,
                    title: 'Privacy Information',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PermissionsScreen()),
                      );
                    },
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  _buildMenuItem(
                    context,
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    onTap: () => _showHelp(context),
                  ),
                ],
              ),
            ),
            if (user.isStaff) ...[
              const SizedBox(height: 24),
              _buildStaffTools(context),
            ],
            const SizedBox(height: 24),
            
            // Settings Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: AppTheme.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.settings, color: AppTheme.primaryColor, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // Logout Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _showLogoutDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primaryColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext outerContext) {
    showDialog(
      context: outerContext,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                logoutAndReset(outerContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget _buildStaffTools(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Staff Tools',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
          ),
          _buildMenuItem(context, icon: Icons.groups_outlined, title: 'Students', onTap: () {
            context.read<StudentProvider>().setFilter('All');
            _push(context, const StudentsListScreen());
          }),
          Divider(height: 1, color: Colors.grey.shade200),
          _buildMenuItem(context,
              icon: Icons.person_add_alt, title: 'Add Student', onTap: () => _push(context, const AddStudentScreen())),
          Divider(height: 1, color: Colors.grey.shade200),
          _buildMenuItem(context,
              icon: Icons.assessment_outlined, title: 'Reports', onTap: () => _push(context, const ReportsScreen())),
        ],
      ),
    );
  }

  void _sheet(BuildContext context, String title, List<Widget> children) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14))),
            Expanded(
              child: Text(value,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  void _showInfo(BuildContext context, User user) {
    _sheet(context, 'My Information', [
      _row('Full name', user.fullName),
      _row('Email', user.email),
      _row('Role', user.role[0] + user.role.substring(1).toLowerCase()),
      if (user.studentCode != null) _row('Student code', user.studentCode!),
      if (user.group != null) _row('Group', user.group!),
      _row('Status', user.status),
    ]);
  }

  void _showDevices(BuildContext context) {
    final devices = context.read<StudentProvider>().devices;
    _sheet(context, 'My Devices', [
      if (devices.isEmpty)
        const Text('No device is registered yet.', style: TextStyle(color: AppTheme.textSecondary)),
      for (final d in devices)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            d.platform == 'iOS' ? Icons.phone_iphone : d.platform == 'Windows' ? Icons.laptop_windows : Icons.phone_android,
            color: AppTheme.primaryColor,
          ),
          title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
              '${d.platform} • registered ${Formatters.date(d.registeredAt)}'
              '${d.lastSeen != null ? ' • seen ${Formatters.timeAgo(d.lastSeen!).toLowerCase()}' : ''}'),
          trailing: Text(d.status, style: const TextStyle(color: AppTheme.successColor, fontSize: 12)),
        ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            _push(context, const DeviceRegistrationScreen());
          },
          icon: const Icon(Icons.add),
          label: const Text('Register a device'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    ]);
  }

  void _showSchedule(BuildContext context) {
    const schedule = [
      ('06:30', 'Wake up & check-in'),
      ('07:30', 'Breakfast'),
      ('08:30', 'Morning sessions'),
      ('12:30', 'Lunch'),
      ('14:00', 'Afternoon workshops'),
      ('17:00', 'Sports & free time'),
      ('19:00', 'Dinner'),
      ('20:00', 'Evening study'),
      ('22:00', 'Lights out (devices off)'),
    ];
    _sheet(context, 'Camp Schedule', [
      for (final (time, item) in schedule) _row(time, item),
    ]);
  }

  void _showHelp(BuildContext context) {
    _sheet(context, 'Help & Support', [
      const Text(
        'If you have a problem with your device or the app, talk to your camp supervisor. '
        'For an emergency, go to the camp office right away.',
        style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.4),
      ),
      const SizedBox(height: 12),
      _row('Camp office', 'Main building, room 1'),
      _row('Phone', '+251 11 000 0000'),
      _row('Hours', 'Every day, 07:00 - 21:00'),
    ]);
  }
}
