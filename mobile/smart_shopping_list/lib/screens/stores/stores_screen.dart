import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/models/store.dart';
import 'package:smart_shopping_list/providers/store_provider.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  @override
  Widget build(BuildContext context) {
    final storeProvider = Provider.of<StoreProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Stores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortOptions(context),
          ),
        ],
      ),
      body: storeProvider.stores.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: storeProvider.stores.length,
              itemBuilder: (context, index) {
                final store = storeProvider.stores[index];
                return _buildStoreCard(store, storeProvider);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStoreSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Store'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.store_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No stores added yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your favorite stores to get\nlocation-based reminders',
            style: TextStyle(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStoreCard(Store store, StoreProvider provider) {
    final distanceMeters = provider.getDistanceToStore(store);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: store.isFavorite
                ? AppTheme.warningColor.withOpacity(0.1)
                : AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.store,
            color: store.isFavorite ? AppTheme.warningColor : AppTheme.primaryColor,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                store.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (store.isFavorite)
              const Icon(
                Icons.star,
                color: AppTheme.warningColor,
                size: 18,
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (store.address != null)
              Text(
                store.address!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            if (distanceMeters != null)
              Text(
                provider.formatDistance(distanceMeters),
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleStoreAction(value, store, provider),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: store.isFavorite ? 'unfavorite' : 'favorite',
              child: Row(
                children: [
                  Icon(
                    store.isFavorite ? Icons.star_border : Icons.star,
                    color: AppTheme.warningColor,
                  ),
                  const SizedBox(width: 8),
                  Text(store.isFavorite ? 'Remove from favorites' : 'Add to favorites'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: AppTheme.errorColor),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _showStoreDetails(context, store),
      ),
    );
  }

  void _handleStoreAction(String action, Store store, StoreProvider provider) {
    switch (action) {
      case 'favorite':
      case 'unfavorite':
        provider.toggleFavorite(store.id);
        break;
      case 'edit':
        _showAddStoreSheet(context, editStore: store);
        break;
      case 'delete':
        _confirmDeleteStore(store, provider);
        break;
    }
  }

  void _confirmDeleteStore(Store store, StoreProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Store'),
        content: Text('Are you sure you want to delete "${store.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteStore(store.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showStoreDetails(BuildContext context, Store store) {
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
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.store,
                      color: AppTheme.primaryColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (store.address != null)
                          Text(
                            store.address!,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                      ],
                    ),
                  ),
                  if (store.isFavorite)
                    const Icon(
                      Icons.star,
                      color: AppTheme.warningColor,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              _detailRow(Icons.location_on, 'Location',
                  '${store.latitude.toStringAsFixed(4)}, ${store.longitude.toStringAsFixed(4)}'),
              _detailRow(Icons.radar, 'Notification Radius', '${store.radiusMeters?.round() ?? 0}m'),
              if (store.phone != null)
                _detailRow(Icons.phone, 'Phone', store.phone!),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Open in maps
                      },
                      icon: const Icon(Icons.directions),
                      label: const Text('Directions'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        // Navigate to create list for this store
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Shop Here'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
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
              const Text(
                'Sort By',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha),
                title: const Text('Name'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort by name
                },
              ),
              ListTile(
                leading: const Icon(Icons.near_me),
                title: const Text('Distance'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort by distance
                },
              ),
              ListTile(
                leading: const Icon(Icons.star),
                title: const Text('Favorites First'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort favorites first
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddStoreSheet(BuildContext context, {Store? editStore}) {
    final nameController = TextEditingController(text: editStore?.name ?? '');
    final addressController = TextEditingController(text: editStore?.address ?? '');
    final phoneController = TextEditingController(text: editStore?.phone ?? '');
    double radiusMeters = editStore?.radiusMeters ?? 500;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editStore != null ? 'Edit Store' : 'Add New Store',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Store Name',
                        prefixIcon: Icon(Icons.store),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: addressController,
                      decoration: const InputDecoration(
                        labelText: 'Address (optional)',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone (optional)',
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.radar, color: Colors.grey),
                        const SizedBox(width: 12),
                        const Text('Notification Radius:'),
                        const Spacer(),
                        Text(
                          '${radiusMeters.round()}m',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Slider(
                      value: radiusMeters,
                      min: 100,
                      max: 1000,
                      divisions: 9,
                      label: '${radiusMeters.round()}m',
                      onChanged: (value) {
                        setSheetState(() {
                          radiusMeters = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              // Use current location
                            },
                            child: const Text('Use Current Location'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameController.text.isNotEmpty) {
                            final provider = Provider.of<StoreProvider>(
                              context,
                              listen: false,
                            );
                            
                            if (editStore != null) {
                              provider.updateStore(
                                editStore.copyWith(
                                  name: nameController.text,
                                  address: addressController.text.isNotEmpty
                                      ? addressController.text
                                      : null,
                                  phone: phoneController.text.isNotEmpty
                                      ? phoneController.text
                                      : null,
                                  radiusMeters: radiusMeters,
                                ),
                              );
                            } else {
                              provider.addStore(
                                name: nameController.text,
                                address: addressController.text.isNotEmpty
                                    ? addressController.text
                                    : null,
                                latitude: 0, // Will be updated with current location
                                longitude: 0,
                                phone: phoneController.text.isNotEmpty
                                    ? phoneController.text
                                    : null,
                                radiusMeters: radiusMeters,
                              );
                            }
                            Navigator.pop(context);
                          }
                        },
                        child: Text(editStore != null ? 'Save Changes' : 'Add Store'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
