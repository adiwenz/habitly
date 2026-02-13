import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../services/revenue_cat_service.dart';

/// Provider to manage subscription state and UI updates
class SubscriptionProvider extends ChangeNotifier {
  final RevenueCatService _revenueCatService;
  
  bool _hasProAccess = false;
  bool _isLoading = false;
  CustomerInfo? _customerInfo;
  Offerings? _offerings;
  StreamSubscription? _customerInfoSubscription;

  SubscriptionProvider(this._revenueCatService) {
    _initialize();
  }

  // Getters
  bool get hasProAccess => _hasProAccess;
  bool get isLoading => _isLoading;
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
      notifyListeners();

      _customerInfo = await _revenueCatService.purchasePackage(package);
      _hasProAccess = _revenueCatService.hasProEntitlement();
      
      _isLoading = false;
      notifyListeners();
      
      return _hasProAccess;
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      
      _isLoading = false;
      notifyListeners();
      
      // Return false for user cancellation (not an error)
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      
      rethrow;
    } catch (e) {
      _isLoading = false;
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

  @override
  void dispose() {
    _customerInfoSubscription?.cancel();
    super.dispose();
  }
}
