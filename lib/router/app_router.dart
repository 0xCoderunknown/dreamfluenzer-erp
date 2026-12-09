import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../config/agency_config.dart';
import '../models/lead_model.dart';
import '../models/proposal_model.dart';
import '../providers/auth_provider.dart';
import '../screens/clients_screen.dart';
import '../screens/creators_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/invoices_screen.dart';
import '../screens/leads_screen.dart';
import '../screens/ledger_screen.dart';
import '../screens/login_screen.dart';
import '../screens/project_details_screen.dart';
import '../screens/projects_screen.dart';
import '../screens/proposal_screen.dart';
import '../screens/shell_screen.dart';

abstract class AppRouter {
  static GoRouter createRouter(AppAuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/dashboard',
      refreshListenable: authProvider,
      // Authentication Guard Redirect:
      // - If auth state is not yet initialized, suspend redirection to avoid flashing the login screen.
      // - If the user is logged out and not on login page, force redirect to /login.
      // - If the user is logged in and tries to access /login, redirect to /dashboard.
      redirect: (BuildContext context, GoRouterState state) {
        if (!AgencyConfig.loginRequired) {
          if (state.matchedLocation == '/login') {
            return '/dashboard';
          }
          return null;
        }

        if (!authProvider.isInitialized) {
          return null;
        }

        final bool loggedIn = authProvider.isAuthenticated;
        final bool loggingIn = state.matchedLocation == '/login';

        if (!loggedIn && !loggingIn) {
          return '/login';
        }

        if (loggedIn && loggingIn) {
          return '/dashboard';
        }

        if (state.matchedLocation == '/proposal_engine' &&
            state.extra == null) {
          return '/leads';
        }

        return null;
      },
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Page not found',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Go to Dashboard'),
              ),
            ],
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: '/login',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: LoginScreen()),
        ),

        ShellRoute(
          builder: (context, state, child) => ShellScreen(child: child),
          routes: [
            GoRoute(
              path: '/dashboard',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: DashboardScreen()),
            ),
            GoRoute(
              path: '/creators',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: CreatorRosterScreen()),
            ),
            GoRoute(
              path: '/clients',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ClientsScreen()),
            ),
            GoRoute(
              path: '/projects',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ProjectsScreen()),
            ),
            GoRoute(
              path: '/projects/:id',
              pageBuilder: (context, state) {
                final id = state.pathParameters['id']!;
                return NoTransitionPage(
                  child: ProjectDetailsScreen(projectId: id),
                );
              },
            ),
            GoRoute(
              path: '/invoices',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: InvoicesScreen()),
            ),
            GoRoute(
              path: '/ledger',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: FinancialLedgerScreen()),
            ),
            GoRoute(
              path: '/leads',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: LeadsScreen()),
            ),
            GoRoute(
              path: '/proposal_engine',
              pageBuilder: (context, state) {
                final extra = state.extra;
                if (extra is Map<String, dynamic> && extra['lead'] is Lead) {
                  final proposal = extra['proposal'];
                  return NoTransitionPage(
                    child: ProposalEngineScreen(
                      lead: extra['lead'] as Lead,
                      existingProposal: proposal is Proposal ? proposal : null,
                    ),
                  );
                } else if (extra is Lead) {
                  return NoTransitionPage(
                    child: ProposalEngineScreen(lead: extra),
                  );
                }
                return const NoTransitionPage(child: LeadsScreen());
              },
            ),
          ],
        ),
      ],
    );
  }
}
