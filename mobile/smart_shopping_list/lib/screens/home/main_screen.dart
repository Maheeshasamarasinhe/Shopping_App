import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/user_provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/providers/budget_provider.dart';
import 'package:smart_shopping_list/providers/store_provider.dart';
import 'package:smart_shopping_list/screens/home/home_screen.dart';
import 'package:smart_shopping_list/screens/lists/my_lists_screen.dart';
import 'package:smart_shopping_list/screens/scanner/barcode_scanner_screen.dart';
import 'package:smart_shopping_list/screens/budget/budget_screen.dart';
import 'package:smart_shopping_list/screens/profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const MyListsScreen(),
    const BarcodeScannerScreen(),
    const BudgetScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final userId = userProvider.currentUser?.id;

    if (userId != null) {
      final listProvider =
          Provider.of<ShoppingListProvider>(context, listen: false);
      final budgetProvider =
          Provider.of<BudgetProvider>(context, listen: false);
      final storeProvider = Provider.of<StoreProvider>(context, listen: false);

      await Future.wait([
        listProvider.loadLists(userId),
        budgetProvider.loadBudget(userId),
        storeProvider.loadStores(),
      ]);

      // Start location monitoring
      final itemCount = listProvider.activeLists.length;
      storeProvider.startLocationMonitoring(itemCount);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            // Scanner tab - show as modal
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const BarcodeScannerScreen(),
                fullscreenDialog: true,
              ),
            );
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'My Lists',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_outlined),
            activeIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Budget',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
