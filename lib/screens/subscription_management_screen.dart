import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;
import '../utils/app_colors.dart';
import '../services/revenue_cat_service.dart';
import '../viewmodels/subscription_provider.dart';

class SubscriptionManagementScreen extends StatelessWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Manage Plan',
          style: GoogleFonts.nunito(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<SubscriptionProvider>(
        builder: (context, provider, child) {
          // If a purchase is in flight, show a blocking loader or overlay.
          // For simplicity, we can stack a loader, or just disable buttons.
          // Since the design requested "Disable buttons while purchase is in flight",
          // we will handle that in the button logic, but we can also show a subtle indicator here.
          
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (provider.isLoading && !provider.isPurchaseInFlight)
                      // Initial load or refresh
                      const Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Center(child: LinearProgressIndicator(color: AppColors.primary)),
                      ),
                      
                    _buildCurrentPlanSection(context, provider),
                    const SizedBox(height: 32),
                    Text(
                      'Plan Options',
                      style: GoogleFonts.nunito(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPlanOptions(context, provider),
                    const SizedBox(height: 40),
                    _buildRestoreButton(context, provider),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              
              if (provider.isPurchaseInFlight)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Package? _findMonthlyPackage(Offerings? offerings) {
    if (offerings?.current == null) return null;
    final packages = offerings!.current!.availablePackages;
    try {
      return packages.firstWhere((p) => p.packageType == PackageType.monthly);
    } catch (_) {
      return null;
    }
  }

  Package? _findAnnualPackage(Offerings? offerings) {
     if (offerings?.current == null) return null;
    final packages = offerings!.current!.availablePackages;
    try {
      return packages.firstWhere((p) => p.packageType == PackageType.annual);
    } catch (_) {
      return null;
    }
  }

  Widget _buildCurrentPlanSection(BuildContext context, SubscriptionProvider provider) {
    final isPro = provider.hasProAccess;
    final isMonthly = provider.isMonthly;
    final isYearly = provider.isYearly;
    
    String title = "Current Plan: Free";
    List<Widget> subtexts = [];
    
    // Use safe helpers
    final monthlyPackage = _findMonthlyPackage(provider.offerings);
    final yearlyPackage = _findAnnualPackage(provider.offerings);
    
    if (isMonthly) {
      title = "Current Plan: Pro (Monthly)";
      if (monthlyPackage != null) {
         subtexts.add(Text(
          "${monthlyPackage.storeProduct.priceString} / month",
          style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 14),
        ));
      }
      if (provider.renewalDateString != null) {
        subtexts.add(Text(
          "Renews on ${provider.renewalDateString}",
          style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 14),
        ));
      }
    } else if (isYearly) {
      title = "Current Plan: Pro (Yearly)";
      if (yearlyPackage != null) {
         subtexts.add(Text(
          "${yearlyPackage.storeProduct.priceString} / year",
          style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 14),
        ));
      }
      if (provider.renewalDateString != null) {
        subtexts.add(Text(
          "Renews on ${provider.renewalDateString}",
          style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 14),
        ));
      }
    } else {
      subtexts.add(Text(
        "Limited to 5 habits",
        style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 14),
      ));
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: isPro ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isPro) ...[
                 Container(
                   padding: const EdgeInsets.all(8),
                   decoration: BoxDecoration(
                     color: AppColors.primary.withOpacity(0.1),
                     shape: BoxShape.circle,
                   ),
                   child: const Icon(Icons.star, color: AppColors.primary, size: 24),
                 ),
                 const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.nunito(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (subtexts.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...subtexts.expand((widget) => [widget, const SizedBox(height: 4)]).take(subtexts.length * 2 - 1),
          ],
        ],
      ),
    );
  }

  Widget _buildPlanOptions(BuildContext context, SubscriptionProvider provider) {
    // Use safe helpers
    final monthlyPackage = _findMonthlyPackage(provider.offerings);
    final yearlyPackage = _findAnnualPackage(provider.offerings);
    
    final isFree = !provider.hasProAccess;
    final isMonthly = provider.isMonthly;
    final isYearly = provider.isYearly;
    final isPurchaseInFlight = provider.isPurchaseInFlight;

    // Helper text for downgrade/current buttons
    String freeButtonText = isFree ? "Current" : "Downgrade to Free";
    if (!isFree) {
       // If Pro, the "Free" card button essentially becomes "Manage Subscription"
       // to allow them to cancel.
       freeButtonText = "Manage Subscription";
    }

    return Column(
      children: [
        // 1. Free Plan
        _buildPlanOptionCard(
          context: context,
          title: "Free",
          price: "Free forever",
          features: ["Up to 5 habits", "Basic tracking"],
          isCurrent: isFree,
          // If free is current -> disabled
          // If not free -> Open downgrade dialog
          onTap: (isFree || isPurchaseInFlight) 
              ? null 
              : () => _handleDowngrade(context),
          buttonText: freeButtonText,
        ),
        const SizedBox(height: 16),
        
        // 2. Monthly Plan
        if (monthlyPackage != null)
          _buildPlanOptionCard(
            context: context,
            title: "Pro Monthly",
            price: "${monthlyPackage.storeProduct.priceString} / month",
            features: ["Unlimited habits", "Advanced analytics", "Priority support"],
            isCurrent: isMonthly,
            // If already monthly -> disabled
            // Else -> Purchase
            onTap: (isMonthly || isPurchaseInFlight) 
                ? null 
                : () => _handleUpgrade(context, provider, monthlyPackage),
            buttonText: isMonthly ? "Current" : "Select",
          ),
          
        const SizedBox(height: 16),

        // 3. Yearly Plan
        if (yearlyPackage != null)
          _buildPlanOptionCard(
            context: context,
            title: "Pro Yearly",
            price: "${yearlyPackage.storeProduct.priceString} / year",
            features: ["Unlimited habits", "Advanced analytics", "Priority support"],
            isCurrent: isYearly,
            onTap: (isYearly || isPurchaseInFlight) 
                ? null 
                : () => _handleUpgrade(context, provider, yearlyPackage),
            buttonText: isYearly ? "Current" : "Select",
            badge: "Best Value",
          ),
      ],
    );
  }

  Widget _buildPlanOptionCard({
    required BuildContext context,
    required String title,
    required String price,
    required List<String> features,
    required bool isCurrent,
    required VoidCallback? onTap,
    required String buttonText,
    String? badge,
  }) {
    // If onTap is null, we assume disabled state (either current or processing)
    final isDisabled = onTap == null;
    
    // For visual styling: if it's current, we show the "Current" badge style.
    // If it's disabled but NOT current (e.g. during flight), we show standard disabled style.
    
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: isCurrent 
                ? Border.all(color: AppColors.primary, width: 2)
                : Border.all(color: Colors.transparent),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (isCurrent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Current",
                        style: GoogleFonts.nunito(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                price,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, size: 16, color: AppColors.primary.withOpacity(0.7)),
                    const SizedBox(width: 8),
                    Text(
                      f,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              if (!isCurrent)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: badge != null ? AppColors.primary : Colors.white,
                      foregroundColor: badge != null ? Colors.white : AppColors.primary,
                      elevation: 0,
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      disabledBackgroundColor: Colors.grey[200],
                      disabledForegroundColor: Colors.grey[500],
                    ),
                    child: Text(
                      buttonText,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (badge != null)
           Positioned(
             top: -10,
             right: 20,
             child: Container(
               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
               decoration: BoxDecoration(
                 color: AppColors.primary,
                 borderRadius: BorderRadius.circular(20),
                 boxShadow: [
                   BoxShadow(
                     color: AppColors.primary.withOpacity(0.3),
                     blurRadius: 8,
                     offset: const Offset(0, 4),
                   ),
                 ],
               ),
               child: Text(
                 badge,
                 style: GoogleFonts.nunito(
                   color: Colors.white,
                   fontSize: 12,
                   fontWeight: FontWeight.bold,
                 ),
               ),
             ),
           ),
      ],
    );
  }

  Widget _buildRestoreButton(BuildContext context, SubscriptionProvider provider) {
    if (provider.isPurchaseInFlight) return const SizedBox.shrink(); // Hide during purchase to prevent interference
    
    return Column(
      children: [
        TextButton(
          onPressed: () => _handleRestore(context, provider),
          child: Text(
            "Restore Purchases",
            style: GoogleFonts.nunito(
              color: AppColors.textSecondary,
              fontSize: 14,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        Text(
          "Use this if you already bought a plan on another device.",
          style: GoogleFonts.nunito(color: AppColors.textSecondary.withOpacity(0.6), fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _handleUpgrade(BuildContext context, SubscriptionProvider provider, Package package) async {
    try {
      final success = await provider.purchasePackage(package);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "You're now on Pro (${package.packageType == PackageType.monthly ? 'Monthly' : 'Yearly'})",
              style: GoogleFonts.nunito(),
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        // PurchasesErrorCode.purchaseCancelledError is handled in provider and returns false, 
        // so if we catch here it's likely a real error.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Purchase failed: ${e.toString().replaceAll('PlatformException(', '').split(',')[0]}")), // Simple cleanup
        );
      }
    }
  }

  Future<void> _handleDowngrade(BuildContext context) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          "Downgrade to Free?",
          style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You'll lose access to:",
              style: GoogleFonts.nunito(),
            ),
            const SizedBox(height: 12),
            _buildBulletPoint("Unlimited habits"),
            _buildBulletPoint("Advanced analytics"),
            _buildBulletPoint("Priority support"),
            const SizedBox(height: 16),
            Text(
              "Your Pro access stays active until the end of your billing period.",
              style: GoogleFonts.nunito(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Keep Pro",
              style: GoogleFonts.nunito(color: AppColors.primary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[200],
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              "Go to Subscription Settings",
              style: GoogleFonts.nunito(color: Colors.black87, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      _openSubscriptionSettings();
    }
  }
  
  Future<void> _openSubscriptionSettings() async {
    if (Platform.isIOS) {
      final Uri url = Uri.parse('https://apps.apple.com/account/subscriptions');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    } else if (Platform.isAndroid) {
      final Uri url = Uri.parse('https://play.google.com/store/account/subscriptions');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    }
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.remove_circle_outline, color: Colors.grey, size: 16),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.nunito(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Future<void> _handleRestore(BuildContext context, SubscriptionProvider provider) async {
    try {
      final success = await provider.restorePurchases();
      if (context.mounted) {
        if (success) { 
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Purchases restored successfully. You are on Pro.")),
            );
        } else {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Restore completed. No active Pro subscription found.")),
            );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Restore failed: $e")),
        );
      }
    }
  }
}
