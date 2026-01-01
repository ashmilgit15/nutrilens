import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nutrilens_ai/core/theme/app_theme.dart';
import 'package:nutrilens_ai/shared/models/user_goal.dart';
import 'package:nutrilens_ai/features/profile/goal_provider.dart';
import 'package:nutrilens_ai/core/services/auth_service.dart';

class BioProfileScreen extends ConsumerStatefulWidget {
  const BioProfileScreen({super.key});

  @override
  ConsumerState<BioProfileScreen> createState() => _BioProfileScreenState();
}

class _BioProfileScreenState extends ConsumerState<BioProfileScreen> {
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _ageController;
  
  GoalType _selectedGoal = GoalType.maintainWeight;
  String _selectedGender = 'Male';
  String _selectedActivity = 'Moderate';

  @override
  void initState() {
    super.initState();
    final goal = ref.read(goalProvider);
    _weightController = TextEditingController(text: goal?.currentWeight.toString() ?? '70');
    _heightController = TextEditingController(text: goal?.height.toString() ?? '170');
    _ageController = TextEditingController(text: goal?.age.toString() ?? '25');
    _selectedGoal = goal?.goalType ?? GoalType.maintainWeight;
    _selectedGender = goal?.gender ?? 'Male';
    _selectedActivity = goal?.activityLevel ?? 'Moderate';
  }

  Future<void> _save() async {
    await ref.read(goalProvider.notifier).saveAssessment(
      type: _selectedGoal,
      currentWeight: double.tryParse(_weightController.text) ?? 70.0,
      targetWeight: double.tryParse(_weightController.text) ?? 70.0,
      height: double.tryParse(_heightController.text) ?? 170.0,
      age: int.tryParse(_ageController.text) ?? 25,
      gender: _selectedGender,
      activity: _selectedActivity,
    );
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bio-Profile Synced! 🧬'), backgroundColor: AppTheme.healthGreen, behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(goalProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBioStatusCard(user, goal),
                  const SizedBox(height: 48),
                  Text('Core Objective', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  _buildGoalSelector(),
                  const SizedBox(height: 48),
                  Text('Body Metrics', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  _buildMetricInput('Weight', 'KG', _weightController, Icons.monitor_weight_rounded),
                  _buildMetricInput('Height', 'CM', _heightController, Icons.height_rounded),
                  _buildMetricInput('Age', 'YRS', _ageController, Icons.cake_rounded),
                  const SizedBox(height: 48),
                  _buildChoiceSection('Gender', ['Male', 'Female'], _selectedGender, (v) => setState(() => _selectedGender = v!)),
                  const SizedBox(height: 32),
                  _buildChoiceSection('Activity Level', ['Sedentary', 'Light', 'Moderate', 'Active', 'Extremely'], _selectedActivity, (v) => setState(() => _selectedActivity = v!)),
                  const SizedBox(height: 64),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _save,
                      child: const Text('Save Bio-Pulse'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: TextButton(
                      onPressed: () => ref.read(authServiceProvider).signOut(),
                      child: Text('Sign Out', style: GoogleFonts.outfit(color: AppTheme.accent, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppTheme.background,
      flexibleSpace: FlexibleSpaceBar(
        title: Text('Bio-Profile', style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: AppTheme.textDark)),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 24, bottom: 20),
      ),
    );
  }

  Widget _buildBioStatusCard(dynamic user, UserGoal? goal) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: AppTheme.glassDecoration().copyWith(gradient: LinearGradient(colors: [Colors.white, AppTheme.primary.withOpacity(0.05)])),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 80, height: 80,
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.healthGradient),
                child: CircleAvatar(radius: 36, backgroundColor: Colors.white, child: Icon(Icons.person_outline_rounded, size: 40, color: AppTheme.primary.withOpacity(0.5))),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.displayName ?? 'Health Pioneer', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900)),
                    Text('Metabolic Level: Premium', style: GoogleFonts.outfit(color: AppTheme.textGrey, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statusMini('BMR', '${goal?.bmr.toInt() ?? "---"}'),
              _statusMini('TDEE', '${goal?.tdee.toInt() ?? "---"}'),
              _statusMini('Targets', '${goal?.dailyCalorieTarget.toInt() ?? "---"}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusMini(String l, String v) => Column(children: [
    Text(v, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary)),
    Text(l, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textGrey)),
  ]);

  Widget _buildMetricInput(String l, String u, TextEditingController c, IconData i) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: AppTheme.premiumShadow),
    child: Row(
      children: [
        Icon(i, color: AppTheme.primary.withOpacity(0.5)),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textGrey)),
              TextField(
                controller: c,
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
                decoration: InputDecoration(isDense: true, contentPadding: EdgeInsets.zero, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, suffixText: ' $u', suffixStyle: GoogleFonts.outfit(fontSize: 14)),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildGoalSelector() {
    return Row(
      children: GoalType.values.map((type) {
        final isSelected = _selectedGoal == type;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedGoal = type),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.healthGradient : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isSelected ? [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 15)] : AppTheme.premiumShadow,
              ),
              child: Column(
                children: [
                  Icon(
                    type == GoalType.loseWeight ? Icons.trending_down_rounded : (type == GoalType.gainWeight ? Icons.trending_up_rounded : Icons.balance_rounded),
                    color: isSelected ? Colors.white : AppTheme.textGrey,
                  ),
                  const SizedBox(height: 8),
                  Text(type.name.toUpperCase(), style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w900, color: isSelected ? Colors.white : AppTheme.textGrey)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChoiceSection(String label, List<String> options, String selected, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ChoiceChip(
                label: Text(opt.toUpperCase(), style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 12)),
                selected: selected == opt,
                onSelected: (s) => onChanged(opt),
                selectedColor: AppTheme.primary,
                labelStyle: TextStyle(color: selected == opt ? Colors.white : AppTheme.textGrey),
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}
