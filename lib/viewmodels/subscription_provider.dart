import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:habit_tracker/config/app_config.dart';
import 'package:habit_tracker/services/revenue_cat_service.dart';

/// Provider to manage subscription state and UI updates
class SubscriptionProvider extends ChangeNotifier {
  final RevenueCatService _revenueCatService;
  
  bool _hasProAccess = false;
  bool _isLoading = false;
  bool _isPurchaseInFlight = false;
  CustomerInfo? _customerInfo;
  Offerings? _offerings;
  StreamSubscription? _customerInfoSubscription;

  SubscriptionProvider(this._revenueCatService) {
    _initialize();
  }

  // Getters
  bool get hasProAccess => _hasProAccess;
  bool get isLoading => _isLoading;
  bool get isPurchaseInFlight => _isPurchaseInFlight;
  CustomerInfo? get customerInfo => _customerInfo;
  Offerings? get offerings => _offerings;

  /// Initialize and listen to customer info updates
  void _initialize() {
    // Set initial state
    _hasProAccess = _revenueCatService.hasProEntitlement();
    
    // Listen to customer info updates
    _customerInfoSubscription = _revenueCatService.customerInfoStream.listen(
      (customerInfo) {
        _customerInfo = customerInfo;
        _hasProAccess = _revenueCatService.hasProEntitlement();
        notifyListeners();
      },
    );

    // Load offerings
    loadOfferings();
  }

  /// Load available offerings
  Future<void> loadOfferings() async {
    try {
      _isLoading = true;
      notifyListeners();

      _offerings = await _revenueCatService.getOfferings();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('SubscriptionProvider: Error loading offerings - $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh customer info
  Future<void> refreshCustomerInfo() async {
    try {
      _isLoading = true;
      notifyListeners();

      _customerInfo = await _revenueCatService.getCustomerInfo(forceRefresh: true);
      _hasProAccess = _revenueCatService.hasProEntitlement();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('SubscriptionProvider: Error refreshing customer info - $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Purchase a package
  Future<bool> purchasePackage(Package package) async {
    try {
      _isLoading = true;
      _isPurchaseInFlight = true;
      notifyListeners();

      _customerInfo = await _revenueCatService.purchasePackage(package);
      _hasProAccess = _revenueCatService.hasProEntitlement();
      
      _isLoading = false;
      _isPurchaseInFlight = false;
      notifyListeners();
      
      return _hasProAccess;
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      
      _isLoading = false;
      _isPurchaseInFlight = false;
      notifyListeners();
      
      // Return false for user cancellation (not an error)
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      
      throw e;
    } catch (e) {
      _isLoading = false;
      _isPurchaseInFlight = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Restore purchases
  Future<bool> restorePurchases() async {
    try {
      _isLoading = true;
      notifyListeners();

      _customerInfo = await _revenueCatService.restorePurchases();
      _hasProAccess = _revenueCatService.hasProEntitlement();
      
      _isLoading = false;
      notifyListeners();
      
      return _hasProAccess;
    } catch (e) {
      debugPrint('SubscriptionProvider: Error restoring purchases - $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Get active subscriptions
  List<String> getActiveSubscriptions() {
    return _revenueCatService.getActiveSubscriptions();
  }

  // --- Helper Properties for UI ---

  /// Check if active plan is monthly
  bool get isMonthly {
    if (!_hasProAccess || _customerInfo == null) return false;
    final entitlement = _customerInfo!.entitlements.all[AppConfig().revenueCatEntitlementId];
    return entitlement?.isActive == true && entitlement?.productIdentifier == RevenueCatService.monthlyProductId;
  }

  /// Check if active plan is yearly
  bool get isYearly {
    if (!_hasProAccess || _customerInfo == null) return false;
    final entitlement = _customerInfo!.entitlements.all[AppConfig().revenueCatEntitlementId];
    return entitlement?.isActive == true && entitlement?.productIdentifier == RevenueCatService.yearlyProductId;
  }
  
  /// Get current plan renewal/expiration date
  String? get renewalDateString {
    if (!_hasProAccess || _customerInfo == null) return null;
    final entitlement = _customerInfo!.entitlements.all[AppConfig().revenueCatEntitlementId];
    final dateStr = entitlement?.expirationDate;
    if (dateStr == null) return null;
    
    try {
      final date = DateTime.parse(dateStr);
      return "${date.month}/${date.day}/${date.year}"; 
    } catch (e) {
      return dateStr.split("T").first; // Fallback to simple date part
    }
  }
  
  /// Get renewal/expiration date as DateTime
  DateTime? get renewalDate {
     if (!_hasProAccess || _customerInfo == null) return null;
    final entitlement = _customerInfo!.entitlements.all[AppConfig().revenueCatEntitlementId];
    final dateStr = entitlement?.expirationDate;
    if (dateStr == null) return null;
    return DateTime.tryParse(dateStr);
  }

  /// Simulate downgrade to free (for UI purposes)
  /// In reality, this would likely open the management URL
  Future<void> downgradeToFree() async {
    try {
      // In production, we'd open the store subscription settings:
      // if (Platform.isIOS) launchUrl('https://apps.apple.com/account/subscriptions');
      // if (Platform.isAndroid) launchUrl('https://play.google.com/store/account/subscriptions');
      
      // For this requirement ("Update plan status to Free"), we will simulate it locally
      // Note: This won't actually cancel the billing on RevenueCat/Store side unless we use the management URL
      
      _isLoading = true;
      notifyListeners();
      
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Force local state update (temporary until next sync)
      // Note: Next time app restarts or syncs with RC, it might revert if actual sub is active
      _hasProAccess = false; 
      
      _isLoading = false;
      notifyListeners();
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _customerInfoSubscription?.cancel();
    super.dispose();
  }
}
