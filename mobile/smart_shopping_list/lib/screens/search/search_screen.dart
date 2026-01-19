import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  List<String> _recentSearches = ['Milk', 'Bread', 'Eggs', 'Cheese'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listProvider = Provider.of<ShoppingListProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: 'Search items, lists...',
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
          onChanged: (_) => setState(() {}),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic),
            onPressed: () {
              // TODO: Voice search
            },
          ),
        ],
      ),
      body: _searchController.text.isEmpty
          ? _buildSuggestions()
          : _buildSearchResults(listProvider),
    );
  }

  Widget _buildSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Searches
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _recentSearches.clear();
                    });
                  },
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches.map((search) {
                return ActionChip(
                  label: Text(search),
                  avatar: const Icon(Icons.history, size: 18),
                  onPressed: () {
                    _searchController.text = search;
                    setState(() {});
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Popular Items
          const Text(
            'Popular Items',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Milk',
              'Bread',
              'Eggs',
              'Butter',
              'Cheese',
              'Chicken',
              'Rice',
              'Pasta',
            ].map((item) {
              return ActionChip(
                label: Text(item),
                avatar: const Icon(Icons.trending_up, size: 18),
                onPressed: () {
                  _searchController.text = item;
                  setState(() {});
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Categories
          const Text(
            'Browse by Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _categoryButton(Icons.local_grocery_store, 'Groceries', Colors.green),
              _categoryButton(Icons.home, 'Household', Colors.blue),
              _categoryButton(Icons.person, 'Personal', Colors.purple),
              _categoryButton(Icons.pets, 'Pet Care', Colors.orange),
              _categoryButton(Icons.local_pharmacy, 'Health', Colors.red),
              _categoryButton(Icons.baby_changing_station, 'Baby', Colors.pink),
              _categoryButton(Icons.devices, 'Electronics', Colors.indigo),
              _categoryButton(Icons.more_horiz, 'Others', Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _categoryButton(IconData icon, String label, Color color) {
    return InkWell(
      onTap: () {
        // TODO: Filter by category
      },
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(ShoppingListProvider listProvider) {
    final query = _searchController.text.toLowerCase();
    
    // Search through items in all lists
    final matchingItems = listProvider.currentItems
        .where((item) => item.name.toLowerCase().contains(query))
        .toList();

    // Search through lists
    final matchingLists = listProvider.lists
        .where((list) => list.name.toLowerCase().contains(query))
        .toList();

    if (matchingItems.isEmpty && matchingLists.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Results count
        Text(
          '${matchingItems.length + matchingLists.length} results',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),

        // Matching Lists
        if (matchingLists.isNotEmpty) ...[
          const Text(
            'Lists',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...matchingLists.map((list) => Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  title: Text(list.name),
                  subtitle: Text('${list.collaboratorIds.length} items'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Navigate to list
                  },
                ),
              )),
          const SizedBox(height: 16),
        ],

        // Matching Items
        if (matchingItems.isNotEmpty) ...[
          const Text(
            'Items',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...matchingItems.map((item) => Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.grey,
                    ),
                  ),
                  title: Text(item.name),
                  subtitle: Text('Qty: ${item.quantity}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppTheme.primaryColor,
                    onPressed: () {
                      // Add to list
                    },
                  ),
                ),
              )),
        ],
      ],
    );
  }
}
