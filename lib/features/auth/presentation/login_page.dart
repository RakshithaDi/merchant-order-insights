import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_button.dart';
import 'auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go('/dashboard');
        } else if (state.message != null && state.status == AuthStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  const Text(
                    'LOGO',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 56),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Enter your email',
                      prefixIcon: Icon(Icons.mail_outline, size: 18),
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(Icons.lock_outline, size: 18),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 18),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                      border: const UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: _remember,
                        onChanged: (value) => setState(() => _remember = value ?? false),
                      ),
                      const Text('Remember Me'),
                    ],
                  ),
                  GradientButton(
                    label: 'Log in',
                    loading: state.status == AuthStatus.loading,
                    onPressed: () {
                      context.read<AuthBloc>().add(
                            AuthLoginSubmitted(
                              email: _email.text,
                              password: _password.text,
                              rememberMe: _remember,
                            ),
                          );
                    },
                  ),
                  TextButton(
                    onPressed: _openForgot,
                    child: const Text('Forgot password?'),
                  ),
                  const SizedBox(height: 12),
                  const _DeliveryArt(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openForgot() async {
    final controller = TextEditingController(text: _email.text);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Forgot password?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                "Enter your email and we'll send you instructions to reset your password",
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: UnderlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Submit',
                onPressed: () {
                  this.context.read<AuthBloc>().add(AuthForgotSubmitted(controller.text));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
  }
}

class _DeliveryArt extends StatelessWidget {
  const _DeliveryArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: CustomPaint(
        painter: _DeliveryPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DeliveryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cloud = Paint()..color = const Color(0xFFF3F6FA);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width / 2, 62), width: 180, height: 90),
      cloud,
    );
    final road = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(24, 128)
      ..quadraticBezierTo(size.width / 2, 112, size.width - 24, 128);
    canvas.drawPath(path, road);

    final scooter = Paint()..color = const Color(0xFFF2C14E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width / 2 - 28, 78, 56, 22),
        const Radius.circular(8),
      ),
      scooter,
    );
    final wheel = Paint()..color = const Color(0xFF334155);
    canvas.drawCircle(Offset(size.width / 2 - 16, 104), 8, wheel);
    canvas.drawCircle(Offset(size.width / 2 + 18, 104), 8, wheel);
    final rider = Paint()..color = AppColors.navy;
    canvas.drawCircle(Offset(size.width / 2 - 4, 62), 8, rider);
    canvas.drawRect(
      Rect.fromLTWH(size.width / 2 - 10, 70, 16, 18),
      Paint()..color = AppColors.cyan,
    );

    final pin = Paint()..color = AppColors.danger;
    canvas.drawCircle(Offset(28, 118), 6, pin);
    canvas.drawCircle(Offset(size.width - 28, 118), 6, pin);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
