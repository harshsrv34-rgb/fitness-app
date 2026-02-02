import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/health_data.dart';
import '../../providers/health_provider.dart';
import '../widgets/widgets.dart';

/// Main dashboard screen with health score and quick actions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  @override
  void initState() {
    super.initState();
    // Initialize health provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HealthProvider>().initialize();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _DashboardTab(),
          _VitalsTab(),
          _HistoryTab(),
          _ProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.glassBorder, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded),
              label: 'Vitals',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timeline_rounded),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashboard tab with health score and quick actions
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();
  
  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, health, child) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Back',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          health.userProfile.name.isEmpty 
                              ? 'User' 
                              : health.userProfile.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.notifications_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                // Health Score Ring
                HealthScoreRing(score: health.healthScore),
                
                const SizedBox(height: 30),
                
                // Quick Actions Grid (4 buttons max per design spec)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    QuickActionButton(
                      icon: Icons.monitor_heart_outlined,
                      label: 'Log Vitals',
                      color: AppColors.neonCyan,
                      onTap: () => _navigateToVitals(context),
                    ),
                    QuickActionButton(
                      icon: Icons.directions_run_rounded,
                      label: 'Start Workout',
                      color: AppColors.neonMagenta,
                      onTap: () => _showWorkoutDialog(context),
                    ),
                    SOSButton(
                      onPressed: () => _triggerSOS(context, health),
                    ),
                    QuickActionButton(
                      icon: Icons.smart_toy_outlined,
                      label: 'AI Chat',
                      color: AppColors.neonLime,
                      onTap: () => _showAIChatPlaceholder(context),
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                // Today's Stats
                Text(
                  "Today's Stats",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.directions_walk,
                        value: '${health.steps}',
                        label: 'STEPS',
                        iconColor: AppColors.neonCyan,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.local_fire_department,
                        value: '${health.calories}',
                        label: 'KCAL',
                        iconColor: AppColors.neonOrange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.bedtime_outlined,
                        value: '${health.sleepMinutes ~/ 60}h',
                        label: 'SLEEP',
                        iconColor: AppColors.neonMagenta,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Step counter status
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        health.stepStatus == 'Active' 
                            ? Icons.check_circle 
                            : Icons.info_outline,
                        color: health.stepStatus == 'Active' 
                            ? AppColors.healthGood 
                            : AppColors.healthWarning,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Step Counter: ${health.stepStatus}',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _navigateToVitals(BuildContext context) {
    // Show guidance to use bottom nav
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tap "Vitals" in bottom navigation to log')),
    );
  }
  
  void _showWorkoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Start Workout', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.directions_run, color: AppColors.neonCyan),
              title: Text('Running', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Running workout started!')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.self_improvement, color: AppColors.neonMagenta),
              title: Text('Yoga', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Yoga session started!')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.fitness_center, color: AppColors.neonLime),
              title: Text('Gym', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gym workout started!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _triggerSOS(BuildContext context, HealthProvider health) async {
    final emergencyContact = health.userProfile.emergencyContact;
    
    if (emergencyContact != null && emergencyContact.isNotEmpty) {
      final uri = Uri.parse('tel:$emergencyContact');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } else {
      // Default emergency number
      final uri = Uri.parse('tel:112');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Emergency call initiated!'),
          backgroundColor: AppColors.sosRed,
        ),
      );
    }
  }
  
  void _showAIChatPlaceholder(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('AI Health Assistant', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'AI Chat feature coming in v2.0!\n\nThis will include:\n• Symptom checker\n• Health advice\n• Medicine reminders',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: AppColors.neonCyan)),
          ),
        ],
      ),
    );
  }
}

/// Vitals logging tab
class _VitalsTab extends StatefulWidget {
  const _VitalsTab();
  
  @override
  State<_VitalsTab> createState() => _VitalsTabState();
}

class _VitalsTabState extends State<_VitalsTab> {
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _glucoseController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _weightController = TextEditingController();
  
  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _glucoseController.dispose();
    _heartRateController.dispose();
    _weightController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Log Vitals',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Track your health metrics',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Blood Pressure Section
            _buildSectionHeader('Blood Pressure', Icons.monitor_heart),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    controller: _systolicController,
                    label: 'Systolic',
                    hint: '120',
                    suffix: 'mmHg',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputField(
                    controller: _diastolicController,
                    label: 'Diastolic',
                    hint: '80',
                    suffix: 'mmHg',
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Glucose Section
            _buildSectionHeader('Blood Glucose', Icons.water_drop),
            const SizedBox(height: 12),
            _buildInputField(
              controller: _glucoseController,
              label: 'Glucose Level',
              hint: '100',
              suffix: 'mg/dL',
            ),
            
            const SizedBox(height: 24),
            
            // Heart Rate Section
            _buildSectionHeader('Heart Rate', Icons.favorite),
            const SizedBox(height: 12),
            _buildInputField(
              controller: _heartRateController,
              label: 'Heart Rate',
              hint: '72',
              suffix: 'BPM',
            ),
            
            const SizedBox(height: 24),
            
            // Weight Section
            _buildSectionHeader('Weight', Icons.monitor_weight),
            const SizedBox(height: 12),
            _buildInputField(
              controller: _weightController,
              label: 'Weight',
              hint: '70',
              suffix: 'kg',
            ),
            
            const SizedBox(height: 40),
            
            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveVitals,
                child: const Text('Save Vitals'),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.neonCyan, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
  
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        suffixStyle: TextStyle(color: AppColors.textMuted),
      ),
    );
  }
  
  void _saveVitals() {
    final health = context.read<HealthProvider>();
    
    final vitals = VitalsData(
      systolic: int.tryParse(_systolicController.text),
      diastolic: int.tryParse(_diastolicController.text),
      glucose: int.tryParse(_glucoseController.text),
      heartRate: int.tryParse(_heartRateController.text),
      weight: double.tryParse(_weightController.text),
      timestamp: DateTime.now(),
    );
    
    health.logVitals(vitals);
    
    // Clear fields
    _systolicController.clear();
    _diastolicController.clear();
    _glucoseController.clear();
    _heartRateController.clear();
    _weightController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Vitals saved successfully!'),
        backgroundColor: AppColors.healthGood,
      ),
    );
  }
}

/// History tab
class _HistoryTab extends StatelessWidget {
  const _HistoryTab();
  
  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(
      builder: (context, health, child) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health History',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  'Your vitals over time',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                Expanded(
                  child: health.vitalsHistory.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.timeline_rounded,
                                size: 64,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No vitals logged yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start logging to see your history',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: health.vitalsHistory.length,
                          itemBuilder: (context, index) {
                            final vitals = health.vitalsHistory[index];
                            return _buildVitalsCard(vitals);
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildVitalsCard(VitalsData vitals) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(vitals.timestamp),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.neonCyan,
                ),
              ),
              Text(
                _formatTime(vitals.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              if (vitals.systolic != null && vitals.diastolic != null)
                _buildVitalChip('BP', '${vitals.systolic}/${vitals.diastolic}', AppColors.neonCyan),
              if (vitals.glucose != null)
                _buildVitalChip('Glucose', '${vitals.glucose}', AppColors.neonMagenta),
              if (vitals.heartRate != null)
                _buildVitalChip('HR', '${vitals.heartRate}', AppColors.neonOrange),
              if (vitals.weight != null)
                _buildVitalChip('Weight', '${vitals.weight}kg', AppColors.neonLime),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildVitalChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return 'Today';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.day == yesterday.day && date.month == yesterday.month && date.year == yesterday.year) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}/${date.year}';
  }
  
  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

/// Profile tab
class _ProfileTab extends StatefulWidget {
  const _ProfileTab();
  
  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _emergencyController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }
  
  void _loadProfile() {
    final health = context.read<HealthProvider>();
    _nameController.text = health.userProfile.name;
    _ageController.text = health.userProfile.age > 0 ? '${health.userProfile.age}' : '';
    _heightController.text = health.userProfile.height > 0 ? '${health.userProfile.height}' : '';
    _weightController.text = health.userProfile.weight > 0 ? '${health.userProfile.weight}' : '';
    _emergencyController.text = health.userProfile.emergencyContact ?? '';
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Your health profile',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Profile avatar
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: AppColors.background,
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            _buildTextField(_nameController, 'Name', Icons.person_outline),
            const SizedBox(height: 16),
            _buildTextField(_ageController, 'Age', Icons.cake_outlined, isNumber: true),
            const SizedBox(height: 16),
            _buildTextField(_heightController, 'Height (cm)', Icons.height, isNumber: true),
            const SizedBox(height: 16),
            _buildTextField(_weightController, 'Weight (kg)', Icons.monitor_weight_outlined, isNumber: true),
            const SizedBox(height: 16),
            _buildTextField(_emergencyController, 'Emergency Contact', Icons.emergency, isPhone: true),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveProfile,
                child: const Text('Save Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
    bool isPhone = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber 
          ? TextInputType.number 
          : isPhone 
              ? TextInputType.phone 
              : TextInputType.text,
      style: TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.neonCyan),
      ),
    );
  }
  
  void _saveProfile() {
    final health = context.read<HealthProvider>();
    
    final profile = UserProfile(
      name: _nameController.text,
      age: int.tryParse(_ageController.text) ?? 0,
      height: double.tryParse(_heightController.text) ?? 0,
      weight: double.tryParse(_weightController.text) ?? 0,
      emergencyContact: _emergencyController.text.isEmpty ? null : _emergencyController.text,
    );
    
    health.updateProfile(profile);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile saved successfully!'),
        backgroundColor: AppColors.healthGood,
      ),
    );
  }
}
