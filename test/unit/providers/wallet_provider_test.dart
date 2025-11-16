import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import '../../../lib/providers/wallet_provider.dart';
import '../../../lib/models/transaction.dart';
import '../../../lib/services/supabase_service.dart';

@GenerateMocks([SupabaseService])
void main() {
  group('WalletProvider Tests', () {
    late ProviderContainer container;
    late MockSupabaseService mockSupabaseService;
    late WalletNotifier walletNotifier;

    setUp(() {
      mockSupabaseService = MockSupabaseService();
      container = ProviderContainer(
        overrides: [
          supabaseServiceProvider.overrideWithValue(mockSupabaseService),
        ],
      );
      walletNotifier = container.read(walletProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state should have zero balance and empty transactions', () {
      final state = walletNotifier.state;
      expect(state.balance, equals(0));
      expect(state.transactions, isEmpty);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
    });

    group('creditBBucks', () {
      test('should increase balance when credited', () async {
        // Arrange
        const transaction = Transaction(
          id: 'test-1',
          userId: 'user-1',
          companyId: 'company-1',
          amount: 100,
          type: TransactionType.income,
          category: 'Test',
          description: 'Test credit',
          createdAt: null,
          updatedAt: null,
        );

        when(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: anyNamed('amount'),
          type: anyNamed('type'),
          category: anyNamed('category'),
          description: anyNamed('description'),
          referenceId: anyNamed('referenceId'),
          metadata: anyNamed('metadata'),
        )).thenAnswer((_) async => transaction);

        when(mockSupabaseService.updateUserBalance(
          userId: anyNamed('userId'),
          amountChange: anyNamed('amountChange'),
        )).thenAnswer((_) async {});

        // Act
        await walletNotifier.creditBBucks(100, 'Test', 'Test credit');

        // Assert
        verify(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: 100,
          type: TransactionType.income,
          category: 'Test',
          description: 'Test credit',
          referenceId: null,
          metadata: anyNamed('metadata'),
        )).called(1);

        verify(mockSupabaseService.updateUserBalance(
          userId: anyNamed('userId'),
          amountChange: 100,
        )).called(1);

        final state = walletNotifier.state;
        expect(state.balance, equals(100));
        expect(state.transactions.length, equals(1));
        expect(state.transactions.first.amount, equals(100));
        expect(state.isLoading, isFalse);
      });

      test('should throw error for negative amount', () async {
        // Act & Assert
        expect(
          () => walletNotifier.creditBBucks(-50, 'Test', 'Test'),
          throwsA(isA<Exception>()),
        );
      });

      test('should handle errors gracefully', () async {
        // Arrange
        when(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: anyNamed('amount'),
          type: anyNamed('type'),
          category: anyNamed('category'),
          description: anyNamed('description'),
          referenceId: anyNamed('referenceId'),
          metadata: anyNamed('metadata'),
        )).thenThrow(Exception('Database error'));

        // Act
        await walletNotifier.creditBBucks(100, 'Test', 'Test credit');

        // Assert
        final state = walletNotifier.state;
        expect(state.isLoading, isFalse);
        expect(state.error, equals('Exception: Database error'));
      });
    });

    group('debitBBucks', () {
      setUp(() {
        // Set initial balance for debit tests
        walletNotifier.state = walletNotifier.state.copyWith(balance: 500);
      });

      test('should decrease balance when debited', () async {
        // Arrange
        const transaction = Transaction(
          id: 'test-2',
          userId: 'user-1',
          companyId: 'company-1',
          amount: 200,
          type: TransactionType.expense,
          category: 'Test',
          description: 'Test debit',
          createdAt: null,
          updatedAt: null,
        );

        when(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: anyNamed('amount'),
          type: anyNamed('type'),
          category: anyNamed('category'),
          description: anyNamed('description'),
          referenceId: anyNamed('referenceId'),
          metadata: anyNamed('metadata'),
        )).thenAnswer((_) async => transaction);

        when(mockSupabaseService.updateUserBalance(
          userId: anyNamed('userId'),
          amountChange: anyNamed('amountChange'),
        )).thenAnswer((_) async {});

        // Act
        await walletNotifier.debitBBucks(200, 'Test', 'Test debit');

        // Assert
        verify(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: 200,
          type: TransactionType.expense,
          category: 'Test',
          description: 'Test debit',
          referenceId: null,
          metadata: anyNamed('metadata'),
        )).called(1);

        verify(mockSupabaseService.updateUserBalance(
          userId: anyNamed('userId'),
          amountChange: -200,
        )).called(1);

        final state = walletNotifier.state;
        expect(state.balance, equals(300)); // 500 - 200
        expect(state.transactions.length, equals(1));
        expect(state.isLoading, isFalse);
      });

      test('should throw error for insufficient balance', () async {
        // Act & Assert
        expect(
          () => walletNotifier.debitBBucks(1000, 'Test', 'Test debit'),
          throwsA(isA<Exception>()),
        );
      });

      test('should throw error for negative amount', () async {
        // Act & Assert
        expect(
          () => walletNotifier.debitBBucks(-50, 'Test', 'Test debit'),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('transaction helpers', () {
      setUp(() {
        // Set up test transactions
        final now = DateTime.now();
        final transactions = [
          Transaction(
            id: '1',
            userId: 'user-1',
            companyId: 'company-1',
            amount: 100,
            type: TransactionType.income,
            category: 'Test',
            description: 'Today income',
            createdAt: now,
            updatedAt: now,
          ),
          Transaction(
            id: '2',
            userId: 'user-1',
            companyId: 'company-1',
            amount: 50,
            type: TransactionType.expense,
            category: 'Test',
            description: 'Yesterday expense',
            createdAt: now.subtract(const Duration(days: 1)),
            updatedAt: now.subtract(const Duration(days: 1)),
          ),
        ];

        walletNotifier.state = walletNotifier.state.copyWith(
          balance: 1000,
          transactions: transactions,
        );
      });

      test('getTodayTransactions should return today''s transactions', () {
        final todayTransactions = walletNotifier.getTodayTransactions();
        expect(todayTransactions.length, equals(1));
        expect(todayTransactions.first.id, equals('1'));
      });

      test('getThisWeekTransactions should return this week''s transactions', () {
        final weekTransactions = walletNotifier.getThisWeekTransactions();
        expect(weekTransactions.length, equals(2));
      });

      test('getIncomeTransactions should return income transactions only', () {
        final incomeTransactions = walletNotifier.getIncomeTransactions();
        expect(incomeTransactions.length, equals(1));
        expect(incomeTransactions.first.amount, equals(100));
      });

      test('getExpenseTransactions should return expense transactions only', () {
        final expenseTransactions = walletNotifier.getExpenseTransactions();
        expect(expenseTransactions.length, equals(1));
        expect(expenseTransactions.first.amount, equals(50));
      });

      test('getTotalIncome should sum income amounts', () {
        final totalIncome = walletNotifier.getTotalIncome();
        expect(totalIncome, equals(100));
      });

      test('getTotalExpenses should sum expense amounts', () {
        final totalExpenses = walletNotifier.getTotalExpenses();
        expect(totalExpenses, equals(50));
      });

      test('canAfford should check balance sufficiency', () {
        expect(walletNotifier.canAfford(500), isTrue);
        expect(walletNotifier.canAfford(2000), isFalse);
      });
    });

    group('ad rewards', () {
      test('addAdReward should credit BBucks with metadata', () async {
        // Arrange
        const transaction = Transaction(
          id: 'test-3',
          userId: 'user-1',
          companyId: 'company-1',
          amount: 25,
          type: TransactionType.income,
          category: 'Reward',
          description: 'Ad reward completed',
          createdAt: null,
          updatedAt: null,
        );

        when(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: anyNamed('amount'),
          type: anyNamed('type'),
          category: anyNamed('category'),
          description: anyNamed('description'),
          referenceId: anyNamed('referenceId'),
          metadata: anyNamed('metadata'),
        )).thenAnswer((_) async => transaction);

        when(mockSupabaseService.updateUserBalance(
          userId: anyNamed('userId'),
          amountChange: anyNamed('amountChange'),
        )).thenAnswer((_) async {});

        // Act
        await walletNotifier.addAdReward(25);

        // Assert
        verify(mockSupabaseService.createTransaction(
          userId: anyNamed('userId'),
          companyId: anyNamed('companyId'),
          amount: 25,
          type: TransactionType.income,
          category: 'Reward',
          description: 'Ad reward completed',
          referenceId: null,
          metadata: argThat(
            contains('source'),
            named: 'metadata',
          ),
        )).called(1);

        verify(mockSupabaseService.updateUserBalance(
          userId: anyNamed('userId'),
          amountChange: 25,
        )).called(1);
      });

      test('should throw error for zero or negative reward', () async {
        // Act & Assert
        expect(
          () => walletNotifier.addAdReward(0),
          throwsA(isA<Exception>()),
        );

        expect(
          () => walletNotifier.addAdReward(-10),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('error handling', () {
      test('clearError should clear error state', () {
        // Arrange
        walletNotifier.state = walletNotifier.state.copyWith(error: 'Test error');

        // Act
        walletNotifier.clearError();

        // Assert
        expect(walletNotifier.state.error, isNull);
      });

      test('refreshBalance should load wallet data', () async {
        // Arrange
        const user = User(
          id: 'user-1',
          email: 'test@example.com',
          bbucksBalance: 1000,
          level: 1,
          totalRevenue: 5000,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isActive: true,
        );

        when(mockSupabaseService.getUserProfile('user-1'))
            .thenAnswer((_) async => user);

        // Act
        await walletNotifier.refreshBalance();

        // Assert
        verify(mockSupabaseService.getUserProfile('user-1')).called(1);
        expect(walletNotifier.state.balance, equals(1000));
      });
    });
  });
}