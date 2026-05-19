import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'blocs/auth/auth_bloc.dart';
import 'blocs/duet/duet_bloc.dart';
import 'data/duet_repository.dart';
import 'data/supabase_config.dart';
import 'domain/models.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  if (SupabaseConfig.isConfigured) {
    await sb.Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }
  runApp(const DuetApp());
}

class DuetApp extends StatefulWidget {
  const DuetApp({super.key});

  @override
  State<DuetApp> createState() => _DuetAppState();
}

class _DuetAppState extends State<DuetApp> {
  late final AuthBloc _authBloc;
  late final DuetBloc _duetBloc;
  late final GoRouter _router;
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc()..add(const AuthStarted());
    _duetBloc = DuetBloc();
    _router = createRouter(_authBloc);
    _bootstrapRepository(_authBloc.state);
    _authBloc.stream.listen(_bootstrapRepository);
    _duetBloc.stream.listen(_surfaceErrors);
  }

  void _bootstrapRepository(AuthState authState) {
    final user = authState.user;
    if (user != null && SupabaseConfig.isConfigured) {
      _duetBloc.add(DuetRepositoryReplaced(
        SupabaseDuetRepository(sb.Supabase.instance.client, user.id, user.email ?? ''),
      ));
    } else if (authState.canEnterApp) {
      _duetBloc.add(DuetLoaded(LocalDuetRepository()));
    }
  }

  String? _lastError;
  void _surfaceErrors(DuetDataState s) {
    final msg = s.errorMessage;
    if (msg == null || msg == _lastError) return;
    _lastError = msg;
    _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _authBloc.close();
    _duetBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<DuetBloc>.value(value: _duetBloc),
      ],
      child: BlocBuilder<DuetBloc, DuetDataState>(
        buildWhen: (a, b) => a.state?.data.profile.theme != b.state?.data.profile.theme,
        builder: (context, data) {
          final themeName = data.state?.data.profile.theme ?? ThemeName.duetPink;
          return MaterialApp.router(
            title: 'Duet',
            debugShowCheckedModeBanner: false,
            theme: DuetAppTheme.fromThemeName(themeName),
            routerConfig: _router,
            scaffoldMessengerKey: _messengerKey,
          );
        },
      ),
    );
  }
}
