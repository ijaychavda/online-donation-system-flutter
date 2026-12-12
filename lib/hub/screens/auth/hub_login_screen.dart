import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../widgets/hub_common.dart';
import 'hub_signup_screen.dart';

class HubLoginScreen extends StatefulWidget {
  const HubLoginScreen({super.key});

  @override
  State<HubLoginScreen> createState() => _HubLoginScreenState();
}

class _HubLoginScreenState extends State<HubLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'admin@donation.com');
  final _password = TextEditingController(text: 'admin123');
  bool _obscure = true;
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final error = await HubScope.read(context).login(
      _email.text,
      _password.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      showHubSnack(context, error, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: HubColors.authGradient),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -100,
              child: _Glow(
                color: HubColors.primary.withValues(alpha: 0.18),
                size: 300,
              ),
            ),
            Positioned(
              bottom: -110,
              left: -120,
              child: _Glow(
                color: HubColors.mint.withValues(alpha: 0.09),
                size: 330,
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 28, 18, 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: AutofillGroup(
                          child: Form(
                            key: _formKey,
                            child: Container(
                              padding:
                                  const EdgeInsets.fromLTRB(25, 30, 25, 24),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFFFBFCF9),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: HubColors.goldAlpha(0.14),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.07),
                                    blurRadius: 28,
                                    offset: const Offset(0, 12),
                                  ),
                                  BoxShadow(
                                    color: HubColors.primary
                                        .withValues(alpha: 0.05),
                                    blurRadius: 50,
                                    spreadRadius: -10,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const HubLogo(size: 72),
                                  const SizedBox(height: 24),
                                  const Row(
                                    children: [
                                      SizedBox(
                                        width: 26,
                                        child: Divider(
                                          color: HubColors.primary,
                                          thickness: 1.2,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'DONATION HUB',
                                        style: TextStyle(
                                          color: HubColors.primary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 2.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Welcome back',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(fontSize: 35),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Sign in to continue with campaigns, donations, profile updates, and admin operations in one smooth workspace.',
                                    style: TextStyle(
                                      color: HubColors.textSecondary,
                                      fontSize: 15,
                                      height: 1.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 26),
                                  TextFormField(
                                    controller: _email,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      prefixIcon:
                                          Icon(Icons.alternate_email_rounded),
                                    ),
                                    validator: (value) {
                                      final email = value?.trim() ?? '';
                                      if (email.isEmpty) {
                                        return 'Email is required';
                                      }
                                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                          .hasMatch(email)) {
                                        return 'Enter a valid email';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _password,
                                    obscureText: _obscure,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.password
                                    ],
                                    onFieldSubmitted: (_) => _submit(),
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon:
                                          const Icon(Icons.lock_rounded),
                                      suffixIcon: IconButton(
                                        tooltip: _obscure
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(
                                          () => _obscure = !_obscure,
                                        ),
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                        ),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Password is required';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.fromLTRB(
                                        17, 15, 17, 15),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          HubColors.primary
                                              .withValues(alpha: 0.08),
                                          HubColors.primary
                                              .withValues(alpha: 0.015),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: HubColors.goldAlpha(0.16),
                                      ),
                                    ),
                                    child: const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Quick access',
                                          style: TextStyle(
                                            color: HubColors.textPrimary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        SizedBox(height: 7),
                                        Text(
                                          'Admin demo: admin@donation.com / admin123\nUser demo:  demo@donation.com / demo123',
                                          style: TextStyle(
                                            color: HubColors.textSecondary,
                                            fontSize: 13,
                                            height: 1.55,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  HubPrimaryButton(
                                    label: 'Login',
                                    icon: Icons.arrow_forward_rounded,
                                    loading: _submitting,
                                    onPressed: _submitting ? null : _submit,
                                  ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                        hubRoute(const HubSignupScreen()),
                                      ),
                                      child: const Text(
                                        'Need a new account? Create one',
                                        style: TextStyle(fontSize: 13.5),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;

  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
