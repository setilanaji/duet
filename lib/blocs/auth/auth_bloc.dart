import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../data/supabase_config.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => const [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthSessionChanged extends AuthEvent {
  final sb.Session? session;
  const AuthSessionChanged(this.session);
  @override
  List<Object?> get props => [session?.user.id];
}

class AuthMagicLinkRequested extends AuthEvent {
  final String email;
  const AuthMagicLinkRequested(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthSignedOut extends AuthEvent {
  const AuthSignedOut();
}

class AuthDemoModeRequested extends AuthEvent {
  const AuthDemoModeRequested();
}

class AuthState extends Equatable {
  final sb.User? user;
  final bool isDemoMode;
  final bool isSendingLink;
  final String? linkError;
  final String? linkSentTo;

  const AuthState({
    this.user,
    this.isDemoMode = false,
    this.isSendingLink = false,
    this.linkError,
    this.linkSentTo,
  });

  bool get isAuthenticated => user != null;
  bool get canEnterApp => isAuthenticated || isDemoMode;

  AuthState copyWith({
    sb.User? user,
    bool? isDemoMode,
    bool? isSendingLink,
    String? linkError,
    String? linkSentTo,
    bool clearLinkError = false,
    bool clearLinkSentTo = false,
    bool clearUser = false,
  }) =>
      AuthState(
        user: clearUser ? null : (user ?? this.user),
        isDemoMode: isDemoMode ?? this.isDemoMode,
        isSendingLink: isSendingLink ?? this.isSendingLink,
        linkError: clearLinkError ? null : (linkError ?? this.linkError),
        linkSentTo: clearLinkSentTo ? null : (linkSentTo ?? this.linkSentTo),
      );

  @override
  List<Object?> get props => [user?.id, isDemoMode, isSendingLink, linkError, linkSentTo];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  StreamSubscription<sb.AuthState>? _sub;

  AuthBloc() : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthSessionChanged>(_onSessionChanged);
    on<AuthMagicLinkRequested>(_onMagicLink);
    on<AuthSignedOut>(_onSignedOut);
    on<AuthDemoModeRequested>(_onDemoMode);
  }

  void _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    if (!SupabaseConfig.isConfigured) {
      emit(state.copyWith(isDemoMode: true));
      return;
    }
    final client = sb.Supabase.instance.client;
    emit(state.copyWith(user: client.auth.currentUser));
    _sub?.cancel();
    _sub = client.auth.onAuthStateChange.listen((authChange) {
      add(AuthSessionChanged(authChange.session));
    });
  }

  void _onSessionChanged(AuthSessionChanged event, Emitter<AuthState> emit) {
    emit(state.copyWith(
      user: event.session?.user,
      clearUser: event.session == null,
    ));
  }

  Future<void> _onMagicLink(AuthMagicLinkRequested event, Emitter<AuthState> emit) async {
    if (!SupabaseConfig.isConfigured) {
      emit(state.copyWith(
        linkError: 'Supabase is not configured. Use demo mode to explore.',
      ));
      return;
    }
    emit(state.copyWith(isSendingLink: true, clearLinkError: true, clearLinkSentTo: true));
    try {
      await sb.Supabase.instance.client.auth.signInWithOtp(
        email: event.email,
        emailRedirectTo: SupabaseConfig.authRedirectUrl.isEmpty
            ? null
            : SupabaseConfig.authRedirectUrl,
      );
      emit(state.copyWith(isSendingLink: false, linkSentTo: event.email));
    } catch (err) {
      emit(state.copyWith(isSendingLink: false, linkError: err.toString()));
    }
  }

  Future<void> _onSignedOut(AuthSignedOut event, Emitter<AuthState> emit) async {
    if (SupabaseConfig.isConfigured) {
      try {
        await sb.Supabase.instance.client.auth.signOut();
      } catch (_) {}
    }
    emit(const AuthState());
  }

  void _onDemoMode(AuthDemoModeRequested event, Emitter<AuthState> emit) {
    emit(state.copyWith(isDemoMode: true));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
