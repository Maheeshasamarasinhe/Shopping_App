import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/models/shopping_list.dart';
import 'package:smart_shopping_list/providers/user_provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/screens/lists/list_detail_screen.dart';
import 'package:smart_shopping_list/screens/lists/create_list_screen.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';
import 'package:smart_shopping_list/utils/helpers.dart';

class MyListsScreen extends StatefulWidget {
  const MyListsScreen({super.key});

  @override
  State<MyListsScreen> createState() => _MyListsScreenState();
}

class _MyListsScreenState extends State<MyListsScreen> {
  String _selectedFilter = 'All';
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShoppingList> _filterLists(List<ShoppingList> lists) {
    var filtered = lists;

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      filtered = filtered
          .where((list) => list.name
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    }

    // Apply status filter
    switch (_selectedFilter) {
      case 'Active':
        filtered =
            filtered.where((l) => l.status == ListStatus.active).toList();
        break;
      case 'Completed':
        filtered =
            filtered.where((l) => l.status == ListStatus.completed).toList();
        break;
      case 'Shared':
        filtered = filtered.where((l) => l.collaboratorIds.isNotEmpty).toList();
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final listProvider = Provider.of<ShoppingListProvider>(context);
    final filteredLists = _filterLists(listProvider.lists);

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search lists...',
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : const Text('My Lists'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterChip('All'),
                _filterChip('Active'),
                _filterChip('Shared'),
                _filterChip('Completed'),
              ],
            ),
          ),
          const Divider(height: 1),

          // Lists
          Expanded(
            child: listProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredLists.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          final userId = Provider.of<UserProvider>(context,
                                  listen: false)
                              .currentUser
                              ?.id;
                          if (userId != null) {
                            await listProvider.loadLists(userId);
                          }
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredLists.length,
                          itemBuilder: (context, index) {
                            final list = filteredLists[index];
                            return _buildListTile(context, list, listProvider);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CreateListScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = label;
          });
        },
        selectedColor: AppTheme.primaryLight,
        checkmarkColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildListTile(
      BuildContext context, ShoppingList list, ShoppingListProvider provider) {
    return Dismissible(
      key: Key(list.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.errorColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete List'),
            content: Text('Are you sure you want to delete "${list.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        provider.deleteList(list.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${list.name} deleted')),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ListDetailScreen(listId: list.id),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // List Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getListColor(list).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getListIcon(list),
                    color: _getListColor(list),
                  ),
                ),
                const SizedBox(width: 16),

                // List Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              list.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (list.collaboratorIds.isNotEmpty)
                            const Icon(
                              Icons.group,
                              size: 16,
                              color: Colors.grey,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Updated ${Formatters.formatRelativeDate(list.updatedAt)}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Progress indicator placeholder
                      LinearProgressIndicator(
                        value: 0.5, // Placeholder
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getListColor(list),
                        ),
                      ),
                    ],
                  ),
                ),

                // More Options
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => _showListOptions(context, list, provider),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getListColor(ShoppingList list) {
    if (list.color != null) {
      return Color(int.parse(list.color!.replaceFirst('#', '0xFF')));
    }
    return AppTheme.primaryColor;
  }

  IconData _getListIcon(ShoppingList list) {
    switch (list.status) {
      case ListStatus.completed:
        return Icons.check_circle;
      case ListStatus.template:
        return Icons.copy;
      default:
        return Icons.shopping_cart;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Lists Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first shopping list to get started',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CreateListScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Create List'),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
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
                'Sort & Filter',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.sort),
                title: const Text('Sort by'),
                trailing: DropdownButton<String>(
                  value: 'Date',
                  items: ['Date', 'Name', 'Items'].map((e) {
                    return DropdownMenuItem(value: e, child: Text(e));
                  }).toList(),
                  onChanged: (value) {},
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showListOptions(
      BuildContext context, ShoppingList list, ShoppingListProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit List'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Edit list
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Share List'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Share list
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Duplicate List'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Duplicate list
                },
              ),
              if (list.status == ListStatus.active)
                ListTile(
                  leading: const Icon(Icons.check_circle),
                  title: const Text('Mark as Complete'),
                  onTap: () {
                    Navigator.pop(context);
                    provider.markListComplete(list.id);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.errorColor),
                title: const Text('Delete List',
                    style: TextStyle(color: AppTheme.errorColor)),
                onTap: () {
                  Navigator.pop(context);
                  provider.deleteList(list.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
