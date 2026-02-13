import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/subscription_provider.dart';
import '../screens/paywall_screen.dart';

/// Widget to gate premium features behind subscription
/// Shows locked state for non-premium users
class PremiumGateWidget extends StatelessWidget {
  final Widget child;
  final Widget? lockedChild;
  final String? featureName;
  final VoidCallback? onUnlocked;

  const PremiumGateWidget({
    Key? key,
    required this.child,
    this.lockedChild,
    this.featureName,
    this.onUnlocked,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, subscriptionProvider, _) {
        final hasProAccess = subscriptionProvider.hasProAccess;

        if (hasProAccess) {
          return child;
        }

        // Show locked version
        return GestureDetector(
          onTap: () => _showPaywall(context),
          child: lockedChild ?? _buildDefaultLockedWidget(context),
        );
      },
    );
  }

  Widget _buildDefaultLockedWidget(BuildContext context) {
    return Stack(
      children: [
        // Blurred/dimmed content
        Opacity(
          opacity: 0.3,
          child: AbsorbPointer(
            child: child,
          ),
        ),
        
        // Lock overlay
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  featureName ?? 'Premium Feature',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Upgrade to Happybit Pro to unlock',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showPaywall(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Upgrade Now'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showPaywall(BuildContext context) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => const PaywallScreen(),
        fullscreenDialog: true,
      ),
    );

    // If purchase was successful, call onUnlocked callback
    if (result == true && onUnlocked != null) {
      onUnlocked!();
    }
  }
}

/// Simple premium badge widget
class PremiumBadge extends StatelessWidget {
  final bool showOnlyIfPremium;

  const PremiumBadge({
    Key? key,
    this.showOnlyIfPremium = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, subscriptionProvider, _) {
        final hasProAccess = subscriptionProvider.hasProAccess;

        if (showOnlyIfPremium && !hasProAccess) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.star,
                size: 14,
                color: Colors.white,
              ),
              SizedBox(width: 4),
              Text(
                'PRO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
