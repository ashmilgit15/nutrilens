import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nutrilens_ai/core/theme/app_theme.dart';
import 'package:nutrilens_ai/shared/models/calorie_log.dart';
import 'package:nutrilens_ai/features/analysis/nutrient_provider.dart';
import 'package:nutrilens_ai/features/profile/goal_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _waterGrams = 0; // Modern apps track water in ml or glasses, let's do ml

  void _addWater(int amount) {
    setState(() => _waterGrams += amount);
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(nutrientProvider);
    final goal = ref.watch(goalProvider);
    
    final dailyTotal = ref.watch(nutrientProvider.notifier).todayCalories;
    final dailyGoal = goal?.dailyCalorieTarget.toInt() ?? 2000;
    final progress = (dailyTotal / dailyGoal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildVisualAppBar(dailyTotal, dailyGoal, progress),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMomentumFeature(),
                  const SizedBox(height: 32),
                  _buildHydrationOrb(),
                  const SizedBox(height: 32),
                  _buildMacroRings(ref),
                  const SizedBox(height: 32),
                  _buildRecentInsights(logs),
                  const SizedBox(height: 120), // Extra padding for dock
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualAppBar(int consumed, int target, double progress) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppTheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppTheme.healthGradient),
          child: Stack(
            children: [
              Positioned(
                right: -50, top: -50,
                child: Container(width: 200, height: 200, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today\'s Flux', style: GoogleFonts.outfit(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('$consumed', style: GoogleFonts.outfit(fontSize: 64, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -2)),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text('/ $target KCAL', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white70)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.white.withOpacity(0.15),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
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

  Widget _buildMomentumFeature() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly Momentum', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
        const SizedBox(height: 16),
        Container(
          height: 140,
          padding: const EdgeInsets.all(24),
          decoration: AppTheme.glassDecoration(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final isToday = i == DateTime.now().weekday - 1;
              final heightPct = [0.4, 0.7, 0.5, 0.9, 0.6, 0.8, 0.4][i]; // Mock data
              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 12,
                    height: 60 * heightPct,
                    decoration: BoxDecoration(
                      gradient: isToday ? AppTheme.energyGradient : null,
                      color: isToday ? null : AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][i], 
                    style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w800, color: isToday ? AppTheme.primary : AppTheme.textGrey)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildHydrationOrb() {
    final waterTarget = 3000;
    final waterProgress = (_waterGrams / waterTarget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassDecoration().copyWith(
        gradient: LinearGradient(
          colors: [Colors.white, AppTheme.liquidBlue.withOpacity(0.05)],
        ),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80, height: 80,
                child: CircularProgressIndicator(
                  value: waterProgress,
                  strokeWidth: 8,
                  backgroundColor: AppTheme.liquidBlue.withOpacity(0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.liquidBlue),
                ),
              ),
              const Icon(Icons.water_drop_rounded, color: AppTheme.liquidBlue, size: 32),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hydration Liquid', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
                Text('$_waterGrams / $waterTarget ml', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textGrey)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _waterBtn('+250ml', () => _addWater(250)),
                    const SizedBox(width: 8),
                    _waterBtn('+500ml', () => _addWater(500)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _waterBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.liquidBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w900, color: AppTheme.liquidBlue)),
      ),
    );
  }

  Widget _buildMacroRings(WidgetRef ref) {
    final protein = ref.watch(nutrientProvider.notifier).todayProtein;
    final carbs = ref.watch(nutrientProvider.notifier).todayCarbs;
    final fat = ref.watch(nutrientProvider.notifier).todayFat;
    final goal = ref.watch(goalProvider);
    final targets = goal?.macroTargets ?? {'protein': 120.0, 'carbs': 180.0, 'fat': 60.0};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Macronutrients', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _macroCard('Protein', protein, targets['protein']!, AppTheme.accent),
            _macroCard('Carbs', carbs, targets['carbs']!, Colors.purple),
            _macroCard('Fat', fat, targets['fat']!, Colors.orange),
          ],
        ),
      ],
    );
  }

  Widget _macroCard(String label, double val, double target, Color color) {
    final prog = (val / target).clamp(0.0, 1.0);
    return Container(
      width: 105,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: AppTheme.premiumShadow),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(width: 45, height: 45, child: CircularProgressIndicator(value: prog, strokeWidth: 5, backgroundColor: color.withOpacity(0.1), valueColor: AlwaysStoppedAnimation(color))),
              Text('${(prog * 100).toInt()}%', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w900, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          Text('${val.toInt()}g', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w900)),
          Text(label, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.textGrey)),
        ],
      ),
    );
  }

  Widget _buildRecentInsights(List<CalorieLog> logs) {
    final todayLogs = logs.where((l) => l.timestamp.day == DateTime.now().day).toList().reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Daily Timeline', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
            TextButton(onPressed: () {}, child: Text('History', style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: AppTheme.primary))),
          ],
        ),
        const SizedBox(height: 12),
        if (todayLogs.isEmpty)
          _buildEmptyTimeline()
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: todayLogs.length,
            itemBuilder: (context, index) => _timelineTile(todayLogs[index]),
          ),
      ],
    );
  }

  Widget _buildEmptyTimeline() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), border: Border.all(color: AppTheme.primary.withOpacity(0.05))),
      child: Column(children: [
        Icon(Icons.auto_awesome_rounded, color: AppTheme.primary.withOpacity(0.2), size: 40),
        const SizedBox(height: 12),
        Text('Waiting for your first scan...', style: GoogleFonts.outfit(color: AppTheme.textGrey, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _timelineTile(CalorieLog log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: AppTheme.premiumShadow),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.restaurant_rounded, color: AppTheme.primary, size: 20)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(log.foodName, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${log.timestamp.hour}:${log.timestamp.minute.toString().padLeft(2, '0')}', style: GoogleFonts.outfit(fontSize: 14, color: AppTheme.textGrey, fontWeight: FontWeight.w600)),
          ])),
          Text('+${log.totalCalories}', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primary)),
        ],
      ),
    );
  }
}
