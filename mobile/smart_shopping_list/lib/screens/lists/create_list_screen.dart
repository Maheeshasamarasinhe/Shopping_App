import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/user_provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/screens/lists/list_detail_screen.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class CreateListScreen extends StatefulWidget {
  final String? templateName;

  const CreateListScreen({super.key, this.templateName});

  @override
  State<CreateListScreen> createState() => _CreateListScreenState();
}

class _CreateListScreenState extends State<CreateListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedColor = '#4CAF50';

  final List<Map<String, dynamic>> _colors = [
    {'name': 'Green', 'value': '#4CAF50'},
    {'name': 'Blue', 'value': '#2196F3'},
    {'name': 'Purple', 'value': '#9C27B0'},
    {'name': 'Orange', 'value': '#FF9800'},
    {'name': 'Red', 'value': '#F44336'},
    {'name': 'Teal', 'value': '#009688'},
    {'name': 'Pink', 'value': '#E91E63'},
    {'name': 'Indigo', 'value': '#3F51B5'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.templateName != null) {
      _nameController.text = widget.templateName!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createList() async {
    if (_formKey.currentState!.validate()) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final listProvider =
          Provider.of<ShoppingListProvider>(context, listen: false);

      final userId = userProvider.currentUser?.id;
      if (userId == null) return;

      final list = await listProvider.createList(
        name: _nameController.text.trim(),
        ownerId: userId,
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        color: _selectedColor,
      );

      if (list != null && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ListDetailScreen(listId: list.id),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create List'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // List Preview
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Color(int.parse(_selectedColor.replaceFirst('#', '0xFF')))
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Color(int.parse(_selectedColor.replaceFirst('#', '0xFF')))
                      .withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Color(
                          int.parse(_selectedColor.replaceFirst('#', '0xFF'))),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.shopping_cart,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _nameController.text.isEmpty
                        ? 'New List'
                        : _nameController.text,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // List Name
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a list name';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'List Name',
                hintText: 'e.g., Weekly Groceries',
                prefixIcon: Icon(Icons.edit),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Add a description for your list',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            // Color Selection
            const Text(
              'Choose Color',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _colors.map((color) {
                final isSelected = _selectedColor == color['value'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = color['value'];
                    });
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Color(
                          int.parse(color['value'].replaceFirst('#', '0xFF'))),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Color(int.parse(
                                        color['value'].replaceFirst('#', '0xFF')))
                                    .withOpacity(0.4),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Quick Add Templates
            const Text(
              'Quick Add Items',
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
                _suggestionChip('Milk'),
                _suggestionChip('Bread'),
                _suggestionChip('Eggs'),
                _suggestionChip('Butter'),
                _suggestionChip('Cheese'),
                _suggestionChip('Fruits'),
                _suggestionChip('Vegetables'),
                _suggestionChip('Chicken'),
              ],
            ),
            const SizedBox(height: 32),

            // Create Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _createList,
                child: const Text('Create List'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _suggestionChip(String label) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        // Items will be added after list creation
      },
      avatar: const Icon(Icons.add, size: 16),
    );
  }
}
