import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/gradient_button.dart';
import '../widgets/glass_card.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _loaded = false;

  final List<Map<String, dynamic>> _floatingElements = [
    {"emoji": "🛋️", "size": 52.0, "x": 0.12, "y": 0.28, "delay": 0},
    {"emoji": "🪴", "size": 44.0, "x": 0.78, "y": 0.22, "delay": 800},
    {"emoji": "📅", "size": 46.0, "x": 0.82, "y": 0.58, "delay": 1400},
    {"emoji": "🔑", "size": 38.0, "x": 0.08, "y": 0.62, "delay": 400},
    {"emoji": "🌿", "size": 36.0, "x": 0.88, "y": 0.38, "delay": 2000},
    {"emoji": "✨", "size": 30.0, "x": 0.18, "y": 0.44, "delay": 1200},
    {"emoji": "🏠", "size": 40.0, "x": 0.72, "y": 0.75, "delay": 600},
    {"emoji": "💫", "size": 28.0, "x": 0.22, "y": 0.74, "delay": 1800},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF8B5CF6),
                  Color(0xFF7C3AED),
                  Color(0xFF6366F1),
                  Color(0xFF4F46E5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Decorative Blobs
          Positioned(
            top: -80,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFA78BFA).withValues(alpha: 0.25),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6366F1).withValues(alpha: 0.3),
              ),
            ),
          ),

          // Floating Elements
          ..._floatingElements.map((el) {
            return Positioned(
              left: size.width * (el['x'] as double),
              top: size.height * (el['y'] as double),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 800),
                opacity: _loaded ? 1.0 : 0.0,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final offset =
                        sin(
                          (_controller.value * 2 * pi) + (el['delay'] as int),
                        ) *
                        10;
                    return Transform.translate(
                      offset: Offset(0, offset),
                      child: Text(
                        el['emoji'] as String,
                        style: TextStyle(fontSize: el['size'] as double),
                      ),
                    );
                  },
                ),
              ),
            );
          }),

          // Main Illustration Area
          AnimatedPositioned(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            top: _loaded ? 130 : 150,
            left: size.width / 2 - 140, // Center horizontally
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 900),
              opacity: _loaded ? 1.0 : 0.0,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 64,
                          offset: const Offset(0, 24),
                        ),
                      ],
                      image: const DecorationImage(
                        image: NetworkImage(
                          "https://images.unsplash.com/photo-1626965556132-43d76de1004f?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxkaXZlcnNlJTIweW91bmclMjBmcmllbmRzJTIwbW9kZXJuJTIwYXBhcnRtZW50JTIwbGl2aW5nJTIwdG9nZXRoZXJ8ZW58MXx8fHwxNzcyNjUwMTAyfDA&ixlib=rb-4.1.0&q=80&w=1080",
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -16,
                    right: -30,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Loyer partagé",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Text(
                            "€487/pers",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: -40,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tâches ✅",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    width: 36,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF97316),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                "75%",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Text content
          AnimatedAlign(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            alignment: _loaded
                ? const Alignment(0, 0.45)
                : const Alignment(0, 0.55),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 900),
              opacity: _loaded ? 1.0 : 0.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Coloc'App",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 24,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      text: "La vie en colocation, ",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 17,
                      ),
                      children: [
                        TextSpan(
                          text: "simplifiée",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: ["💰 Dépenses", "🧹 Tâches", "💬 Chat"].map((
                      pill,
                    ) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            pill,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Bottom CTA
          AnimatedPositioned(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            bottom: _loaded ? 52 : 30,
            left: 32,
            right: 32,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 900),
              opacity: _loaded ? 1.0 : 0.0,
              child: Column(
                children: [
                  // "Commencer" → Register
                  GradientButton(
                    text: "Commencer",
                    icon: Icons.arrow_forward,
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // "Se connecter" → Login  ✅ wrapped in GestureDetector
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: Text.rich(
                      TextSpan(
                        text: "Déjà un compte ? ",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: "Se connecter",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.95),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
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
