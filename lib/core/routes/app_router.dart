
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../../features/worker/presentation/screens/worker_list_screen.dart';
import '../../../features/worker/presentation/screens/add_worker_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/workers',
        builder: (context, state) => const WorkerListScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const AddWorkerScreen(),
          ),
        ],
      ),
    ],
  );
});
