import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import '../viewmodels/subscription_provider.dart';
import '../utils/purchase_error_handler.dart';
import 'thank_you_screen.dart';

/// Paywall screen using RevenueCat's PaywallView
/// Displays subscription options and handles purchases
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({Key? key}) : super(key: key);

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // RevenueCat Paywall
          PaywallView(
            offering: null, // Use default offering
            onPurchaseCompleted: (customerInfo, storeTransaction) {
              debugPrint('PaywallScreen: Purchase completed');
              
              // Refresh subscription state
              context.read<SubscriptionProvider>().refreshCustomerInfo();
              
              // Show success message and close
              _showSuccessAndClose();
            },
            onRestoreCompleted: (customerInfo) {
              debugPrint('PaywallScreen: Restore completed');
              
              // Refresh subscription state
              context.read<SubscriptionProvider>().refreshCustomerInfo();
              
              // Check if user has pro access
              final hasProAccess = context.read<SubscriptionProvider>().hasProAccess;
              
              if (hasProAccess) {
                _showSuccessAndClose();
              } else {
                _showRestoreMessage('No active subscriptions found');
              }
            },
            onDismiss: () {
              debugPrint('PaywallScreen: User dismissed paywall');
              Navigator.of(context).pop();
            },
          ),
          
          // Loading overlay
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showSuccessAndClose() {
    // Navigate to thank you screen (using push to preserve navigation stack)
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ThankYouScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  void _showRestoreMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
