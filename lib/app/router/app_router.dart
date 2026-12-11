import 'package:go_router/go_router.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';

/// Application router using go_router. Notice 101 is a single-screen board.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'notices',
      builder: (_, _) => const NoticesScreen(),
    ),
  ],
);
