import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/transaction.dart';
import '../models/user.dart';
import '../services/supabase_service.dart';

class WalletState {
  final int balance;
  final List<Transaction> transactions;
  final bool isLoading;
  final String? error;

  const WalletState({
    this.balance = 0,
    this.transactions = const [],
    this.isLoading = false,
    this.error,
  });

  WalletState copyWith({
    int? balance,
    List<Transaction>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  WalletNotifier(this._supabaseService) : super(const WalletState());

  final SupabaseService _supabaseService;

  Future<void> loadWallet() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final user = await _supabaseService.getUserProfile(userId);
      final transactions = await _supabaseService.getUserTransactions(userId, limit: 50);

      state = state.copyWith(
        balance: user.bbucksBalance,
        transactions: transactions,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> creditBBucks(int amount, String category, String description,
      {String? referenceId, Map<String, dynamic>? metadata}) async {
    if (amount <= 0) {
      throw Exception('Amount must be positive');
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final transaction = await _supabaseService.createTransaction(
        userId: userId,
        companyId: userId,
        amount: amount,
        type: TransactionType.income,
        category: category,
        description: description,
        referenceId: referenceId,
        metadata: metadata,
      );

      await _supabaseService.updateUserBalance(userId, amount);

      final updatedTransactions = [transaction, ...state.transactions];
      final newBalance = state.balance + amount;

      state = state.copyWith(
        balance: newBalance,
        transactions: updatedTransactions,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> debitBBucks(int amount, String category, String description,
      {String? referenceId, Map<String, dynamic>? metadata}) async {
    if (amount <= 0) {
      throw Exception('Amount must be positive');
    }

    if (state.balance < amount) {
      throw Exception('Insufficient BBucks balance');
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final transaction = await _supabaseService.createTransaction(
        userId: userId,
        companyId: userId,
        amount: amount,
        type: TransactionType.expense,
        category: category,
        description: description,
        referenceId: referenceId,
        metadata: metadata,
      );

      await _supabaseService.updateUserBalance(userId, -amount);

      final updatedTransactions = [transaction, ...state.transactions];
      final newBalance = state.balance - amount;

      state = state.copyWith(
        balance: newBalance,
        transactions: updatedTransactions,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> addAdReward(int amount) async {
    if (amount <= 0) {
      throw Exception('Reward amount must be positive');
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await creditBBucks(
        amount,
        'Reward',
        'Ad reward completed',
        metadata: {
          'source': 'ad_reward',
          'rewarded_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> purchaseBBucks(int amount, String paymentMethod) async {
    if (amount <= 0) {
      throw Exception('Purchase amount must be positive');
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await creditBBucks(
        amount,
        'Purchase',
        'BBucks purchase via $paymentMethod',
        metadata: {
          'source': 'purchase',
          'payment_method': paymentMethod,
          'purchased_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refreshBalance() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final user = await _supabaseService.getUserProfile(userId);

      state = state.copyWith(balance: user.bbucksBalance);
    } catch (e) {
      debugPrint('Error refreshing balance: $e');
    }
  }

  Future<void> loadMoreTransactions({int limit = 20}) async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final lastTransaction = state.transactions.isNotEmpty
          ? state.transactions.last
          : null;

      final newTransactions = await _supabaseService.getUserTransactions(
        userId,
        limit: limit,
        offset: state.transactions.length,
      );

      final updatedTransactions = [...state.transactions, ...newTransactions];

      state = state.copyWith(transactions: updatedTransactions);
    } catch (e) {
      debugPrint('Error loading more transactions: $e');
    }
  }

  List<Transaction> getTodayTransactions() {
    return state.transactions
        .where((transaction) => transaction.isToday)
        .toList();
  }

  List<Transaction> getThisWeekTransactions() {
    return state.transactions
        .where((transaction) => transaction.isThisWeek)
        .toList();
  }

  List<Transaction> getThisMonthTransactions() {
    return state.transactions
        .where((transaction) => transaction.isThisMonth)
        .toList();
  }

  List<Transaction> getIncomeTransactions() {
    return state.transactions
        .where((transaction) => transaction.isIncome)
        .toList();
  }

  List<Transaction> getExpenseTransactions() {
    return state.transactions
        .where((transaction) => transaction.isExpense)
        .toList();
  }

  List<Transaction> getTransactionsByCategory(String category) {
    return state.transactions
        .where((transaction) =>
            transaction.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  int getTotalIncome({DateTime? startDate, DateTime? endDate}) {
    var incomeTransactions = getIncomeTransactions();

    if (startDate != null) {
      incomeTransactions = incomeTransactions
          .where((t) => t.createdAt.isAfter(startDate))
          .toList();
    }

    if (endDate != null) {
      incomeTransactions = incomeTransactions
          .where((t) => t.createdAt.isBefore(endDate))
          .toList();
    }

    return incomeTransactions.fold(0, (sum, t) => sum + t.amount);
  }

  int getTotalExpenses({DateTime? startDate, DateTime? endDate}) {
    var expenseTransactions = getExpenseTransactions();

    if (startDate != null) {
      expenseTransactions = expenseTransactions
          .where((t) => t.createdAt.isAfter(startDate))
          .toList();
    }

    if (endDate != null) {
      expenseTransactions = expenseTransactions
          .where((t) => t.createdAt.isBefore(endDate))
          .toList();
    }

    return expenseTransactions.fold(0, (sum, t) => sum + t.amount);
  }

  Map<String, int> getExpensesByCategory() {
    final expensesByCategory = <String, int>{};

    for (final transaction in getExpenseTransactions()) {
      final category = transaction.category.toLowerCase();
      expensesByCategory[category] = (expensesByCategory[category] ?? 0) + transaction.amount;
    }

    return expensesByCategory;
  }

  bool canAfford(int amount) {
    return state.balance >= amount;
  }

  void refreshWallet() {
    loadWallet();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, WalletState>((ref) {
  return WalletNotifier(ref.read(supabaseServiceProvider));
});

final balanceProvider = Provider<int>((ref) {
  return ref.watch(walletProvider).balance;
});

final transactionsProvider = Provider<List<Transaction>>((ref) {
  return ref.watch(walletProvider).transactions;
});

final todayTransactionsProvider = Provider<List<Transaction>>((ref) {
  return ref.read(walletProvider).getTodayTransactions();
});

final thisWeekTransactionsProvider = Provider<List<Transaction>>((ref) {
  return ref.read(walletProvider).getThisWeekTransactions();
});

final thisMonthTransactionsProvider = Provider<List<Transaction>>((ref) {
  return ref.read(walletProvider).getThisMonthTransactions();
});