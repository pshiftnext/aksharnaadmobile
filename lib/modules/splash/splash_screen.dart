import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import 'splash_controller.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0F0F1A),
      body: _SplashAnimation(),
    );
  }
}

class _SplashAnimation extends StatefulWidget {
  const _SplashAnimation();

  @override
  State<_SplashAnimation> createState() => _SplashAnimationState();
}

class _SplashAnimationState extends State<_SplashAnimation>
    with TickerProviderStateMixin {



  // Controls logo scale + fade + gentle bounce
  late final AnimationController _logoController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;

  // Controls the glow pulse behind the logo
  late final AnimationController _glowController;

  // Controls the "sound wave" bars pulsing (like audio playing)
  late final AnimationController _waveController;

  // Controls text fade-in (app name + tagline)
  late final AnimationController _textController;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textFade;

  // Controls the guru portraits fade-in (after text appears)
  late final AnimationController _guruController;
  late final Animation<double> _guruFade;
  late final Animation<Offset> _guruSlide;

  @override
  void initState() {
    super.initState();

    // Logo entrance: scale + fade with an "overshoot" bounce
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _logoScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.4, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_logoController);
    _logoFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );

    // Soft glow pulsing behind the logo, loops forever
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Sound-wave bars pulsing like audio playback, loops forever
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    // Text slides up + fades in after the logo has appeared
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic));
    _textFade = CurvedAnimation(parent: _textController, curve: Curves.easeIn);

    // Guru portraits: gentle fade + slide up, after the text settles
    _guruController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _guruFade = CurvedAnimation(parent: _guruController, curve: Curves.easeIn);
    _guruSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _guruController, curve: Curves.easeOutCubic));

    _runSequence();

    Future.delayed(Duration(seconds: 5), (){
      _goToHome();
    });
  }

  Future<void> _runSequence() async {
    await _logoController.forward();
    await _textController.forward();
    await _guruController.forward();
    await Future.delayed(const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _logoController.dispose();
    _glowController.dispose();
    _waveController.dispose();
    _textController.dispose();
    _guruController.dispose();
    super.dispose();
  }

  void _goToHome() {
    if (!mounted) return;
    Get.offNamed(Routes.homeScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B1E4D), // deep navy blue (top)
              Color(0xFF102B6B), // navy blue
              Color(0xFFB8461A), // warm saffron-orange (bottom)
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),

              // ---- Logo with glow + sound-wave bars ----
              AnimatedBuilder(
                animation: Listenable.merge(
                    [_logoController, _glowController, _waveController]),
                builder: (context, child) {
                  return Opacity(
                    opacity: _logoFade.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: SizedBox(
                        width: 260,
                        height: 260,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Pulsing glow behind logo
                            Container(
                              width: 200 + (_glowController.value * 40),
                              height: 200 + (_glowController.value * 40),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.orange
                                        .withOpacity(0.35 * (1 - _glowController.value * 0.4)),
                                    Colors.orange.withOpacity(0.0),
                                  ],
                                ),
                              ),
                            ),

                            // Animated sound-wave bars, left + right of logo
                            Positioned(
                              left: 6,
                              child: _SoundWaveBars(
                                animationValue: _waveController.value,
                                barCount: 4,
                                mirrored: true,
                              ),
                            ),
                            Positioned(
                              right: 6,
                              child: _SoundWaveBars(
                                animationValue: _waveController.value,
                                barCount: 4,
                                mirrored: false,
                              ),
                            ),

                            // Your logo image
                            Padding(
                              padding: const EdgeInsets.all(36.0),
                              child: Image.asset(
                                'assets/images/app_icon.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                const _LogoFallback(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              // ---- App name + tagline ----
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFFFFE08A), Color(0xFFFF8A3D)],
                        ).createShader(bounds),
                        child: const Text(
                          'AksharNaad',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Satsang  •  Katha  •  Kirtan  •  Aarti  •  Dhun',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85),
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // ---- Guru portraits (blessings row) ----
              SlideTransition(
                position: _guruSlide,
                child: FadeTransition(
                  opacity: _guruFade,
                  child: const _GuruPortraits(),
                ),
              ),

              const Spacer(flex: 3),

              // ---- Loading indicator ----
              FadeTransition(
                opacity: _textFade,
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.75),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }



  /*late final AnimationController _scaleController;
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _scaleAnim = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );

    _fadeAnim = CurvedAnimation(
      parent: _scaleController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );

    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );


    *//*Future.delayed(Duration(seconds: 3), (){
      Get.toNamed(Routes.homeScreen);
    });*//*
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([_scaleController, _pulseController]),
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnim.value,
                child: Transform.scale(
                  scale: _scaleAnim.value,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: _pulseAnim.value,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.deepPurpleAccent.withOpacity(0.35),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF8E2DE2),
                              Color(0xFF4A00E0),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(
                          Icons.library_music_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          FadeTransition(
            opacity: _fadeAnim,
            child: const Text(
              'MyMediaBox',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FadeTransition(
            opacity: _fadeAnim,
            child: const Text(
              'Your offline audio & video playlists',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }*/
}

/// Small animated equalizer-style bars used beside the logo,
/// echoing the headphone/soundwave motif in your app icon.
class _SoundWaveBars extends StatelessWidget {
  final double animationValue; // 0.0 - 1.0
  final int barCount;
  final bool mirrored;

  const _SoundWaveBars({
    required this.animationValue,
    required this.barCount,
    required this.mirrored,
  });

  @override
  Widget build(BuildContext context) {
    final bars = List.generate(barCount, (i) {
      // Stagger each bar's phase so they don't move in lockstep
      final phase = (animationValue + (i * 0.22)) % 1.0;
      final heightFactor = 0.35 + 0.65 * (0.5 - (phase - 0.5).abs()) * 2;
      final height = 14.0 + (26.0 * heightFactor);
      return Container(
        width: 4,
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          gradient: const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFFFF8A3D), Color(0xFFFFE08A)],
          ),
        ),
      );
    });

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: mirrored ? bars.reversed.toList() : bars,
    );
  }
}

/// Shows Pramukh Swami Maharaj and Mahant Swami Maharaj side by side
/// with a soft golden ring, as a "blessings of" row on the splash.
class _GuruPortraits extends StatelessWidget {
  const _GuruPortraits();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            _GuruAvatar(
              assetPath: 'assets/images/pramukh_swami.jpg',
              name: 'Pramukh Swami\nMaharaj',
            ),
            SizedBox(width: 22),
            _GuruAvatar(
              assetPath: 'assets/images/mahant_swami.jpg',
              name: 'Mahant Swami\nMaharaj',
            ),
          ],
        ),
      ],
    );
  }
}

class _GuruAvatar extends StatelessWidget {
  final String assetPath;
  final String name;

  const _GuruAvatar({required this.assetPath, required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(2.4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFE08A), Color(0xFFFF8A3D)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.35),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ClipOval(
            child: Container(
              color: const Color(0xFF0B1E4D),
              child: Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.person,
                  color: Colors.orange.shade100,
                  size: 30,
                ),
              ),
            ),
          ),
        ),
        /*const SizedBox(height: 6),
        Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.9),
          ),
        ),*/
      ],
    );
  }
}

/// Fallback shown only if the asset image fails to load,
/// so the splash never looks broken during development.
class _LogoFallback extends StatelessWidget {
  const _LogoFallback();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.temple_hindu, size: 64, color: Colors.orange.shade200),
        const SizedBox(height: 6),
        Text(
          'AksharNaad',
          style: TextStyle(
            color: Colors.orange.shade100,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}