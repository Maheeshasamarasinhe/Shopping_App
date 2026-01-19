import 'package:flutter/material.dart';
import 'package:smart_shopping_list/models/shopping_list.dart';
import 'package:smart_shopping_list/models/shopping_item.dart';
import 'package:smart_shopping_list/models/category.dart';
import 'package:smart_shopping_list/services/database_helper.dart';
import 'package:uuid/uuid.dart';

class ShoppingListProvider extends ChangeNotifier {
  List<ShoppingList> _lists = [];
  List<ShoppingItem> _currentItems = [];
  List<Category> _categories = [];
  ShoppingList? _currentList;
  bool _isLoading = false;
  String? _error;

  List<ShoppingList> get lists => _lists;
  List<ShoppingItem> get currentItems => _currentItems;
  List<Category> get categories => _categories;
  ShoppingList? get currentList => _currentList;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<ShoppingList> get activeLists =>
      _lists.where((l) => l.status == ListStatus.active).toList();

  List<ShoppingList> get completedLists =>
      _lists.where((l) => l.status == ListStatus.completed).toList();

  int get totalPendingItems {
    int count = 0;
    for (var list in activeLists) {
      // This would need to be calculated from items
    }
    return count;
  }

  Future<void> loadCategories() async {
    _categories = await DatabaseHelper.instance.getCategories();
    notifyListeners();
  }

  Future<void> loadLists(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _lists = await DatabaseHelper.instance.getShoppingLists(userId);
      await loadCategories();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load lists: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadListItems(String listId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentItems = await DatabaseHelper.instance.getShoppingItems(listId);
      _currentList = _lists.firstWhere((l) => l.id == listId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load items: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ShoppingList?> createList({
    required String name,
    required String ownerId,
    String? description,
    String? color,
    String? icon,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final list = ShoppingList(
        id: const Uuid().v4(),
        name: name,
        description: description,
        ownerId: ownerId,
        createdAt: now,
        updatedAt: now,
        status: ListStatus.active,
        color: color,
        icon: icon,
      );

      await DatabaseHelper.instance.insertShoppingList(list);
      _lists.insert(0, list);
      _isLoading = false;
      notifyListeners();
      return list;
    } catch (e) {
      _error = 'Failed to create list: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> updateList(ShoppingList list) async {
    try {
      final updatedList = list.copyWith(updatedAt: DateTime.now());
      await DatabaseHelper.instance.updateShoppingList(updatedList);
      
      final index = _lists.indexWhere((l) => l.id == list.id);
      if (index != -1) {
        _lists[index] = updatedList;
      }
      if (_currentList?.id == list.id) {
        _currentList = updatedList;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update list: $e';
      notifyListeners();
    }
  }

  Future<void> deleteList(String listId) async {
    try {
      await DatabaseHelper.instance.deleteShoppingList(listId);
      _lists.removeWhere((l) => l.id == listId);
      if (_currentList?.id == listId) {
        _currentList = null;
        _currentItems = [];
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete list: $e';
      notifyListeners();
    }
  }

  Future<ShoppingItem?> addItem({
    required String listId,
    required String name,
    int quantity = 1,
    String? unit,
    double? estimatedPrice,
    String? notes,
    Priority priority = Priority.medium,
    String? categoryId,
    String? barcode,
    String? imageUrl,
    String? addedBy,
  }) async {
    try {
      final now = DateTime.now();
      final item = ShoppingItem(
        id: const Uuid().v4(),
        listId: listId,
        name: name,
        quantity: quantity,
        unit: unit,
        estimatedPrice: estimatedPrice,
        notes: notes,
        priority: priority,
        categoryId: categoryId,
        barcode: barcode,
        imageUrl: imageUrl,
        addedBy: addedBy,
        createdAt: now,
        updatedAt: now,
      );

      await DatabaseHelper.instance.insertShoppingItem(item);
      
      if (_currentList?.id == listId) {
        _currentItems.insert(0, item);
      }
      
      // Update list's updated_at
      final list = _lists.firstWhere((l) => l.id == listId);
      await updateList(list);
      
      notifyListeners();
      return item;
    } catch (e) {
      _error = 'Failed to add item: $e';
      notifyListeners();
      return null;
    }
  }

  Future<void> updateItem(ShoppingItem item) async {
    try {
      final updatedItem = item.copyWith(updatedAt: DateTime.now());
      await DatabaseHelper.instance.updateShoppingItem(updatedItem);
      
      final index = _currentItems.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        _currentItems[index] = updatedItem;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update item: $e';
      notifyListeners();
    }
  }

  Future<void> toggleItemCompletion(String itemId) async {
    try {
      final index = _currentItems.indexWhere((i) => i.id == itemId);
      if (index != -1) {
        final item = _currentItems[index];
        final updatedItem = item.copyWith(
          isCompleted: !item.isCompleted,
          updatedAt: DateTime.now(),
        );
        await DatabaseHelper.instance.updateShoppingItem(updatedItem);
        _currentItems[index] = updatedItem;
        
        // Sort: completed items at bottom
        _currentItems.sort((a, b) {
          if (a.isCompleted && !b.isCompleted) return 1;
          if (!a.isCompleted && b.isCompleted) return -1;
          return b.createdAt.compareTo(a.createdAt);
        });
        
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to toggle item: $e';
      notifyListeners();
    }
  }

  Future<void> deleteItem(String itemId) async {
    try {
      await DatabaseHelper.instance.deleteShoppingItem(itemId);
      _currentItems.removeWhere((i) => i.id == itemId);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete item: $e';
      notifyListeners();
    }
  }

  Future<void> markListComplete(String listId) async {
    try {
      final list = _lists.firstWhere((l) => l.id == listId);
      await updateList(list.copyWith(status: ListStatus.completed));
    } catch (e) {
      _error = 'Failed to complete list: $e';
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> getListStatistics(String listId) async {
    return await DatabaseHelper.instance.getListStatistics(listId);
  }

  double get currentListEstimatedTotal {
    return _currentItems.fold(0, (sum, item) => sum + item.subtotal);
  }

  int get currentListCompletedCount {
    return _currentItems.where((i) => i.isCompleted).length;
  }

  double get completionPercentage {
    if (_currentItems.isEmpty) return 0;
    return (currentListCompletedCount / _currentItems.length) * 100;
  }

  List<ShoppingItem> getItemsByCategory(String? categoryId) {
    if (categoryId == null) {
      return _currentItems.where((i) => i.categoryId == null).toList();
    }
    return _currentItems.where((i) => i.categoryId == categoryId).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearCurrentList() {
    _currentList = null;
    _currentItems = [];
    notifyListeners();
  }
}
