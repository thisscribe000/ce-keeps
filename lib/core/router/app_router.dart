import 'package:go_router/go_router.dart';
import 'package:ce_keeps/screens/dashboard/dashboard_screen.dart';
import 'package:ce_keeps/screens/inventory/inventory_screen.dart';
import 'package:ce_keeps/screens/inventory/add_item_screen.dart';
import 'package:ce_keeps/screens/inventory/item_detail_screen.dart';
import 'package:ce_keeps/screens/shows/shows_screen.dart';
import 'package:ce_keeps/screens/shows/show_detail_screen.dart';
import 'package:ce_keeps/screens/shows/show_builder_screen.dart';
import 'package:ce_keeps/screens/tips/tips_screen.dart';
import 'package:ce_keeps/screens/upload_inventory_screen.dart';
import 'package:ce_keeps/screens/budget_prep_screen.dart';

final routerProvider = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
    GoRoute(path: '/inventory', builder: (_, _) => const InventoryScreen()),
    GoRoute(path: '/inventory/add', builder: (_, _) => const AddItemScreen()),
    GoRoute(path: '/inventory/:id', builder: (_, state) => ItemDetailScreen(itemId: state.pathParameters['id']!)),
    GoRoute(path: '/inventory/upload', builder: (_, _) => const UploadInventoryScreen()),
    GoRoute(path: '/shows', builder: (_, _) => const ShowsScreen()),
    GoRoute(path: '/shows/add', builder: (_, _) => const ShowBuilderScreen()),
    GoRoute(path: '/shows/builder', builder: (_, _) => const ShowBuilderScreen()),
    GoRoute(path: '/shows/:id', builder: (_, state) => ShowDetailScreen(showId: state.pathParameters['id']!)),
    GoRoute(path: '/tips', builder: (_, _) => const TipsScreen()),
    GoRoute(path: '/budget', builder: (_, _) => const BudgetPrepScreen()),
    GoRoute(path: '/upload', builder: (_, _) => const UploadInventoryScreen()),
  ],
);
