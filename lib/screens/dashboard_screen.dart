import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ==================== AppColors ====================
class AppColors {
  // Light theme
  static const background = Color(0xFFF2F4F7);
  static const foreground = Color(0xFF1E293B);
  static const card = Colors.white;
  static const cardForeground = Color(0xFF1E293B);
  static const primary = Color(0xFF1E2A3A);
  static const primaryForeground = Color(0xFFF2F4F7);
  static const accent = Color(0xFF2BA88C); // teal
  static const accentForeground = Colors.white;
  static const muted = Color(0xFFE8ECF0);
  static const mutedForeground = Color(0xFF6B7A8D);
  static const success = Color(0xFF2DA868);
  static const warning = Color(0xFFE8A830);
  static const destructive = Color(0xFFE05555);
  static const info = Color(0xFF3B82F6);
  static const border = Color(0xFFDDE3EA);
}

// ==================== Models ====================
class BranchMetrics {
  final int newBusiness;
  final int renewals;
  final int refunds;
  final int claims;
  final int endorsements;
  final double premiums;

  BranchMetrics({
    required this.newBusiness,
    required this.renewals,
    required this.refunds,
    required this.claims,
    required this.endorsements,
    required this.premiums,
  });
}

final Map<String, BranchMetrics> branchData = {
  'Kenya': BranchMetrics(
    newBusiness: 142,
    renewals: 89,
    refunds: 12,
    claims: 34,
    endorsements: 23,
    premiums: 28500000,
  ),
  'Uganda': BranchMetrics(
    newBusiness: 78,
    renewals: 52,
    refunds: 8,
    claims: 19,
    endorsements: 12,
    premiums: 14200000,
  ),
  'Tanzania': BranchMetrics(
    newBusiness: 95,
    renewals: 67,
    refunds: 5,
    claims: 22,
    endorsements: 17,
    premiums: 18700000,
  ),
};

class RecentActivity {
  final String text;
  final String time;
  final String status; // 'settled' or 'pending'

  RecentActivity(
      {required this.text, required this.time, required this.status});
}

final List<RecentActivity> recentActivities = [
  RecentActivity(
      text: 'Claim #CLM-4521 settled', time: '2 hours ago', status: 'settled'),
  RecentActivity(
      text: 'New policy issued — Motor',
      time: '4 hours ago',
      status: 'pending'),
  RecentActivity(
      text: 'Renewal reminder sent to 12 clients',
      time: '6 hours ago',
      status: 'settled'),
  RecentActivity(
      text: 'Large claim alert — KES 5.2M Marine',
      time: '1 day ago',
      status: 'pending'),
];

// ==================== Provider ====================
class BranchProvider extends ChangeNotifier {
  String _selectedBranch = 'Kenya';

  String get selectedBranch => _selectedBranch;

  void setBranch(String branch) {
    _selectedBranch = branch;
    notifyListeners();
  }
}

// ==================== Dashboard Screen ====================
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _formatCurrency(double val) {
    if (val >= 1000000) return 'KES ${(val / 1000000).toStringAsFixed(1)}M';
    if (val >= 1000) return 'KES ${(val / 1000).toStringAsFixed(0)}K';
    return 'KES ${val.toStringAsFixed(0)}';
  }

  // scale a base font size by the current textScaleFactor
  double _fs(BuildContext context, double size) {
    return size * MediaQuery.textScaleFactorOf(context);
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final color = status == 'settled' ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: _fs(context, 11),
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _metricCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    double? changePercent,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const Spacer(),
              if (changePercent != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: changePercent >= 0
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.destructive.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${changePercent >= 0 ? '+' : ''}${changePercent.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: _fs(context, 10),
                      fontWeight: FontWeight.w600,
                      color: changePercent >= 0
                          ? AppColors.success
                          : AppColors.destructive,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
                fontSize: _fs(context, 16), fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: TextStyle(
                fontSize: _fs(context, 11), color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final branch = context.watch<BranchProvider>().selectedBranch;
    final data = branchData[branch]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'OVERALL PERFORMANCE',
          style: TextStyle(
            fontSize: _fs(context, 11),
            letterSpacing: 1.2,
            fontWeight: FontWeight.w500,
            color: AppColors.mutedForeground,
          ),
        ),
        actions: [
          // Account button
          GestureDetector(
            onTap: () => _showAccountPanel(context),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.accent.withOpacity(0.1),
              child: Icon(Icons.person, size: 18, color: AppColors.accent),
            ),
          ),
          const SizedBox(width: 8),
          // Menu button with Builder to ensure correct Scaffold context
          Builder(
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openEndDrawer(),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.muted,
                child: Icon(Icons.menu, size: 18, color: AppColors.foreground),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      endDrawer: _buildMenuDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Branch Switcher (ChoiceChip based)
            Row(
              children: ['Kenya', 'Uganda', 'Tanzania'].map((branchName) {
                final isActive = branch == branchName;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(branchName,
                        style: TextStyle(fontSize: _fs(context, 12))),
                    selected: isActive,
                    onSelected: (_) =>
                        context.read<BranchProvider>().setBranch(branchName),
                    selectedColor: AppColors.accent,
                    labelStyle: TextStyle(
                      color: isActive
                          ? AppColors.accentForeground
                          : AppColors.mutedForeground,
                      fontWeight: FontWeight.w500,
                    ),
                    backgroundColor: AppColors.muted,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Premium Summary Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Premium — $branch',
                    style: TextStyle(
                      fontSize: _fs(context, 11),
                      color: AppColors.primaryForeground.withOpacity(0.7),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCurrency(data.premiums),
                    style: TextStyle(
                      fontSize: _fs(context, 24),
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryForeground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.arrow_upward,
                          size: 12, color: AppColors.success),
                      const SizedBox(width: 4),
                      Text(
                        '+15.3% vs last month',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.success),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metric Cards Grid (2x3)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _metricCard(
                  context,
                  icon: Icons.description,
                  iconColor: AppColors.accent,
                  value: '${data.newBusiness}',
                  label: 'New Business',
                  changePercent: 12.5,
                ),
                _metricCard(
                  context,
                  icon: Icons.refresh,
                  iconColor: AppColors.info,
                  value: '${data.renewals}',
                  label: 'Renewals',
                  changePercent: 8.2,
                ),
                _metricCard(
                  context,
                  icon: Icons.credit_card,
                  iconColor: AppColors.success,
                  value: _formatCurrency(data.premiums),
                  label: 'Premiums Collected',
                  changePercent: 15.3,
                ),
                _metricCard(
                  context,
                  icon: Icons.shield,
                  iconColor: AppColors.warning,
                  value: '${data.claims}',
                  label: 'Active Claims',
                  changePercent: -3.1,
                ),
                _metricCard(
                  context,
                  icon: Icons.attach_money,
                  iconColor: AppColors.destructive,
                  value: '${data.refunds}',
                  label: 'Refunds',
                  changePercent: -5.0,
                ),
                _metricCard(
                  context,
                  icon: Icons.add_circle_outline,
                  iconColor: AppColors.info,
                  value: '${data.endorsements}',
                  label: 'Endorsements',
                  changePercent: 6.2,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Activity
            Text(
              'Recent Activity',
              style: TextStyle(
                  fontSize: _fs(context, 14), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...recentActivities.map((activity) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity.text,
                              style: TextStyle(
                                  fontSize: _fs(context, 13),
                                  fontWeight: FontWeight.w500),
                            ),
                            Text(
                              activity.time,
                              style: TextStyle(
                                  fontSize: _fs(context, 11),
                                  color: AppColors.mutedForeground),
                            ),
                          ],
                        ),
                      ),
                      _buildStatusBadge(context, activity.status),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Drawer _buildMenuDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.shield),
              title: const Text('Claims'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Premiums'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.trending_up),
              title: const Text('Trends'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {},
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: AppColors.destructive),
              title: Text('Log Out',
                  style: TextStyle(color: AppColors.destructive)),
              onTap: () {
                // close the drawer first
                Navigator.pop(context);
                // navigate to login and clear history so user can't back-navigate
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.accent.withOpacity(0.15),
              child: Icon(Icons.person, size: 28, color: AppColors.accent),
            ),
            const SizedBox(height: 12),
            Text(
              'James Mwangi',
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: _fs(context, 16)),
            ),
            Text(
              'Regional Manager',
              style: TextStyle(
                  fontSize: _fs(context, 12), color: AppColors.mutedForeground),
            ),
            const SizedBox(height: 16),
            _infoRow(context, 'Branch', 'Nairobi HQ'),
            _infoRow(context, 'Employee ID', 'HIC-2847'),
            _infoRow(context, 'Role', 'Admin'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
                color: AppColors.mutedForeground, fontSize: _fs(context, 13)),
          ),
          Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.w500, fontSize: _fs(context, 13)),
          ),
        ],
      ),
    );
  }
}
