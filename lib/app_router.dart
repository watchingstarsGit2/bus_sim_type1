import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/offices/office_list_screen.dart';
import 'screens/offices/office_detail_screen.dart';
import 'screens/offices/create_office_screen.dart';
import 'screens/buses/bus_list_screen.dart';
import 'screens/buses/bus_detail_screen.dart';
import 'screens/buses/create_bus_screen.dart';
import 'screens/routes/route_list_screen.dart';
import 'screens/routes/route_detail_screen.dart';
import 'screens/routes/create_route_screen.dart';
import 'screens/bookings/booking_list_screen.dart';
import 'screens/bookings/booking_detail_screen.dart';
import 'screens/wallet/wallet_screen.dart';
import 'screens/wallet/transaction_history_screen.dart';
import 'screens/wallet/add_bbucks_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/settings/profile_screen.dart';
import 'screens/settings/about_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isLoggedOut = session == null;

      final isLoggingIn = state.location.startsWith('/login') ||
                         state.location.startsWith('/signup') ||
                         state.location == '/forgot-password';

      if (isLoggedOut && !isLoggingIn) {
        return '/login';
      }

      if (!isLoggedOut && isLoggingIn) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return DashboardShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/offices',
            name: 'offices',
            builder: (context, state) => const OfficeListScreen(),
            routes: [
              GoRoute(
                path: '/new',
                name: 'create-office',
                builder: (context, state) => const CreateOfficeScreen(),
              ),
              GoRoute(
                path: '/:officeId',
                name: 'office-detail',
                builder: (context, state) {
                  final officeId = state.pathParameters['officeId']!;
                  return OfficeDetailScreen(officeId: officeId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/buses',
            name: 'buses',
            builder: (context, state) => const BusListScreen(),
            routes: [
              GoRoute(
                path: '/new',
                name: 'create-bus',
                builder: (context, state) => const CreateBusScreen(),
              ),
              GoRoute(
                path: '/:busId',
                name: 'bus-detail',
                builder: (context, state) {
                  final busId = state.pathParameters['busId']!;
                  return BusDetailScreen(busId: busId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/routes',
            name: 'routes',
            builder: (context, state) => const RouteListScreen(),
            routes: [
              GoRoute(
                path: '/new',
                name: 'create-route',
                builder: (context, state) => const CreateRouteScreen(),
              ),
              GoRoute(
                path: '/:routeId',
                name: 'route-detail',
                builder: (context, state) {
                  final routeId = state.pathParameters['routeId']!;
                  return RouteDetailScreen(routeId: routeId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/bookings',
            name: 'bookings',
            builder: (context, state) => const BookingListScreen(),
            routes: [
              GoRoute(
                path: '/:bookingId',
                name: 'booking-detail',
                builder: (context, state) {
                  final bookingId = state.pathParameters['bookingId']!;
                  return BookingDetailScreen(bookingId: bookingId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/wallet',
            name: 'wallet',
            builder: (context, state) => const WalletScreen(),
            routes: [
              GoRoute(
                path: '/transactions',
                name: 'transactions',
                builder: (context, state) => const TransactionHistoryScreen(),
              ),
              GoRoute(
                path: '/add-bbucks',
                name: 'add-bbucks',
                builder: (context, state) => const AddBBucksScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: '/about',
                name: 'about',
                builder: (context, state) => const AboutScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            Text('Page not found: ${state.location}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

class DashboardShell extends StatelessWidget {
  final Widget child;

  const DashboardShell({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(GoRouterState.of(context).location),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business),
            label: 'Offices',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus),
            label: 'Buses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Routes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.wallet),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(String location) {
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/offices')) return 1;
    if (location.startsWith('/buses')) return 2;
    if (location.startsWith('/routes')) return 3;
    if (location.startsWith('/wallet')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/offices');
        break;
      case 2:
        context.go('/buses');
        break;
      case 3:
        context.go('/routes');
        break;
      case 4:
        context.go('/wallet');
        break;
    }
  }
}