import 'package:flutter/material.dart';
import '../services/format_service.dart';
import '../state/aloka_controller.dart';
import '../theme/app_theme.dart';

/// Halaman Onboarding (1x lihat saat aplikasi pertama kali dibuka setelah Splash Screen).
/// Terdiri dari 3 halaman dengan progress dot:
/// - Halaman 1: Sambutan (logo, ilustrasi, tagline, tombol "Ayo Mulai").
/// - Halaman 2: Registrasi Nama Lengkap & Username ("Lewati" / "Lanjut").
/// - Halaman 3: Nama Rencana Bulanan & Uang Saku Bulanan ("Kembali" / "Selesai").
class AlokaOnboardingScreen extends StatefulWidget {
  final AlokaController controller;

  const AlokaOnboardingScreen({
    super.key,
    required this.controller,
  });

  @override
  State<AlokaOnboardingScreen> createState() => _AlokaOnboardingScreenState();
}

class _AlokaOnboardingScreenState extends State<AlokaOnboardingScreen> {
  static const int _totalSteps = 3;

  final TextEditingController _fullnameCtrl = TextEditingController();
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _planNameCtrl = TextEditingController();
  final TextEditingController _budgetCtrl = TextEditingController();

  int _currentStep = 0; // 0: Sambutan, 1: Data Diri, 2: Uang Saku
  bool _isSubmitting = false;

  bool get _canProceedFromProfile =>
      _fullnameCtrl.text.trim().isNotEmpty &&
      _usernameCtrl.text.trim().isNotEmpty;

  bool get _canFinish =>
      (FormatService.parseRupiahInput(_budgetCtrl.text) ?? 0) > 0;

  String get _defaultPlanName =>
      'Anggaran ${FormatService.formatMonthYear(DateTime.now())}';

  @override
  void initState() {
    super.initState();
    _fullnameCtrl.addListener(_onFieldChanged);
    _usernameCtrl.addListener(_onFieldChanged);
    _budgetCtrl.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _fullnameCtrl.removeListener(_onFieldChanged);
    _usernameCtrl.removeListener(_onFieldChanged);
    _budgetCtrl.removeListener(_onFieldChanged);
    _fullnameCtrl.dispose();
    _usernameCtrl.dispose();
    _planNameCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _currentStep = step);
  }

  Future<void> _handleSkip() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      await widget.controller.skipOnboarding();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleFinish() async {
    if (!_canFinish || _isSubmitting) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      final parsedBudget =
          FormatService.parseRupiahInput(_budgetCtrl.text) ?? 0;
      final planName = _planNameCtrl.text.trim().isEmpty
          ? _defaultPlanName
          : _planNameCtrl.text.trim();
      await widget.controller.completeOnboarding(
        fullname: _fullnameCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        monthlyBudget: parsedBudget,
        planName: planName,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentStep > 0) {
          _goToStep(_currentStep - 1);
        }
      },
      child: Scaffold(
        backgroundColor: AlokaColors.background,
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final offset = Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: offset, child: child),
              );
            },
            child: switch (_currentStep) {
              0 => _buildWelcomePage(context),
              1 => _buildProfilePage(context),
              _ => _buildBudgetPage(context),
            },
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // HALAMAN 1: SAMBUTAN
  // ===========================================================================
  Widget _buildWelcomePage(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      key: const ValueKey<int>(0),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        children: [
          // Logo judul Aloka di atas tengah
          Image.asset(
            'assets/images/aloka-title.png',
            height: 34,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
          // Ilustrasi di tengah
          Expanded(
            child: Center(
              child: Image.asset(
                'assets/images/onboarding.png',
                height: screenHeight * 0.42,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Optimize Your Pocket Money Effortlessly',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AlokaColors.charcoal,
                  fontWeight: FontWeight.w800,
                  fontSize: 26,
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Selamat Datang di Aloka',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AlokaColors.textMuted,
                  fontSize: 14.5,
                ),
          ),
          const SizedBox(height: 22),
          const _ProgressDots(currentIndex: 0, total: _totalSteps),
          const SizedBox(height: 28),
          SizedBox(
            width: 220,
            child: ElevatedButton(
              onPressed: () => _goToStep(1),
              style: ElevatedButton.styleFrom(
                backgroundColor: AlokaColors.mustardGold,
                foregroundColor: AlokaColors.charcoal,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Ayo Mulai',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // HALAMAN 2: REGISTRASI DATA DIRI
  // ===========================================================================
  Widget _buildProfilePage(BuildContext context) {
    return Padding(
      key: const ValueKey<int>(1),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: Image.asset(
                      'assets/images/aloka-full.png',
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildHeading(context, 'Selamat datang'),
                  const SizedBox(height: 6),
                  _buildSubheading(
                    context,
                    'Isi nama kamu dulu ya, biar Aloka bisa bantu atur keuanganmu.',
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AlokaColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel('Nama Lengkap'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _fullnameCtrl,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: Budi Santoso',
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _FieldLabel('Username'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _usernameCtrl,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (_canProceedFromProfile) _goToStep(2);
                          },
                          decoration: const InputDecoration(
                            hintText: 'Contoh: budi',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPrivacyNote(context),
                  const SizedBox(height: 18),
                  const Center(
                    child: _ProgressDots(currentIndex: 1, total: _totalSteps),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _isSubmitting ? null : _handleSkip,
                style: TextButton.styleFrom(
                  foregroundColor: AlokaColors.textMuted,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                ),
                child: const Text(
                  'Lewati',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              ElevatedButton.icon(
                onPressed: (_canProceedFromProfile && !_isSubmitting)
                    ? () => _goToStep(2)
                    : null,
                style: _primaryButtonStyle(),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Lanjut'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // HALAMAN 3: NAMA RENCANA & UANG SAKU
  // ===========================================================================
  Widget _buildBudgetPage(BuildContext context) {
    return Padding(
      key: const ValueKey<int>(2),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: Image.asset(
                      'assets/images/aloka-full.png',
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildHeading(context, 'Masukkan uang saku'),
                  const SizedBox(height: 6),
                  _buildSubheading(context, 'Berapa uang saku kamu bulan ini?'),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AlokaColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel('Nama Rencana Bulanan'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _planNameCtrl,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            hintText: _defaultPlanName,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _FieldLabel('Total Uang Saku Bulanan'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _budgetCtrl,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          inputFormatters: const [RupiahInputFormatter()],
                          onSubmitted: (_) {
                            if (_canFinish) _handleFinish();
                          },
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AlokaColors.charcoal,
                              ),
                          decoration: InputDecoration(
                            hintText: '1.500.000',
                            hintStyle: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: AlokaColors.borderSubtle,
                                ),
                            prefixIcon: Padding(
                              padding:
                                  const EdgeInsets.only(left: 16, right: 8),
                              child: Text(
                                'Rp',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AlokaColors.charcoal,
                                    ),
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 0,
                              minHeight: 0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Nominal ini bisa diubah kapan saja di halaman Anggaran.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AlokaColors.textMuted,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Center(
                    child: _ProgressDots(currentIndex: 2, total: _totalSteps),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: _isSubmitting ? null : () => _goToStep(1),
                style: TextButton.styleFrom(
                  foregroundColor: AlokaColors.textMuted,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Kembali'),
              ),
              ElevatedButton.icon(
                onPressed:
                    (_canFinish && !_isSubmitting) ? _handleFinish : null,
                style: _primaryButtonStyle(),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AlokaColors.surfaceWhite,
                        ),
                      )
                    : const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: AlokaColors.mustardGold,
                      ),
                label: const Text('Selesai'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // KOMPONEN BANTU
  // ===========================================================================
  Widget _buildHeading(BuildContext context, String text) {
    return Text(
      text,
      textAlign: TextAlign.left,
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: AlokaColors.charcoal,
            fontWeight: FontWeight.w800,
            fontSize: 26,
          ),
    );
  }

  Widget _buildSubheading(BuildContext context, String text) {
    return Text(
      text,
      textAlign: TextAlign.left,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AlokaColors.textMuted,
            fontSize: 14.5,
            height: 1.4,
          ),
    );
  }

  Widget _buildPrivacyNote(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          size: 14,
          color: AlokaColors.textMuted,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Datamu aman dan hanya digunakan untuk personalisasi profil',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AlokaColors.textMuted,
                  fontSize: 12,
                ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _primaryButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AlokaColors.charcoal,
      disabledBackgroundColor: AlokaColors.borderSubtle,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}

/// Label teks di atas kolom input (tetap terlihat saat pengguna mengetik)
class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AlokaColors.charcoal,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

/// Indikator titik progres onboarding (titik aktif berbentuk kapsul memanjang)
class _ProgressDots extends StatelessWidget {
  final int currentIndex;
  final int total;

  const _ProgressDots({
    required this.currentIndex,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AlokaColors.mustardGold
                : AlokaColors.borderSubtle,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}
