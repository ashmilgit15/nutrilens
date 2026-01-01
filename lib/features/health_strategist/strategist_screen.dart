import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:nutrilens_ai/core/theme/app_theme.dart';
import 'package:nutrilens_ai/features/profile/goal_provider.dart';
import 'package:nutrilens_ai/core/services/multi_ai_service.dart';

class StrategistScreen extends ConsumerStatefulWidget {
  const StrategistScreen({super.key});

  @override
  ConsumerState<StrategistScreen> createState() => _StrategistScreenState();
}

class _StrategistScreenState extends ConsumerState<StrategistScreen> {
  String? _plan;
  bool _isGenerating = false;

  Future<void> _generatePlan() async {
    final goal = ref.read(goalProvider);
    if (goal == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please complete your Bio-Profile first!'), behavior: SnackBarBehavior.floating));
      return;
    }

    setState(() => _isGenerating = true);
    
    try {
      final prompt = '''
        Act as the "NutriLens Oracle" using Gemini 2.0. 
        Synthesize a "Future-Self Strategy" for this user:
        - Goal: ${goal.goalType.name}
        - Metrics: ${goal.currentWeight}kg, ${goal.height}cm
        - Metabolic Target: ${goal.dailyCalorieTarget.toInt()} kcal
        
        CULTURAL CONTEXT: Focus specifically on KERALA-STYLE meals (Malayalam/South Indian cuisine) that are healthy and nutrient-dense.
        
        Structure your response in Markdown as follows:
        1. ## THE KERALA VISION: A 30-day projection of physical changes.
        2. ## STRATEGIC PILLARS: 3 dietary rules specifically for Kerala cuisine (e.g., coconut oil usage, portion control).
        3. ## KERALA FUEL: Provide a table of healthy Kerala meals (Breakfast, Lunch, Dinner) including:
           - Meal Name (e.g., Puttu & Kadala, Fish Curry)
           - Macros (High level)
           - Approx. Price in INR (e.g., ₹80)
        4. ## ORACLE TIP: One profound insight for a Malayali health journey.
        
        Keep it visionary, professional, and exciting.
      ''';
      
      final response = await ref.read(aiServiceProvider).generateContent(prompt: prompt);
      setState(() => _plan = response ?? "The Oracle is currently silent. Reconnecting...");
    } catch (e) {
      setState(() => _plan = "Connection to Oracle lost: $e");
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildVisionaryAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isGenerating)
                    _buildNeuralLoom()
                  else if (_plan != null)
                    _buildMarkdownPlan()
                  else
                    _buildOracleIntro(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisionaryAppBar() {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppTheme.background,
      flexibleSpace: FlexibleSpaceBar(
        title: Text('Strategist', style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: AppTheme.textDark)),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 24, bottom: 20),
        background: Opacity(
          opacity: 0.05,
          child: Icon(Icons.psychology_rounded, size: 200, color: AppTheme.primary),
        ),
      ),
    );
  }

  Widget _buildNeuralLoom() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 100),
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text('Consulting Gemini Oracle...', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppTheme.primary)),
          Text('Synthesizing bio-data...', style: GoogleFonts.outfit(color: AppTheme.textGrey)),
        ],
      ),
    );
  }

  Widget _buildOracleIntro() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: AppTheme.glassDecoration(),
          child: Column(
            children: [
              const Icon(Icons.auto_awesome_rounded, size: 64, color: AppTheme.primary),
              const SizedBox(height: 32),
              Text('Unleash Your Strategy', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 16),
              Text(
                'Gemini AI will analyze your bio-profile and log history to project a 30-day health vision and strategic plan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, color: AppTheme.textGrey, height: 1.5),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generatePlan,
                  child: const Text('Generate Strategy'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMarkdownPlan() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: AppTheme.glassDecoration(),
          child: MarkdownBody(
            data: _plan!,
            styleSheet: MarkdownStyleSheet(
              p: GoogleFonts.outfit(fontSize: 16, color: AppTheme.textDark, height: 1.7),
              h1: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.primary),
              h2: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primary),
              listBullet: GoogleFonts.outfit(color: AppTheme.primary, fontWeight: FontWeight.bold),
              blockSpacing: 24,
            ),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _generatePlan,
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
            child: const Text('Refresh Vision'),
          ),
        ),
      ],
    );
  }
}
