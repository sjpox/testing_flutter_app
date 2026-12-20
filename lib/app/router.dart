import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/app/routes.dart';
import 'package:inventory_app/features/categories/presentation/screens/category_list_screen.dart';
import 'package:inventory_app/features/inventory/presentation/screens/item_detail_screen.dart';
import 'package:inventory_app/features/inventory/presentation/screens/item_form_screen.dart';
import 'package:inventory_app/features/inventory/presentation/screens/item_list_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.items,
    routes: [
      GoRoute(
        path: AppRoutes.items,
        builder: (_, _) => const ItemListScreen(),
        routes: [
          // `items/new` must come before `items/:id` so it is matched first.
          GoRoute(path: 'items/new', builder: (_, _) => const ItemFormScreen()),
          GoRoute(
            path: 'items/:id',
            builder: (_, state) =>
                ItemDetailScreen(itemId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, state) =>
                    ItemFormScreen(itemId: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: 'categories',
            builder: (_, _) => const CategoryListScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
