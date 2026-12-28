import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/stocka_logo_mark.dart';
import '../widgets/splash_background_painter.dart';

/// Branded Stocka splash screen featuring a bespoke brown-white vector
/// illustration, custom isometric inventory box logo mark, tagline
/// "Smart Inventory, Safe Communities", and smooth loading animation.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.onReady,
    this.bootstrapTask,
    this.minDisplayDuration = const Duration(milliseconds: 2400),
  });

  /// Called once initialization succeeds and the showcase duration finishes.
  final ValueChanged<AppDependencies> onReady;

  /// Optional custom bootstrapper (useful for tests).
  final Future<AppDependencies> Function()? bootstrapTask;

  /// Ensures users smoothly experience the entrance & loading animation.
  final Duration minDisplayDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _ambientController;
  late final AnimationController _loaderController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _dividerExpand;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _loaderFade;

  double _progressValue = 0.14;
  String _statusLabel = 'Initializing secure vault…';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.48, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.34, curve: Curves.easeOut),
      ),
    );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.28, 0.62, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _dividerExpand = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.45, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.55, 0.85, curve: Curves.easeOut),
      ),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.55, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _loaderFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.70, 1.0, curve: Curves.easeOut),
      ),
    );

    _introController.forward();
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _introController.dispose();
    _ambientController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  Future<AppDependencies> _defaultBootstrap() async {
    final AppDependencies deps = await AppDependencies.bootstrap();
    if (mounted) {
      setState(() {
        _progressValue = 0.56;
        _statusLabel = 'Loading stock catalog & preferences…';
      });
    }
    await Future.wait<void>(<Future<void>>[
      deps.authController.loadSession(),
      deps.settingsController.load(),
      deps.inventoryController.loadAll(),
    ]);
    return deps;
  }

  Future<void> _initialize() async {
    setState(() {
      _errorMessage = null;
      _progressValue = 0.18;
      _statusLabel = 'Preparing offline database…';
    });

    final Stopwatch timer = Stopwatch()..start();
    try {
      final Future<AppDependencies> task =
          widget.bootstrapTask != null ? widget.bootstrapTask!() : _defaultBootstrap();

      final AppDependencies deps = await task;

      if (mounted) {
        setState(() {
          _progressValue = 0.88;
          _statusLabel = 'Finalizing workspace…';
        });
      }

      final Duration remaining = widget.minDisplayDuration - timer.elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }

      if (!mounted) return;
      setState(() {
        _progressValue = 1.0;
        _statusLabel = 'Ready';
      });

      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (mounted) {
        widget.onReady(deps);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not start Stocka: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.sizeOf(context).width;
    final bool isWide = screenW >= 720;
    final double logoSize = isWide ? 132 : 114;

    return Scaffold(
      backgroundColor: AppColors.scaffoldLight,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Animated brown-and-white editorial vector background
          AnimatedBuilder(
            animation: _ambientController,
            builder: (BuildContext context, Widget? _) {
              return CustomPaint(
                painter: SplashBackgroundPainter(
                  progress: _ambientController.value,
                ),
              );
            },
          ),

          // Centered brand emblem, title, tagline & loader
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                children: <Widget>[
                  // Top pill badge
                  Align(
                    alignment: Alignment.topCenter,
                    child: FadeTransition(
                      opacity: _taglineFade,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFCF7).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.sandal.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.verified_user_rounded,
                              size: 14,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'OFFLINE-FIRST · SECURE LEDGER',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Custom inventory box logo with subtle floating hover
                  AnimatedBuilder(
                    animation: Listenable.merge(
                      <Listenable>[_introController, _ambientController],
                    ),
                    builder: (BuildContext context, Widget? child) {
                      final double bob =
                          (0.5 - (_ambientController.value - 0.5).abs()) * 2;
                      final double dy = (bob - 0.5) * 6;
                      return Opacity(
                        opacity: _logoFade.value,
                        child: Transform.translate(
                          offset: Offset(0, dy),
                          child: Transform.scale(
                            scale: _logoScale.value,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: StockaLogoMark(size: logoSize),
                  ),

                  const SizedBox(height: 26),

                  // Brand Wordmark
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: Text(
                        AppConstants.appName,
                        style: GoogleFonts.fraunces(
                          fontSize: isWide ? 50 : 42,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                          color: AppColors.primaryLight,
                          height: 1.05,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Expanding sandalwood ornamental divider
                  AnimatedBuilder(
                    animation: _dividerExpand,
                    builder: (BuildContext context, Widget? _) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 34 * _dividerExpand.value,
                            height: 1.8,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  AppColors.sandal.withValues(alpha: 0.0),
                                  AppColors.sandal,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Opacity(
                              opacity: _dividerExpand.value,
                              child: Transform.rotate(
                                angle: 0.785398, // 45 deg diamond
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  color: AppColors.bronze,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 34 * _dividerExpand.value,
                            height: 1.8,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  AppColors.sandal,
                                  AppColors.sandal.withValues(alpha: 0.0),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Tagline
                  FadeTransition(
                    opacity: _taglineFade,
                    child: SlideTransition(
                      position: _taglineSlide,
                      child: Text(
                        AppConstants.appTagline,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: isWide ? 16 : 14.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.25,
                          color: AppColors.textMutedLight,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Loading animation or error retry
                  FadeTransition(
                    opacity: _loaderFade,
                    child: _errorMessage != null
                        ? _SplashErrorCard(
                            message: _errorMessage!,
                            onRetry: _initialize,
                          )
                        : _SplashLoadingSection(
                            progressValue: _progressValue,
                            statusLabel: _statusLabel,
                            shimmerAnimation: _loaderController,
                          ),
                  ),

                  const SizedBox(height: 22),

                  // Version footer on deep espresso foreground curve
                  Text(
                    'v${AppConstants.appVersion}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: const Color(0xFFF3E2CB).withValues(alpha: 0.90),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashLoadingSection extends StatelessWidget {
  const _SplashLoadingSection({
    required this.progressValue,
    required this.statusLabel,
    required this.shimmerAnimation,
  });

  final double progressValue;
  final String statusLabel;
  final Animation<double> shimmerAnimation;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Animated 3-dot pulse indicator
          AnimatedBuilder(
            animation: shimmerAnimation,
            builder: (BuildContext context, Widget? _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(3, (int i) {
                  final double phase = (shimmerAnimation.value + (i * 0.22)) % 1.0;
                  final double active =
                      (1.0 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
                  final double scale = 0.72 + (active * 0.52);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 7.5,
                        height: 7.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.lerp(
                            AppColors.sandal.withValues(alpha: 0.45),
                            AppColors.primaryLight,
                            active,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 14),

          // Rounded progress track with sliding warm sandal shimmer
          Container(
            height: 7,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF7).withValues(alpha: 0.80),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.sandal.withValues(alpha: 0.35),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.08, end: progressValue),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double fill, Widget? _) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fill.clamp(0.05, 1.0),
                  child: AnimatedBuilder(
                    animation: shimmerAnimation,
                    builder: (BuildContext context, Widget? _) {
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            begin: Alignment(
                              -1.6 + (shimmerAnimation.value * 3.2),
                              0,
                            ),
                            end: Alignment(
                              -0.6 + (shimmerAnimation.value * 3.2),
                              0,
                            ),
                            colors: const <Color>[
                              AppColors.primaryLight,
                              AppColors.sandal,
                              AppColors.primaryLight,
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              statusLabel,
              key: ValueKey<String>(statusLabel),
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryLight.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashErrorCard extends StatelessWidget {
  const _SplashErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: const Color(0xFFFFFBF6),
            ),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
