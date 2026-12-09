import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phum_kasikors/controller/auth/auth_controller.dart';
import 'package:phum_kasikors/core/routes/app_routes.dart';

const _primaryGreen = Color(0xFF188653);
const _darkGreen = Color(0xFF12633E);
const _lightGreen = Color(0xFFE8F5E9);
const _textSecondary = Color(0xFF6B7C70);
const _accent = Color(0xFFD8EFA8);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _entrance;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _entrance = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: _darkGreen,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _entrance,
            child: Image.asset(
              'assets/welcome_rice_field.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => const ColoredBox(
                color: _darkGreen,
                child: Center(
                  child: Icon(
                    Icons.landscape_rounded,
                    color: Colors.white54,
                    size: 72,
                  ),
                ),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x990B2819),
                  Color(0x110B2819),
                  Color(0x660B2819),
                ],
                stops: [0, 0.53, 1],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 680;

                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                            child: FadeTransition(
                              opacity: _entrance,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, -0.08),
                                  end: Offset.zero,
                                ).animate(_entrance),
                                child: _buildBrandHeader(),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: FadeTransition(
                                opacity: _entrance,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 18,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.28,
                                      ),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.eco_rounded,
                                        color: _accent,
                                        size: 17,
                                      ),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'FARM TO MARKET  ·  FRESH FOR YOU',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.15,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          FadeTransition(
                            opacity: _entrance,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.08),
                                end: Offset.zero,
                              ).animate(_entrance),
                              child: _buildWelcomeCard(auth, compact),
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Image.asset(
              'assets/logo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const ColoredBox(
                color: _lightGreen,
                child: Icon(Icons.eco_rounded, color: _primaryGreen, size: 32),
              ),
            ),
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PHUM KASIKOR',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Growing Together, Connecting Farmers',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xEBFFFFFF),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'SMART AGRICULTURE & DIGITAL MARKETPLACE',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _accent,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard(AuthController auth, bool compact) {
    final verticalGap = compact ? 12.0 : 16.0;

    return Container(
      margin: EdgeInsets.fromLTRB(14, 0, 14, compact ? 4 : 8),
      padding: EdgeInsets.fromLTRB(22, compact ? 18 : 24, 22, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Welcome to',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.35,
            ),
          ),
          const SizedBox(height: 3),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Phum Kasikor',
              style: TextStyle(
                color: _darkGreen,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Empowering Farmers, Connecting Markets.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textSecondary, fontSize: 13, height: 1.45),
          ),
          SizedBox(height: verticalGap + 2),
          _WelcomeActionButton(
            label: 'Sign In',
            onPressed: () => Get.toNamed(AppRoutes.login),
          ),
          SizedBox(height: compact ? 10 : 12),
          _WelcomeActionButton(
            label: 'Sign Up',
            outlined: true,
            onPressed: () => Get.toNamed(AppRoutes.signup),
          ),
          Obx(() {
            final errorMessage = auth.errorMessage.value;
            if (errorMessage == null) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB3261E),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _WelcomeActionButton extends StatefulWidget {
  const _WelcomeActionButton({
    required this.label,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  State<_WelcomeActionButton> createState() => _WelcomeActionButtonState();
}

class _WelcomeActionButtonState extends State<_WelcomeActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final foreground = widget.outlined ? _primaryGreen : Colors.white;

    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 110),
      child: Material(
        color: widget.outlined ? Colors.white : _primaryGreen,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: widget.onPressed,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapCancel: () => setState(() => _isPressed = false),
          onTapUp: (_) => setState(() => _isPressed = false),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: widget.outlined
                  ? const Border.fromBorderSide(
                      BorderSide(color: _primaryGreen, width: 1.4),
                    )
                  : null,
            ),
            child: Text(
              widget.label,
              style: TextStyle(
                color: foreground,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
