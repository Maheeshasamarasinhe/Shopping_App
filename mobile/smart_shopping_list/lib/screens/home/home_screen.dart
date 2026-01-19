import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/user_provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/providers/budget_provider.dart';
import 'package:smart_shopping_list/providers/store_provider.dart';
import 'package:smart_shopping_list/screens/lists/list_detail_screen.dart';
import 'package:smart_shopping_list/screens/lists/create_list_screen.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';
import 'package:smart_shopping_list/utils/helpers.dart';
import 'package:smart_shopping_list/widgets/stat_card.dart';
import 'package:smart_shopping_list/widgets/list_card.dart';
import 'package:smart_shopping_list/widgets/quick_action_button.dart';
import 'package:smart_shopping_list/widgets/store_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final listProvider = Provider.of<ShoppingListProvider>(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final storeProvider = Provider.of<StoreProvider>(context);

    final userName = userProvider.currentUser?.name.split(' ').first ?? 'User';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final userId = userProvider.currentUser?.id;
            if (userId != null) {
              await listProvider.loadLists(userId);
              await budgetProvider.loadBudget(userId);
              await storeProvider.loadStores();
            }
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getGreeting()},',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: Stack(
                      children: [
                        const Icon(Icons.notifications_outlined),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppTheme.errorColor,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            child: const Text(
                              '3',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                    onPressed: () {
                      // TODO: Show notifications
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primaryLight,
                      child: Text(
                        userName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Quick Stats
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.list_alt,
                            iconColor: AppTheme.primaryColor,
                            value: listProvider.activeLists.length.toString(),
                            label: 'Active Lists',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            icon: Icons.shopping_cart,
                            iconColor: AppTheme.accentColor,
                            value: _getPendingItemCount(listProvider).toString(),
                            label: 'Items to Buy',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            icon: Icons.account_balance_wallet,
                            iconColor: budgetProvider.isOverBudget
                                ? AppTheme.errorColor
                                : AppTheme.successColor,
                            value: Formatters.formatCurrency(
                              budgetProvider.remainingBudget,
                              currency: userProvider.currency,
                            ),
                            label: 'Remaining',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Recent Lists
                    _buildSectionHeader(
                      context,
                      'Recent Lists',
                      onSeeAll: () {
                        // Navigate to My Lists tab
                      },
                    ),
                    const SizedBox(height: 12),
                    if (listProvider.activeLists.isEmpty)
                      _buildEmptyListsWidget(context)
                    else
                      SizedBox(
                        height: 160,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: listProvider.activeLists.length > 5
                              ? 5
                              : listProvider.activeLists.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final list = listProvider.activeLists[index];
                            return ListCard(
                              list: list,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ListDetailScreen(listId: list.id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Quick Actions
                    _buildSectionHeader(context, 'Quick Actions'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        QuickActionButton(
                          icon: Icons.add_circle_outline,
                          label: 'New List',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const CreateListScreen(),
                              ),
                            );
                          },
                        ),
                        QuickActionButton(
                          icon: Icons.qr_code_scanner,
                          label: 'Scan',
                          onTap: () {
                            // Navigate to scanner
                          },
                        ),
                        QuickActionButton(
                          icon: Icons.mic,
                          label: 'Voice',
                          onTap: () {
                            // TODO: Voice input
                          },
                        ),
                        QuickActionButton(
                          icon: Icons.copy,
                          label: 'Templates',
                          onTap: () {
                            _showTemplatesBottomSheet(context);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Nearby Stores
                    if (storeProvider.nearbyStores.isNotEmpty) ...[
                      _buildSectionHeader(context, 'Stores Near You'),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: storeProvider.nearbyStores.length > 5
                              ? 5
                              : storeProvider.nearbyStores.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final store = storeProvider.nearbyStores[index];
                            final distance = storeProvider.getDistanceToStore(store);
                            return StoreCard(
                              store: store,
                              distance: distance != null
                                  ? storeProvider.formatDistance(distance)
                                  : null,
                              onTap: () {
                                // TODO: Navigate to store details
                              },
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 80), // Bottom padding for nav bar
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CreateListScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New List'),
      ),
    );
  }

  int _getPendingItemCount(ShoppingListProvider provider) {
    // This would need items to be loaded for each list
    return 0; // Placeholder
  }

  Widget _buildSectionHeader(BuildContext context, String title,
      {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('See All'),
          ),
      ],
    );
  }

  Widget _buildEmptyListsWidget(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              'No shopping lists yet',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Create your first list to get started',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTemplatesBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose Template',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _templateCard(
                    context,
                    'Weekly Groceries',
                    Icons.local_grocery_store,
                    Colors.green,
                  ),
                  _templateCard(
                    context,
                    'Party Supplies',
                    Icons.celebration,
                    Colors.purple,
                  ),
                  _templateCard(
                    context,
                    'Home Essentials',
                    Icons.home,
                    Colors.blue,
                  ),
                  _templateCard(
                    context,
                    'Custom List',
                    Icons.edit,
                    Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _templateCard(
      BuildContext context, String title, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CreateListScreen(templateName: title),
          ),
        );
      },
      child: Container(
        width: (MediaQuery.of(context).size.width - 64) / 2,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
