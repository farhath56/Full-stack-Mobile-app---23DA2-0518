import 'package:flutter/material.dart';
import 'dart:async';
import '../theme/app_colors.dart';
import 'main_navigation_scaffold.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  double _loadingProgress = 0.0;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();

    // Elegant entrance animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();

    // Luxury smooth horizontal progress loader emulation
    const totalDuration = Duration(milliseconds: 2500);
    const stepDuration = Duration(milliseconds: 30);
    final totalSteps = totalDuration.inMilliseconds / stepDuration.inMilliseconds;
    int currentStep = 0;

    _progressTimer = Timer.periodic(stepDuration, (timer) {
      currentStep++;
      if (mounted) {
        setState(() {
          // Add a non-linear ease-in-out curve to the loading animation for a premium feel
          final double ratio = currentStep / totalSteps;
          _loadingProgress = ratio > 1.0 ? 1.0 : ratio;
        });
      }

      if (currentStep >= totalSteps) {
        timer.cancel();
        _navigateToHome();
      }
    });
  }

  void _navigateToHome() {
    if (!mounted) return;
    
    // Premium elegant fade-through page route transition to home
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const MainNavigationScaffold(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 650),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Elegant high-end minimal aesthetic (Jet black background with ivory contrast)
    return Scaffold(
      backgroundColor: AppColors.inverseSurface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle background texture/ambience
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.015),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Brand Presentation
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      // Luxury gold or white geometric accent icon container
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inversePrimary.withOpacity(0.85),
                            width: 1.5,
                          ),
                          color: Colors.transparent,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.adjust_outlined,
                            size: 34,
                            color: AppColors.inversePrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      // Premium logo typography
                      Text(
                        'ONE MAN',
                        style: TextStyle(
                          color: AppColors.inversePrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 8.0,
                          height: 1.2,
                          fontFamily: 'Manrope',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'THE MODERNIST COLLECTIVE',
                        style: TextStyle(
                          color: AppColors.inverseOnSurface.withOpacity(0.7),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 4.5,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 80),
                
                // Exquisite Horizontal Loading Progress Tracker
                Container(
                  width: 200,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.inverseOnSurface.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 30),
                        width: 200 * _loadingProgress,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: LinearGradient(
                            colors: [
                              AppColors.inversePrimary.withOpacity(0.4),
                              AppColors.inversePrimary,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.inversePrimary.withOpacity(0.25),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Esthetic Footer Text
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Center(
              child: Opacity(
                opacity: 0.45,
                child: Text(
                  'EST. 2026',
                  style: TextStyle(
                    color: AppColors.inversePrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.0,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
