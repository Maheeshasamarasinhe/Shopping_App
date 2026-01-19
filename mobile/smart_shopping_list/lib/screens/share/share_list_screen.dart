import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/shopping_list_provider.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class ShareListScreen extends StatefulWidget {
  final String listId;
  final String listName;

  const ShareListScreen({
    super.key,
    required this.listId,
    required this.listName,
  });

  @override
  State<ShareListScreen> createState() => _ShareListScreenState();
}

class _ShareListScreenState extends State<ShareListScreen> {
  final _emailController = TextEditingController();
  String _permissionLevel = 'edit';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share List'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // List Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shopping_cart,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.listName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Share Link Section
            const Text(
              'Share Link',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'smartshop.app/list/${widget.listId.substring(0, 8)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link copied!')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Share via Apps
            const Text(
              'Share via',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _shareButton(Icons.message, 'Messages', Colors.green),
                _shareButton(Icons.email, 'Email', Colors.red),
                _shareButton(Icons.chat, 'WhatsApp', Colors.teal),
                _shareButton(Icons.share, 'More', Colors.grey),
              ],
            ),
            const SizedBox(height: 32),

            // Invite by Email
            const Text(
              'Invite by Email',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                hintText: 'friend@email.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Permission Level
            const Text(
              'Permission Level',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Can edit'),
                    subtitle: const Text('Add/remove items'),
                    value: 'edit',
                    groupValue: _permissionLevel,
                    onChanged: (value) {
                      setState(() {
                        _permissionLevel = value!;
                      });
                    },
                    activeColor: AppTheme.primaryColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('View only'),
                    subtitle: const Text('See items only'),
                    value: 'view',
                    groupValue: _permissionLevel,
                    onChanged: (value) {
                      setState(() {
                        _permissionLevel = value!;
                      });
                    },
                    activeColor: AppTheme.primaryColor,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_emailController.text.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invitation sent!')),
                    );
                    _emailController.clear();
                  }
                },
                icon: const Icon(Icons.send),
                label: const Text('Send Invite'),
              ),
            ),
            const SizedBox(height: 32),

            // Current Collaborators
            const Text(
              'Who has access',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _collaboratorTile(
              name: 'You',
              email: 'Owner',
              isOwner: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareButton(IconData icon, String label, Color color) {
    return InkWell(
      onTap: () {
        // TODO: Share functionality
      },
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _collaboratorTile({
    required String name,
    required String email,
    bool isOwner = false,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryLight,
          child: Text(
            name[0].toUpperCase(),
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(name),
        subtitle: Text(email),
        trailing: isOwner
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Owner',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 12,
                  ),
                ),
              )
            : IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                color: AppTheme.errorColor,
                onPressed: () {
                  // Remove collaborator
                },
              ),
      ),
    );
  }
}
