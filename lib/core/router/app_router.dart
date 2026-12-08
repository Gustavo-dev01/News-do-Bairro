import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../../shared/widgets/mobile_container.dart';
import '../../shared/widgets/web_top_nav.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/occurrences/presentation/occurrences_feed_screen.dart';
import '../../features/occurrences/presentation/map_feed_screen.dart';
import '../../features/occurrences/presentation/create_occurrence_screen.dart';
import '../../features/announcements/presentation/create_announcement_screen.dart';
import '../../features/polls/presentation/citizen_polls_screen.dart';
import '../../features/polls/presentation/create_poll_screen.dart';
import '../../features/polls/presentation/poll_detail_screen.dart';
import '../../features/emergency/presentation/useful_contacts_screen.dart';
import '../../features/profile/presentation/user_profile_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/notifications/presentation/notifications_center_screen.dart';
import '../../features/occurrences/presentation/occurrence_detail_screen.dart';
import '../../features/occurrences/presentation/occurrence_route_screen.dart';
import '../../features/occurrences/presentation/submission_success_screen.dart';

GoRouter createRouter(AppState appState) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: appState,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isAuthPage = loc == '/login' || loc == '/cadastro';
      if (!appState.isLoggedIn && !isAuthPage) return '/login';
      if (appState.isLoggedIn && isAuthPage) return '/ocorrencias';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(appState: appState),
      ),
      GoRoute(
        path: '/cadastro',
        builder: (context, state) => RegisterScreen(appState: appState),
      ),
      // Shell com IndexedStack mantém todas as abas vivas em memória (troca instantânea).
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          if (!isDesktopLayout(context)) return navigationShell;
          return Material(
            color: AppColors.background,
            child: Column(
              children: [
                WebTopNav(
                  currentIndex: navigationShell.currentIndex,
                  onSelectBranch: (index) => navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  ),
                  appState: appState,
                ),
                Expanded(child: navigationShell),
              ],
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: '/ocorrencias',
                builder: (context, state) => OccurrencesFeedScreen(appState: appState),
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: '/mapa',
                builder: (context, state) => MapFeedScreen(appState: appState),
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: '/enquetes',
                builder: (context, state) => CitizenPollsScreen(appState: appState),
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: '/emergencia',
                builder: (context, state) => UsefulContactsScreen(appState: appState),
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: '/perfil',
                builder: (context, state) => UserProfileScreen(appState: appState),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/criar-ocorrencia',
        pageBuilder: (context, state) => _smoothPage(state, CreateOccurrenceScreen(appState: appState)),
      ),
      GoRoute(
        path: '/criar-aviso',
        pageBuilder: (context, state) => _smoothPage(state, CreateAnnouncementScreen(appState: appState)),
      ),
      GoRoute(
        path: '/criar-enquete',
        pageBuilder: (context, state) => _smoothPage(state, CreatePollScreen(appState: appState)),
      ),
      GoRoute(
        path: '/enquete/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '18';
          return _smoothPage(state, PollDetailScreen(pollId: id, appState: appState));
        },
      ),
      GoRoute(
        path: '/editar-perfil',
        pageBuilder: (context, state) => _smoothPage(state, EditProfileScreen(appState: appState)),
      ),
      GoRoute(
        path: '/notificacoes',
        pageBuilder: (context, state) => _smoothPage(state, NotificationsCenterScreen(appState: appState)),
      ),
      GoRoute(
        path: '/ocorrencia/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '8492';
          return _smoothPage(state, OccurrenceDetailScreen(occurrenceId: id, appState: appState));
        },
      ),
      GoRoute(
        path: '/rota/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '8492';
          return _smoothPage(state, OccurrenceRouteScreen(occurrenceId: id, appState: appState));
        },
      ),
      GoRoute(
        path: '/sucesso-envio',
        pageBuilder: (context, state) => _smoothPage(state, SubmissionSuccessScreen(appState: appState)),
      ),
    ],
  );
}

CustomTransitionPage<void> _smoothPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
