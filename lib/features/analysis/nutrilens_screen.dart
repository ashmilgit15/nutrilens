import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nutrilens_ai/core/theme/app_theme.dart';
import 'package:nutrilens_ai/features/analysis/vision_service.dart';
import 'package:nutrilens_ai/features/analysis/nutrient_provider.dart';
import 'package:nutrilens_ai/shared/models/calorie_log.dart';

class NutriLensScreen extends ConsumerStatefulWidget {
  const NutriLensScreen({super.key});

  @override
  ConsumerState<NutriLensScreen> createState() => _NutriLensScreenState();
}

class _NutriLensScreenState extends ConsumerState<NutriLensScreen> {
  final _picker = ImagePicker();
  final _visionService = NutriLensVisionService();
  final _textController = TextEditingController();
  
  bool _isAnalyzing = false;
  File? _selectedImage;
  Map<String, dynamic>? _analysisResult;

  Future<void> _analyze(File? image, {String? text}) async {
    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
    });

    try {
      final result = await _visionService.analyzeFood(image, text: text);
      setState(() => _analysisResult = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e'), backgroundColor: AppTheme.accent),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _captureFood(ImageSource source) async {
    final image = await _picker.pickImage(source: source, imageQuality: 85);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
      await _analyze(_selectedImage);
    }
  }

  void _saveLog() {
    if (_analysisResult == null) return;

    final log = CalorieLog(
      foodName: _analysisResult!['foodName'] ?? 'Unknown',
      totalCalories: _analysisResult!['totalCalories'] ?? 0,
      protein: (_analysisResult!['protein'] ?? 0.0).toDouble(),
      carbs: (_analysisResult!['carbs'] ?? 0.0).toDouble(),
      fat: (_analysisResult!['fat'] ?? 0.0).toDouble(),
      timestamp: DateTime.now(),
      analysisNotes: _analysisResult!['analysisNotes'],
    );

    ref.read(nutrientProvider.notifier).addLog(log);
    
    setState(() {
      _selectedImage = null;
      _analysisResult = null;
      _textController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Meal locked into your pulse! 🚀'), 
        backgroundColor: AppTheme.healthGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          _buildLensBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildHeader(),
                  const SizedBox(height: 32),
                  if (_selectedImage != null || _isAnalyzing || _analysisResult != null)
                    _buildDynamicLensView()
                  else
                    _buildEmptyVisionState(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildInteractionBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildLensBackground() {
    return Positioned(
      top: -100,
      right: -100,
      child: Container(
        width: 400,
        height: 400,
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.03),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('NutriLens', style: GoogleFonts.outfit(fontSize: 34, fontWeight: FontWeight.w900, color: AppTheme.textDark)),
            Text('Spatial AI Analysis', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textGrey)),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: AppTheme.premiumShadow),
          child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.primary),
        ),
      ],
    );
  }

  Widget _buildEmptyVisionState() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: double.infinity,
          height: 340,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(48),
            boxShadow: AppTheme.premiumShadow,
            border: Border.all(color: AppTheme.primary.withOpacity(0.05)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPulseIcon(),
              const SizedBox(height: 32),
              Text('Vision Inactive', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Aim your lens at your meal or describe it below for instant molecular breakdown.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(fontSize: 15, color: AppTheme.textGrey, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPulseIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        ...List.generate(3, (i) => Container(
          width: 80 + (i * 30.0),
          height: 80 + (i * 30.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primary.withOpacity(0.1 / (i + 1))),
          ),
        )),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(gradient: AppTheme.healthGradient, shape: BoxShape.circle),
          child: const Icon(Icons.camera_rounded, size: 32, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildDynamicLensView() {
    return Column(
      children: [
        if (_selectedImage != null)
          _buildImageContainer(),
        const SizedBox(height: 24),
        if (_isAnalyzing)
          _buildAnalysisLoader()
        else if (_analysisResult != null)
          _buildResultGlassCard(),
      ],
    );
  }

  Widget _buildImageContainer() {
    return Container(
      height: 340,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        image: DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Stack(
        children: [
          Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), gradient: LinearGradient(colors: [Colors.black.withOpacity(0.3), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter))),
          if (_analysisResult != null) ..._buildMolecularTags(),
        ],
      ),
    );
  }

  List<Widget> _buildMolecularTags() {
    return [
      _posTag(top: 40, left: 40, text: 'Calorie Density: High'),
      _posTag(bottom: 40, right: 40, text: 'Primary Macro: ${(_analysisResult!['protein'] > _analysisResult!['carbs']) ? "Protein" : "Carbs"}'),
    ];
  }

  Widget _posTag({double? top, double? bottom, double? left, double? right, required String text}) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: AppTheme.glassDecoration(opacity: 0.2),
        child: Text(text, style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildAnalysisLoader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('Running molecular scan...', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppTheme.primary)),
        ],
      ),
    );
  }

  Widget _buildResultGlassCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: AppTheme.glassDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(_analysisResult!['foodName'] ?? 'Detected Meal', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w900))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: AppTheme.healthGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text('${_analysisResult!['totalCalories']} KCAL', style: GoogleFonts.outfit(color: AppTheme.healthGreen, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildMacroStrip(),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 24),
          Text('NutriLens Advice', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 18, color: AppTheme.primary)),
          const SizedBox(height: 8),
          Text(_analysisResult!['analysisNotes'] ?? '', style: GoogleFonts.outfit(fontSize: 15, color: AppTheme.textGrey, height: 1.6)),
          const SizedBox(height: 40),
          _buildResultActions(),
        ],
      ),
    );
  }

  Widget _buildMacroStrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _macroStat('Protein', '${_analysisResult!['protein']}g', AppTheme.accent),
        _macroStat('Carbs', '${_analysisResult!['carbs']}g', Colors.purple),
        _macroStat('Fat', '${_analysisResult!['fat']}g', Colors.orange),
      ],
    );
  }

  Widget _macroStat(String l, String v, Color c) {
    return Column(
      children: [
        Text(v, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: c)),
        Text(l, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textGrey)),
      ],
    );
  }

  Widget _buildResultActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => setState(() { _selectedImage = null; _analysisResult = null; }),
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
            child: const Text('Discard'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveLog,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
            child: const Text('Log Meal'),
          ),
        ),
      ],
    );
  }

  Widget _buildInteractionBar() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSearchField(),
          const SizedBox(height: 20),
          _buildModeSelector(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(24)),
      child: TextField(
        controller: _textController,
        onSubmitted: (v) => _analyze(null, text: v),
        decoration: InputDecoration(
          hintText: 'Describe your meal...',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          prefixIcon: const Icon(Icons.edit_note_rounded, color: AppTheme.primary),
          suffixIcon: IconButton(onPressed: () => _analyze(null, text: _textController.text), icon: const Icon(Icons.send_rounded, color: AppTheme.primary)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Row(
      children: [
        Expanded(child: _modeBtn('Camera', Icons.camera_alt_rounded, AppTheme.primary, () => _captureFood(ImageSource.camera))),
        const SizedBox(width: 16),
        Expanded(child: _modeBtn('Gallery', Icons.photo_library_rounded, AppTheme.textDark, () => _captureFood(ImageSource.gallery))),
      ],
    );
  }

  Widget _modeBtn(String l, IconData i, Color c, VoidCallback t) {
    return ElevatedButton.icon(
      onPressed: t, icon: Icon(i, size: 20), label: Text(l),
      style: ElevatedButton.styleFrom(backgroundColor: c, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    );
  }
}
