import 'package:flutter/material.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick Help Section
          const Text(
            'Quick Help',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildHelpCard(
            icon: Icons.list_alt,
            title: 'Creating Lists',
            description: 'Learn how to create and manage shopping lists',
            onTap: () => _showHelpDialog(
              context,
              'Creating Lists',
              '''
1. Tap the "+" button on the home screen or lists page
2. Enter a name for your list
3. Choose a color (optional)
4. Tap "Create List"

You can also use templates for quick list creation!
              ''',
            ),
          ),
          _buildHelpCard(
            icon: Icons.qr_code_scanner,
            title: 'Scanning Barcodes',
            description: 'Add items by scanning product barcodes',
            onTap: () => _showHelpDialog(
              context,
              'Scanning Barcodes',
              '''
1. Tap the Scan tab in the bottom navigation
2. Point your camera at a product barcode
3. The app will automatically detect and scan it
4. Add the scanned item to your list

Tip: Make sure the barcode is well-lit and clearly visible!
              ''',
            ),
          ),
          _buildHelpCard(
            icon: Icons.people,
            title: 'Sharing Lists',
            description: 'Share lists with family and friends',
            onTap: () => _showHelpDialog(
              context,
              'Sharing Lists',
              '''
1. Open the list you want to share
2. Tap the share icon in the app bar
3. Choose how to share (link, message, etc.)
4. Set permissions for collaborators

Collaborators can view and check off items in real-time!
              ''',
            ),
          ),
          _buildHelpCard(
            icon: Icons.location_on,
            title: 'Location Reminders',
            description: 'Get notified when near your favorite stores',
            onTap: () => _showHelpDialog(
              context,
              'Location Reminders',
              '''
1. Add your favorite stores in the Stores section
2. Make sure location permissions are enabled
3. When you're near a store with items on your list, you'll get a notification

Tip: Adjust the notification radius in store settings!
              ''',
            ),
          ),
          _buildHelpCard(
            icon: Icons.account_balance_wallet,
            title: 'Budget Tracking',
            description: 'Track your shopping expenses',
            onTap: () => _showHelpDialog(
              context,
              'Budget Tracking',
              '''
1. Set your monthly budget in the Budget tab
2. Add prices to items when shopping
3. View spending trends and category breakdowns
4. Get alerts when approaching your budget limit

Track your expenses to stay within budget!
              ''',
            ),
          ),
          const SizedBox(height: 24),

          // FAQ Section
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildFaqTile(
            context,
            'How do I delete a list?',
            'Open the list, tap the menu icon (three dots), and select "Delete List".',
          ),
          _buildFaqTile(
            context,
            'Can I use the app offline?',
            'Yes! Your lists are stored locally and will sync when you\'re back online.',
          ),
          _buildFaqTile(
            context,
            'How do I change my budget?',
            'Go to the Budget tab, tap the settings icon, and adjust your monthly budget.',
          ),
          _buildFaqTile(
            context,
            'How do I remove a collaborator?',
            'Open the list, tap Share, and remove the collaborator from the access list.',
          ),
          const SizedBox(height: 24),

          // Contact Support
          const Text(
            'Contact Us',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email Support'),
                  subtitle: const Text('support@smartshoppinglist.com'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Open email
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.chat_outlined),
                  title: const Text('Live Chat'),
                  subtitle: const Text('Chat with our support team'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Open live chat
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.feedback_outlined),
                  title: const Text('Send Feedback'),
                  subtitle: const Text('Help us improve the app'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showFeedbackDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHelpCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _buildFaqTile(BuildContext context, String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('We\'d love to hear from you! Share your thoughts, suggestions, or report issues.'),
            const SizedBox(height: 16),
            TextField(
              controller: feedbackController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Write your feedback here...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your feedback!')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}
