import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../widgets/coordina_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onAuthenticated,
  });

  final ValueChanged<String> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateGmail(String? value) {
    final email = (value ?? '').trim().toLowerCase();
    if (email.isEmpty) {
      return 'Please enter your Gmail address';
    }
    final isValidGmail = RegExp(r'^[a-z0-9._%+-]+@gmail\.com$').hasMatch(email);
    if (!isValidGmail) {
      return 'Enter a valid @gmail.com address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onAuthenticated(_emailController.text.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: CoordinaLogo(
                        size: 64,
                        primaryColor: colors.primary,
                        accentColor: colors.tertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _isRegisterMode
                        ? 'Create Coordina account'
                        : 'Welcome to ${AppConstants.appName}',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isRegisterMode
                        ? 'Sign up with Gmail to coordinate your neighbourhood festival.'
                        : 'Sign in with your Gmail and password to continue.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              validator: _validateGmail,
                              decoration: const InputDecoration(
                                labelText: 'Gmail address',
                                hintText: 'you@gmail.com',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              autofillHints: const [AutofillHints.password],
                              validator: _validatePassword,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                hintText: 'Minimum 6 characters',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: _submit,
                              icon: Icon(
                                _isRegisterMode
                                    ? Icons.person_add_outlined
                                    : Icons.login,
                              ),
                              label: Text(
                                _isRegisterMode
                                    ? 'Create account'
                                    : 'Sign in with Gmail',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () => setState(
                                () => _isRegisterMode = !_isRegisterMode,
                              ),
                              child: Text(
                                _isRegisterMode
                                    ? 'Already have an account? Sign in'
                                    : 'New coordinator? Create account',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
