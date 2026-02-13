import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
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
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
          );
        },
      ),
    );
  }

  Widget _buildCurrentPlanSection(BuildContext context, SubscriptionProvider provider) {
    final isPro = provider.hasProAccess;
    final isMonthly = provider.isMonthly;
    final isYearly = provider.isYearly;
    
    String title = "Current Plan: Free";
    List<Widget> subtexts = [];
    
    // Find packages to get price strings
    Package? monthlyPackage;
    Package? yearlyPackage;
    
    if (provider.offerings?.current != null) {
      final packages = provider.offerings!.current!.availablePackages;
      try {
        monthlyPackage = packages.firstWhere((p) => p.storeProduct.identifier == RevenueCatService.monthlyProductId);
        yearlyPackage = packages.firstWhere((p) => p.storeProduct.identifier == RevenueCatService.yearlyProductId);
      } catch (_) {}
    }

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
    // Find packages
    Package? monthlyPackage;
    Package? yearlyPackage;
    
    if (provider.offerings?.current != null) {
      final packages = provider.offerings!.current!.availablePackages;
      try {
        // Try exact match or flexible if identifiers differ in store
        monthlyPackage = packages.firstWhere((p) => p.packageType == PackageType.monthly, orElse: () => packages.first);
        yearlyPackage = packages.firstWhere((p) => p.packageType == PackageType.annual, orElse: () => packages.last);
      } catch (_) {}
    }

    final isFree = !provider.hasProAccess;
    final isMonthly = provider.isMonthly;
    final isYearly = provider.isYearly;

    return Column(
      children: [
        // 1. Free Plan
        _buildPlanOptionCard(
          context: context,
          title: "Free",
          price: "Free forever",
          features: ["Up to 5 habits", "Basic tracking"],
          isCurrent: isFree,
          onTap: isFree ? null : () => _handleDowngrade(context, provider),
          buttonText: isFree ? "Current" : "Select",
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
            onTap: isMonthly ? null : () => _handleUpgrade(context, provider, monthlyPackage!),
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
            onTap: isYearly ? null : () => _handleUpgrade(context, provider, yearlyPackage!),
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
    return Center(
      child: TextButton(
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Purchase failed: $e")),
        );
      }
    }
  }

  Future<void> _handleDowngrade(BuildContext context, SubscriptionProvider provider) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          "Switch to Free Plan?",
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
              "You can upgrade again anytime.",
              style: GoogleFonts.nunito(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Cancel",
              style: GoogleFonts.nunito(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              "Confirm Switch",
              style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await provider.downgradeToFree();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Switched to Free Plan")),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error switching plan: $e")),
          );
        }
      }
    }
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.remove_circle_outline, color: Colors.red, size: 16),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.nunito()),
        ],
      ),
    );
  }

  Future<void> _handleRestore(BuildContext context, SubscriptionProvider provider) async {
    try {
      await provider.restorePurchases();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Purchases restored successfully")),
        );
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
