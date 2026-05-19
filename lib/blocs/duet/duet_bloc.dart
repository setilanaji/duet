import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../data/duet_repository.dart';
import '../../domain/finance.dart';
import '../../domain/models.dart';
import '../../domain/seed.dart';

abstract class DuetEvent extends Equatable {
  const DuetEvent();
  @override
  List<Object?> get props => const [];
}

class DuetLoaded extends DuetEvent {
  final DuetRepository repository;
  const DuetLoaded(this.repository);
}

class DuetMonthChanged extends DuetEvent {
  final String month;
  const DuetMonthChanged(this.month);
  @override
  List<Object?> get props => [month];
}

class DuetTransactionAdded extends DuetEvent {
  final Transaction transaction;
  const DuetTransactionAdded(this.transaction);
}

class DuetTransactionUpdated extends DuetEvent {
  final String transactionId;
  final Transaction Function(Transaction current) update;
  const DuetTransactionUpdated(this.transactionId, this.update);
}

class DuetTransactionDeleted extends DuetEvent {
  final String transactionId;
  const DuetTransactionDeleted(this.transactionId);
}

class DuetBudgetLimitChanged extends DuetEvent {
  final String categoryId;
  final double monthlyLimit;
  const DuetBudgetLimitChanged(this.categoryId, this.monthlyLimit);
}

class DuetGoalProgressChanged extends DuetEvent {
  final String goalId;
  final double savedAmount;
  const DuetGoalProgressChanged(this.goalId, this.savedAmount);
}

class DuetGoalAdded extends DuetEvent {
  final Goal goal;
  const DuetGoalAdded(this.goal);
}

class DuetProfileChanged extends DuetEvent {
  final Profile Function(Profile current) update;
  const DuetProfileChanged(this.update);
}

class DuetAccountAdded extends DuetEvent {
  final Account account;
  const DuetAccountAdded(this.account);
}

class DuetAccountUpdated extends DuetEvent {
  final String accountId;
  final Account Function(Account current) update;
  const DuetAccountUpdated(this.accountId, this.update);
}

class DuetResetRequested extends DuetEvent {
  const DuetResetRequested();
}

class DuetRepositoryReplaced extends DuetEvent {
  final DuetRepository repository;
  const DuetRepositoryReplaced(this.repository);
}

enum DuetStatus { initial, loading, ready, error }

class DuetDataState extends Equatable {
  final DuetStatus status;
  final DuetState? state;
  final String? exportJson;
  final String? errorMessage;

  const DuetDataState({
    this.status = DuetStatus.initial,
    this.state,
    this.exportJson,
    this.errorMessage,
  });

  DuetDataState copyWith({
    DuetStatus? status,
    DuetState? state,
    String? exportJson,
    bool clearExport = false,
    String? errorMessage,
    bool clearError = false,
  }) =>
      DuetDataState(
        status: status ?? this.status,
        state: state ?? this.state,
        exportJson: clearExport ? null : (exportJson ?? this.exportJson),
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, state, exportJson, errorMessage];
}

class DuetBloc extends Bloc<DuetEvent, DuetDataState> {
  DuetRepository? _repository;
  final _uuid = const Uuid();

  DuetBloc() : super(const DuetDataState()) {
    on<DuetLoaded>(_onLoaded);
    on<DuetRepositoryReplaced>(_onRepositoryReplaced);
    on<DuetMonthChanged>(_onMonthChanged);
    on<DuetTransactionAdded>(_onTransactionAdded);
    on<DuetTransactionUpdated>(_onTransactionUpdated);
    on<DuetTransactionDeleted>(_onTransactionDeleted);
    on<DuetBudgetLimitChanged>(_onBudgetLimitChanged);
    on<DuetGoalProgressChanged>(_onGoalProgressChanged);
    on<DuetGoalAdded>(_onGoalAdded);
    on<DuetProfileChanged>(_onProfileChanged);
    on<DuetAccountAdded>(_onAccountAdded);
    on<DuetAccountUpdated>(_onAccountUpdated);
    on<DuetResetRequested>(_onReset);
  }

  Future<void> _onLoaded(DuetLoaded event, Emitter<DuetDataState> emit) async {
    _repository = event.repository;
    emit(state.copyWith(status: DuetStatus.loading));
    try {
      final data = await event.repository.load();
      emit(DuetDataState(
        status: DuetStatus.ready,
        state: hydrateDuetState(data),
      ));
    } catch (err) {
      emit(state.copyWith(status: DuetStatus.error, errorMessage: err.toString()));
    }
  }

  Future<void> _onRepositoryReplaced(
      DuetRepositoryReplaced event, Emitter<DuetDataState> emit) async {
    _repository = event.repository;
    emit(state.copyWith(status: DuetStatus.loading));
    try {
      final data = await event.repository.load();
      emit(DuetDataState(
        status: DuetStatus.ready,
        state: hydrateDuetState(data, month: state.state?.month ?? '2026-03'),
      ));
    } catch (err) {
      emit(state.copyWith(status: DuetStatus.error, errorMessage: err.toString()));
    }
  }

  void _onMonthChanged(DuetMonthChanged event, Emitter<DuetDataState> emit) {
    final s = state.state;
    if (s == null) return;
    emit(state.copyWith(state: hydrateDuetState(s.data, month: event.month)));
  }

  Future<void> _onTransactionAdded(
      DuetTransactionAdded event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final tx = event.transaction.id.isEmpty
        ? Transaction(
            id: _uuid.v4(),
            accountId: event.transaction.accountId,
            categoryId: event.transaction.categoryId,
            amount: event.transaction.amount,
            date: event.transaction.date,
            merchant: event.transaction.merchant,
            note: event.transaction.note,
            paymentType: event.transaction.paymentType,
            recurring: event.transaction.recurring,
          )
        : event.transaction;
    final data = s.data.copyWith(transactions: [...s.data.transactions, tx]);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onTransactionUpdated(
      DuetTransactionUpdated event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final transactions = s.data.transactions
        .map((t) => t.id == event.transactionId ? event.update(t) : t)
        .toList();
    final data = s.data.copyWith(transactions: transactions);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onTransactionDeleted(
      DuetTransactionDeleted event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final data = s.data.copyWith(
      transactions: s.data.transactions.where((t) => t.id != event.transactionId).toList(),
    );
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onBudgetLimitChanged(
      DuetBudgetLimitChanged event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final budgets = [...s.data.budgets];
    final idx = budgets.indexWhere((b) => b.categoryId == event.categoryId);
    if (idx >= 0) {
      budgets[idx] = budgets[idx].copyWith(monthlyLimit: event.monthlyLimit < 0 ? 0 : event.monthlyLimit);
    } else {
      budgets.add(Budget(
        id: _uuid.v4(),
        categoryId: event.categoryId,
        monthlyLimit: event.monthlyLimit < 0 ? 0 : event.monthlyLimit,
      ));
    }
    final data = s.data.copyWith(budgets: budgets);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onGoalProgressChanged(
      DuetGoalProgressChanged event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final goals = s.data.goals.map((g) {
      if (g.id != event.goalId) return g;
      final clamped = event.savedAmount.clamp(0.0, g.targetAmount);
      return g.copyWith(savedAmount: clamped.toDouble());
    }).toList();
    final data = s.data.copyWith(goals: goals);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onGoalAdded(DuetGoalAdded event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final goal = event.goal.id.isEmpty
        ? Goal(
            id: _uuid.v4(),
            title: event.goal.title,
            targetAmount: event.goal.targetAmount,
            savedAmount: event.goal.savedAmount.clamp(0.0, event.goal.targetAmount).toDouble(),
            targetDate: event.goal.targetDate,
            icon: event.goal.icon,
            color: event.goal.color,
          )
        : event.goal;
    final data = s.data.copyWith(goals: [...s.data.goals, goal]);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onProfileChanged(
      DuetProfileChanged event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final data = s.data.copyWith(profile: event.update(s.data.profile));
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onAccountAdded(DuetAccountAdded event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final acc = event.account.id.isEmpty
        ? Account(
            id: _uuid.v4(),
            name: event.account.name,
            type: event.account.type,
            balance: event.account.balance,
            color: event.account.color,
            icon: event.account.icon,
            manualBalance: event.account.manualBalance,
          )
        : event.account;
    final data = s.data.copyWith(accounts: [...s.data.accounts, acc]);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onAccountUpdated(
      DuetAccountUpdated event, Emitter<DuetDataState> emit) async {
    final s = state.state;
    if (s == null) return;
    final accounts =
        s.data.accounts.map((a) => a.id == event.accountId ? event.update(a) : a).toList();
    final data = s.data.copyWith(accounts: accounts);
    await _emitAndSave(emit, hydrateDuetState(data, month: s.month));
  }

  Future<void> _onReset(DuetResetRequested event, Emitter<DuetDataState> emit) async {
    await _repository?.reset();
    final data = duetSeedData;
    emit(DuetDataState(status: DuetStatus.ready, state: hydrateDuetState(data)));
    await _repository?.save(data);
  }

  Future<void> _emitAndSave(Emitter<DuetDataState> emit, DuetState next) async {
    emit(state.copyWith(state: next, status: DuetStatus.ready, clearError: true));
    try {
      await _repository?.save(next.data);
    } catch (err) {
      emit(state.copyWith(errorMessage: err.toString()));
    }
  }

  String buildExportPayload() {
    final s = state.state;
    if (s == null) return '{}';
    return const JsonEncoder.withIndent('  ').convert({
      ...s.data.toJson(),
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'schemaVersion': 1,
    });
  }
}
