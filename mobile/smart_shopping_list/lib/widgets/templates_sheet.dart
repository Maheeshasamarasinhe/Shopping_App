import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/providers/user_provider.dart';
import 'package:smart_shopping_list/screens/lists/list_detail_screen.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class TemplatesSheet extends StatelessWidget {
  const TemplatesSheet({super.key});

  static final List<Map<String, dynamic>> _templates = [
    {
      'name': 'Weekly Groceries',
      'icon': Icons.local_grocery_store,
      'color': Colors.green,
      'items': ['Milk', 'Bread', 'Eggs', 'Butter', 'Cheese', 'Fruits', 'Vegetables'],
    },
    {
      'name': 'Party Supplies',
      'icon': Icons.celebration,
      'color': Colors.purple,
      'items': ['Drinks', 'Snacks', 'Plates', 'Cups', 'Napkins', 'Decorations'],
    },
    {
      'name': 'Home Essentials',
      'icon': Icons.home,
      'color': Colors.blue,
      'items': ['Toilet Paper', 'Paper Towels', 'Dish Soap', 'Laundry Detergent', 'Trash Bags'],
    },
    {
      'name': 'Back to School',
      'icon': Icons.school,
      'color': Colors.orange,
      'items': ['Notebooks', 'Pens', 'Pencils', 'Folders', 'Backpack', 'Calculator'],
    },
    {
      'name': 'Baby Essentials',
      'icon': Icons.child_care,
      'color': Colors.pink,
      'items': ['Diapers', 'Baby Food', 'Formula', 'Wipes', 'Baby Lotion'],
    },
    {
      'name': 'Healthy Eating',
      'icon': Icons.fitness_center,
      'color': Colors.teal,
      'items': ['Salad Greens', 'Quinoa', 'Chicken Breast', 'Greek Yogurt', 'Almonds', 'Berries'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Choose a Template',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Start with a pre-made list template',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),
              itemCount: _templates.length,
              itemBuilder: (context, index) {
                final template = _templates[index];
                return _templateCard(
                  context,
                  name: template['name'],
                  icon: template['icon'],
                  color: template['color'],
                  items: template['items'],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Navigate to create custom list
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Custom List'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _templateCard(
    BuildContext context, {
    required String name,
    required IconData icon,
    required Color color,
    required List<String> items,
  }) {
    return InkWell(
      onTap: () => _createFromTemplate(context, name, items),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${items.length} items',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createFromTemplate(
    BuildContext context,
    String name,
    List<String> items,
  ) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final listProvider = Provider.of<ShoppingListProvider>(context, listen: false);
    
    final userId = userProvider.currentUser?.id;
    if (userId == null) return;

    // Create the list
    final newList = await listProvider.createList(
      name: name,
      ownerId: userId,
    );
    if (newList == null) return;
    final listId = newList.id;

    // Add items to the list
    for (final itemName in items) {
      await listProvider.addItem(
        listId: listId,
        name: itemName,
        quantity: 1,
      );
    }

    if (context.mounted) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ListDetailScreen(listId: listId),
        ),
      );
    }
  }
}
