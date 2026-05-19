import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../theme/tokens.dart';
import '../../widgets/duet_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: BlocConsumer<AuthBloc, AuthState>(
              listenWhen: (a, b) => a.linkSentTo != b.linkSentTo,
              listener: (context, state) {
                if (state.linkSentTo != null) context.go('/magic-link');
              },
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: DuetCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const NamedMascot(name: 'welcome', size: 88),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const MiniLabel('Welcome to duet'),
                                const SizedBox(height: 6),
                                Text('Hi! Let\'s log in.',
                                    style: Theme.of(context).textTheme.headlineMedium),
                              ],
                            ),
                          ),
                        ]),
                        const SizedBox(height: 16),
                        const Text(
                          'We\'ll send a magic link. No passwords, no fuss.',
                          style: TextStyle(color: DuetTokens.cSubtle),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _controller,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        if (state.linkError != null) ...[
                          const SizedBox(height: 10),
                          Text(state.linkError!,
                              style: const TextStyle(color: DuetTokens.cCoral, fontSize: 13)),
                        ],
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: state.isSendingLink
                                ? null
                                : () => context.read<AuthBloc>().add(
                                    AuthMagicLinkRequested(_controller.text.trim())),
                            child: Text(state.isSendingLink ? 'Sending…' : 'Send magic link'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              context.read<AuthBloc>().add(const AuthDemoModeRequested());
                              context.go('/app/dashboard');
                            },
                            child: const Text('Continue in demo mode'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () => context.go('/'),
                            child: const Text('Back to landing'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
