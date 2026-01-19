import 'package:flutter/material.dart';
import 'package:smart_shopping_list/models/store.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class StoreCard extends StatelessWidget {
  final Store store;
  final String? distance;
  final VoidCallback onTap;

  const StoreCard({
    super.key,
    required this.store,
    this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.store,
                    color: AppTheme.primaryColor,
                    size: 18,
                  ),
                ),
                const Spacer(),
                if (store.isFavorite)
                  const Icon(
                    Icons.favorite,
                    size: 16,
                    color: AppTheme.errorColor,
                  ),
              ],
            ),
            const Spacer(),
            Text(
              store.name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (distance != null)
              Text(
                distance!,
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
}
