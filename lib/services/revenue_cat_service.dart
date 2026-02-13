import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../config/app_config.dart';

/// Service class to manage all RevenueCat operations
/// Handles SDK initialization, purchases, and entitlement checking
class RevenueCatService {
  static final RevenueCatService _instance = RevenueCatService._internal();
  factory RevenueCatService() => _instance;
  RevenueCatService._internal();

  // Get API key and entitlement ID from config
  String get _apiKey => AppConfig().revenueCatApiKey;
  String get _proEntitlementId => AppConfig().revenueCatEntitlementId;

  // Product IDs
  static const String monthlyProductId = 'monthly';
  static const String yearlyProductId = 'yearly';
  static const String lifetimeProductId = 'lifetime';

  // Stream controller for customer info updates
  final _customerInfoController = StreamController<CustomerInfo>.broadcast();
  Stream<CustomerInfo> get customerInfoStream => _customerInfoController.stream;

  bool _isInitialized = false;
  CustomerInfo? _cachedCustomerInfo;

  /// Initialize the RevenueCat SDK
  /// Should be called once during app startup
  Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('RevenueCat: Already initialized');
      return;
    }

    try {
      debugPrint('RevenueCat: Initializing SDK...');
      
      // Configure SDK
      await Purchases.configure(
        PurchasesConfiguration(_apiKey)
          ..appUserID = null, // Let RevenueCat generate anonymous ID
      );

      // Set up customer info listener
      Purchases.addCustomerInfoUpdateListener((customerInfo) {
        debugPrint('RevenueCat: Customer info updated');
        _cachedCustomerInfo = customerInfo;
        _customerInfoController.add(customerInfo);
      });

      // Fetch initial customer info
      _cachedCustomerInfo = await Purchases.getCustomerInfo();
      _isInitialized = true;
      
      debugPrint('RevenueCat: Initialization successful');
      debugPrint('RevenueCat: Has Pro entitlement: ${hasProEntitlement()}');
    } catch (e) {
      debugPrint('RevenueCat: Initialization failed - $e');
      rethrow;
    }
  }

  /// Check if user has the "Happybit Pro" entitlement
  bool hasProEntitlement() {
    if (_cachedCustomerInfo == null) return false;
    
    final entitlement = _cachedCustomerInfo!.entitlements.all[_proEntitlementId];
    final isActive = entitlement?.isActive ?? false;
    
    debugPrint('RevenueCat: Checking Pro entitlement - Active: $isActive');
    return isActive;
  }

  /// Get current customer info
  /// Returns cached info if available, otherwise fetches from server
  Future<CustomerInfo> getCustomerInfo({bool forceRefresh = false}) async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized. Call initialize() first.');
    }

    if (forceRefresh || _cachedCustomerInfo == null) {
      debugPrint('RevenueCat: Fetching customer info from server');
      _cachedCustomerInfo = await Purchases.getCustomerInfo();
    }

    return _cachedCustomerInfo!;
  }

  /// Get available offerings (subscription products)
  Future<Offerings?> getOfferings() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized. Call initialize() first.');
    }

    try {
      debugPrint('RevenueCat: Fetching offerings...');
      final offerings = await Purchases.getOfferings();
      
      if (offerings.current != null) {
        debugPrint('RevenueCat: Found ${offerings.current!.availablePackages.length} packages');
        for (var package in offerings.current!.availablePackages) {
          debugPrint('  - ${package.identifier}: ${package.storeProduct.priceString}');
        }
      } else {
        debugPrint('RevenueCat: No current offering found');
      }
      
      return offerings;
    } catch (e) {
      debugPrint('RevenueCat: Error fetching offerings - $e');
      rethrow;
    }
  }

  /// Purchase a package
  Future<CustomerInfo> purchasePackage(Package package) async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized. Call initialize() first.');
    }

    try {
      debugPrint('RevenueCat: Purchasing package ${package.identifier}...');
      final purchaseResult = await Purchases.purchasePackage(package);
      
      _cachedCustomerInfo = purchaseResult.customerInfo;
      debugPrint('RevenueCat: Purchase successful');
      debugPrint('RevenueCat: Has Pro entitlement: ${hasProEntitlement()}');
      
      return purchaseResult.customerInfo;
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      debugPrint('RevenueCat: Purchase failed - Code: $errorCode, Message: ${e.message}');
      
      // Handle user cancellation gracefully
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        debugPrint('RevenueCat: User cancelled purchase');
      }
      
      rethrow;
    } catch (e) {
      debugPrint('RevenueCat: Unexpected purchase error - $e');
      rethrow;
    }
  }

  /// Restore previous purchases
  Future<CustomerInfo> restorePurchases() async {
    if (!_isInitialized) {
      throw Exception('RevenueCat not initialized. Call initialize() first.');
    }

    try {
      debugPrint('RevenueCat: Restoring purchases...');
      _cachedCustomerInfo = await Purchases.restorePurchases();
      
      debugPrint('RevenueCat: Restore successful');
      debugPrint('RevenueCat: Has Pro entitlement: ${hasProEntitlement()}');
      
      return _cachedCustomerInfo!;
    } catch (e) {
      debugPrint('RevenueCat: Restore failed - $e');
      rethrow;
    }
  }

  /// Get active subscriptions
  List<String> getActiveSubscriptions() {
    if (_cachedCustomerInfo == null) return [];
    
    return _cachedCustomerInfo!.activeSubscriptions;
  }

  /// Get all entitlements
  Map<String, EntitlementInfo> getAllEntitlements() {
    if (_cachedCustomerInfo == null) return {};
    
    return _cachedCustomerInfo!.entitlements.all;
  }

  /// Dispose resources
  void dispose() {
    _customerInfoController.close();
  }
}
