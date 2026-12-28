import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/stocka_logo_mark.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_background.dart';
import 'forgot_password_sheet.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final String? remembered = context.read<AuthController>().rememberedEmail;
    if (remembered != null && remembered.isNotEmpty) {
      _emailController.text = remembered;
      _rememberMe = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) return;

    final AuthController auth = context.read<AuthController>();
    final SettingsController settings = context.read<SettingsController>();

    try {
      final user = await auth.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (user.businessName.isNotEmpty) {
        await settings.setBusinessName(user.businessName);
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Sign in failed: $e');
      }
    }
  }

  Future<void> _openForgotPassword() async {
    final bool updated = await showForgotPasswordSheet(
      context: context,
      initialEmail: _emailController.text.trim(),
    );
    if (updated && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated. Sign in with your new password.'),
        ),
      );
    }
  }

  void _openSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SignUpPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = context.watch<AuthController>();
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Brand emblem + title
                    FadeSlideIn(
                      child: Column(
                        children: <Widget>[
                          const StockaLogoMark(size: 86),
                          const SizedBox(height: 14),
                          Text(
                            AppConstants.appName,
                            style: textTheme.displaySmall?.copyWith(
                              color: scheme.primary,
                              fontSize: 34,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppConstants.appTagline,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Rounded login card with subtle editorial header strip
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 90),
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        borderRadius: AppSpacing.radiusXl,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                              height: 92,
                              child: Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  Image.asset(
                                    AppAssets.heroDashboard,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: AppColors.primaryLight,
                                    ),
                                  ),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: <Color>[
                                          const Color(0xFF23140B)
                                              .withValues(alpha: 0.88),
                                          const Color(0xFF4A2B18)
                                              .withValues(alpha: 0.52),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 16,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          'Welcome back',
                                          style:
                                              textTheme.headlineSmall?.copyWith(
                                            color: const Color(0xFFFFFBF6),
                                            fontSize: 22,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Sign in to manage your inventory ledger.',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: const Color(0xFFF3E2CB),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(22),
                              child: Form(
                                key: _formKey,
                                child: AutofillGroup(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const <String>[
                                          AutofillHints.email,
                                        ],
                                        decoration: const InputDecoration(
                                          labelText: 'Email Address',
                                          hintText: 'you@business.com',
                                          prefixIcon:
                                              Icon(Icons.mail_outline_rounded),
                                        ),
                                        validator: Validators.emailRequired,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction: TextInputAction.done,
                                        autofillHints: const <String>[
                                          AutofillHints.password,
                                        ],
                                        onFieldSubmitted: (_) => _submit(),
                                        decoration: InputDecoration(
                                          labelText: 'Password',
                                          hintText: 'Enter your password',
                                          prefixIcon: const Icon(
                                            Icons.lock_outline_rounded,
                                          ),
                                          suffixIcon: IconButton(
                                            tooltip: _obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
                                            ),
                                          ),
                                        ),
                                        validator: Validators.password,
                                      ),
                                      const SizedBox(height: 6),

                                      // Remember me + Forgot password row
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              onTap: () => setState(
                                                () => _rememberMe =
                                                    !_rememberMe,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  Checkbox(
                                                    value: _rememberMe,
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    onChanged: (bool? v) {
                                                      setState(() {
                                                        _rememberMe = v ?? true;
                                                      });
                                                    },
                                                  ),
                                                  Flexible(
                                                    child: Text(
                                                      'Remember me',
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          textTheme.bodySmall,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: _openForgotPassword,
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            child:
                                                const Text('Forgot password?'),
                                          ),
                                        ],
                                      ),

                                      if (_errorMessage != null) ...<Widget>[
                                        const SizedBox(height: AppSpacing.xs),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.dangerContainerDark
                                                : AppColors
                                                    .dangerContainerLight,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: AppColors.danger
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: Row(
                                            children: <Widget>[
                                              Icon(
                                                Icons.error_outline_rounded,
                                                size: 18,
                                                color: scheme.error,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  _errorMessage!,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: isDark
                                                        ? const Color(
                                                            0xFFF28B82,
                                                          )
                                                        : AppColors.danger,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      const SizedBox(height: AppSpacing.md),
                                      FilledButton(
                                        onPressed:
                                            auth.isBusy ? null : _submit,
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 52),
                                        ),
                                        child: auth.isBusy
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Text('Sign In'),
                                      ),

                                      if (!auth.hasAccounts) ...<Widget>[
                                        const SizedBox(height: 10),
                                        Text(
                                          'New to Stocka? Create a local account below — your credentials stay encrypted on this device.',
                                          textAlign: TextAlign.center,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Sign up link
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            "Don't have an account?",
                            style: textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          TextButton(
                            onPressed: _openSignUp,
                            child: Text(
                              'Sign Up',
                              style: textTheme.labelLarge?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.sandal,
                              ),
                            ),
                          ),
                        ],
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
  }
}
