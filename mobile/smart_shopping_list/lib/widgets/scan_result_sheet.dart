import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class ScanResultSheet extends StatefulWidget {
  final String barcode;
  final String? listId;
  final VoidCallback? onDismiss;

  const ScanResultSheet({
    super.key,
    required this.barcode,
    this.listId,
    this.onDismiss,
  });

  @override
  State<ScanResultSheet> createState() => _ScanResultSheetState();
}

class _ScanResultSheetState extends State<ScanResultSheet> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  int _quantity = 1;
  String? _selectedListId;
  bool _isLoading = true;
  bool _productFound = false;

  @override
  void initState() {
    super.initState();
    _selectedListId = widget.listId;
    _lookupBarcode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    widget.onDismiss?.call();
    super.dispose();
  }

  Future<void> _lookupBarcode() async {
    // Simulate barcode lookup
    await Future.delayed(const Duration(seconds: 1));
    
    // In a real app, you would call a barcode API here
    // For now, just show manual entry
    setState(() {
      _isLoading = false;
      _productFound = false;
    });
  }

  Future<void> _addToList() async {
    if (_selectedListId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a list')),
      );
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter product name')),
      );
      return;
    }

    final listProvider = Provider.of<ShoppingListProvider>(context, listen: false);
    final price = double.tryParse(_priceController.text);

    await listProvider.addItem(
      listId: _selectedListId!,
      name: _nameController.text.trim(),
      quantity: _quantity,
      estimatedPrice: price,
      barcode: widget.barcode,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item added to list')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final listProvider = Provider.of<ShoppingListProvider>(context);
    final activeLists = listProvider.activeLists;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Looking up product...'),
                  ],
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _productFound ? 'Product Found' : 'Manual Entry',
                          style: const TextStyle(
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
                    const SizedBox(height: 8),

                    // Barcode Info
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.qr_code, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            'Barcode: ${widget.barcode}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (!_productFound) ...[
                      // Product not found message
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.warningColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.warningColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppTheme.warningColor,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Product not found in database. Please enter details manually.',
                                style: TextStyle(color: AppTheme.warningColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Product Name
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                        hintText: 'Enter product name',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Select List
                    DropdownButtonFormField<String>(
                      value: _selectedListId,
                      decoration: const InputDecoration(
                        labelText: 'Add to List',
                        prefixIcon: Icon(Icons.list_alt),
                      ),
                      items: activeLists.map((list) {
                        return DropdownMenuItem(
                          value: list.id,
                          child: Text(list.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedListId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Quantity and Price
                    Row(
                      children: [
                        // Quantity
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Quantity'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: _quantity > 1
                                        ? () => setState(() => _quantity--)
                                        : null,
                                    icon: const Icon(Icons.remove_circle_outline),
                                    color: AppTheme.primaryColor,
                                  ),
                                  Text(
                                    '$_quantity',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => setState(() => _quantity++),
                                    icon: const Icon(Icons.add_circle_outline),
                                    color: AppTheme.primaryColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Price
                        Expanded(
                          child: TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price (optional)',
                              prefixText: '\$ ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              // Will allow scanning another item
                            },
                            child: const Text('Scan Another'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _addToList,
                            child: const Text('Add to List'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
