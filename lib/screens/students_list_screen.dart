import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../constants/app_theme.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../utils/formatters.dart';
import 'add_student_screen.dart';
import 'student_profile_screen.dart';

class StudentsListScreen extends StatefulWidget {
  const StudentsListScreen({super.key});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final p = context.read<StudentProvider>();
      p.search('');
      if (p.all.isEmpty) p.load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<StudentProvider>();
    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Students',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort, color: AppTheme.textPrimary),
            onPressed: () {
              _showSortOptions();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          _buildSearchBar(),
          
          // Filter Chips
          _buildFilterBar(),
          
          // Summary Stats
          _buildSummaryBar(),
          
          // Students List
          Expanded(
            child: _buildStudentsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add student',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddStudentScreen()),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: AppTheme.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search by name or ID...',
          hintStyle: const TextStyle(color: AppTheme.textSecondary),
          prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                  onPressed: () {
                    _searchController.clear();
                    context.read<StudentProvider>().search('');
                  },
                )
              : null,
          filled: true,
          fillColor: AppTheme.cardBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) => context.read<StudentProvider>().search(value),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: context.read<StudentProvider>().filterOptions.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final provider = context.read<StudentProvider>();
          final filter = provider.filterOptions[index];
          final isSelected = filter == provider.filter;
          
          return FilterChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (selected) {
              provider.setFilter(filter);
            },
            selectedColor: AppTheme.secondaryColor,
            backgroundColor: AppTheme.cardBackground,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
            side: BorderSide(
              color: isSelected ? AppTheme.secondaryColor : AppTheme.textSecondary.withValues(alpha: 0.3),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryBar() {
    final p = context.read<StudentProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppTheme.cardBackground,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Total', '${p.total}', AppTheme.secondaryColor),
          _buildSummaryItem('Active', '${p.activeCount}', AppTheme.successColor),
          _buildSummaryItem('Inside', '${p.insideCount}', AppTheme.successColor),
          _buildSummaryItem('Outside', '${p.outsideCount}', AppTheme.errorColor),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentsList() {
    final provider = context.read<StudentProvider>();
    if (provider.loading && provider.all.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }
    if (provider.error != null && provider.all.isEmpty) {
      return Center(child: Text(provider.error!, style: const TextStyle(color: AppTheme.errorColor)));
    }
    final students = provider.visible;
    if (students.isEmpty) {
      return const Center(
        child: Text('No students match your search', style: TextStyle(color: AppTheme.textSecondary)),
      );
    }
    return RefreshIndicator(
      color: AppTheme.primaryColor,
      onRefresh: provider.load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: students.length,
        itemBuilder: (context, index) => _buildStudentCard(_toMap(students[index])),
      ),
    );
  }

  Map<String, dynamic> _toMap(Student s) => {
        'id': s.id,
        'name': s.fullName,
        'group': s.group,
        'status': s.status,
        'location': s.boundaryStatus,
        'device': s.deviceName ?? 'No device',
        'usage': Formatters.duration(s.todayUsage),
        'initials': s.fullName.trim().split(RegExp(r'\s+')).map((w) => w[0]).take(2).join().toUpperCase(),
      };

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final isOutside = student['location'] == AppConstants.boundaryOutside;
    final isOffline = student['status'] == AppConstants.statusOffline;
    
    Color locationColor;
    IconData locationIcon;
    
    switch (student['location']) {
      case AppConstants.boundaryInside:
        locationColor = AppTheme.successColor;
        locationIcon = Icons.check_circle;
        break;
      case AppConstants.boundaryOutside:
        locationColor = AppTheme.errorColor;
        locationIcon = Icons.warning;
        break;
      default:
        locationColor = AppTheme.textSecondary;
        locationIcon = Icons.help_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOutside
              ? AppTheme.errorColor.withValues(alpha: 0.3)
              : AppTheme.textSecondary.withValues(alpha: 0.1),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppTheme.secondaryColor.withValues(alpha: 0.2),
              child: Text(
                student['initials'] as String,
                style: const TextStyle(
                  color: AppTheme.secondaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: locationColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.cardBackground,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          student['name'] as String,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  student['id'] as String,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    student['group'] as String,
                    style: const TextStyle(
                      color: AppTheme.secondaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.phone_android,
                  color: AppTheme.textSecondary,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    student['device'] as String,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: locationColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    locationIcon,
                    color: locationColor,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    student['location'] as String,
                    style: TextStyle(
                      color: locationColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isOffline ? AppTheme.textSecondary : AppTheme.successColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        onTap: () {
          _showStudentDetails(student);
        },
      ),
    );
  }

  void _showStudentDetails(Map<String, dynamic> student) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Student Details',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildDetailRow('Student ID', student['id'] as String),
              _buildDetailRow('Name', student['name'] as String),
              _buildDetailRow('Group', student['group'] as String),
              _buildDetailRow('Status', student['status'] as String),
              _buildDetailRow('Location', student['location'] as String),
              _buildDetailRow('Device', student['device'] as String),
              _buildDetailRow('Usage today', student['usage'] as String),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _openProfile(student);
                      },
                      icon: const Icon(Icons.person, size: 18),
                      label: const Text('View Profile'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _openProfile(student, tab: 1);
                      },
                      icon: const Icon(Icons.analytics, size: 18),
                      label: const Text('View Usage'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: AppTheme.textSecondary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort By',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha, color: AppTheme.secondaryColor),
                title: const Text('Name (A-Z)', style: TextStyle(color: AppTheme.textPrimary)),
                onTap: () {
                  context.read<StudentProvider>().setSort(StudentSort.name);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.numbers, color: AppTheme.secondaryColor),
                title: const Text('Student ID', style: TextStyle(color: AppTheme.textPrimary)),
                onTap: () {
                  context.read<StudentProvider>().setSort(StudentSort.id);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.group, color: AppTheme.secondaryColor),
                title: const Text('Group', style: TextStyle(color: AppTheme.textPrimary)),
                onTap: () {
                  context.read<StudentProvider>().setSort(StudentSort.group);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.location_on, color: AppTheme.secondaryColor),
                title: const Text('Location Status', style: TextStyle(color: AppTheme.textPrimary)),
                onTap: () {
                  context.read<StudentProvider>().setSort(StudentSort.location);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openProfile(Map<String, dynamic> student, {int tab = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentProfileScreen(
          studentId: student['id'] as String,
          studentName: student['name'] as String,
          initialTab: tab,
        ),
      ),
    );
  }
}
