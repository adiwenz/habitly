import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import '../viewmodels/subscription_provider.dart';

/// Customer Center screen using RevenueCat's CustomerCenterView
/// Allows users to manage their subscriptions
class CustomerCenterScreen extends StatelessWidget {
  const CustomerCenterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Subscription'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: CustomerCenterView(
        onDismiss: () {
          debugPrint('CustomerCenterScreen: User dismissed customer center');
          Navigator.of(context).pop();
        },
        onRestoreCompleted: (customerInfo) {
          debugPrint('CustomerCenterScreen: Restore completed');
          
          // Refresh subscription state
          context.read<SubscriptionProvider>().refreshCustomerInfo();
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Purchases restored successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }
}
