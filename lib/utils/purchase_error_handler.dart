import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Utility class for handling purchase errors with user-friendly messages
class PurchaseErrorHandler {
  /// Get user-friendly error message from PlatformException
  static String getErrorMessage(dynamic error) {
    if (error is PlatformException) {
      final errorCode = PurchasesErrorHelper.getErrorCode(error);
      
      switch (errorCode) {
        case PurchasesErrorCode.purchaseCancelledError:
          return 'Purchase was cancelled';
        
        case PurchasesErrorCode.storeProblemError:
          return 'There was a problem with the App Store. Please try again later.';
        
        case PurchasesErrorCode.purchaseNotAllowedError:
          return 'Purchases are not allowed on this device';
        
        case PurchasesErrorCode.purchaseInvalidError:
          return 'This purchase is invalid. Please contact support.';
        
        case PurchasesErrorCode.productNotAvailableForPurchaseError:
          return 'This product is not available for purchase';
        
        case PurchasesErrorCode.productAlreadyPurchasedError:
          return 'You have already purchased this product';
        
        case PurchasesErrorCode.receiptAlreadyInUseError:
          return 'This receipt is already in use by another account';
        
        case PurchasesErrorCode.invalidReceiptError:
          return 'Invalid receipt. Please try again.';
        
        case PurchasesErrorCode.missingReceiptFileError:
          return 'Receipt file is missing. Please try again.';
        
        case PurchasesErrorCode.networkError:
          return 'Network error. Please check your connection and try again.';
        
        case PurchasesErrorCode.invalidCredentialsError:
          return 'Invalid credentials. Please sign in again.';
        
        case PurchasesErrorCode.unexpectedBackendResponseError:
          return 'Unexpected response from server. Please try again.';
        
        case PurchasesErrorCode.invalidAppUserIdError:
          return 'Invalid user ID. Please restart the app.';
        
        case PurchasesErrorCode.operationAlreadyInProgressError:
          return 'A purchase is already in progress. Please wait.';
        
        case PurchasesErrorCode.unknownBackendError:
          return 'Server error. Please try again later.';
        
        default:
          return 'An unexpected error occurred. Please try again.';
      }
    }
    
    return 'An unexpected error occurred: ${error.toString()}';
  }

  /// Check if error is user cancellation (not a real error)
  static bool isUserCancellation(dynamic error) {
    if (error is PlatformException) {
      final errorCode = PurchasesErrorHelper.getErrorCode(error);
      return errorCode == PurchasesErrorCode.purchaseCancelledError;
    }
    return false;
  }

  /// Check if error is network-related
  static bool isNetworkError(dynamic error) {
    if (error is PlatformException) {
      final errorCode = PurchasesErrorHelper.getErrorCode(error);
      return errorCode == PurchasesErrorCode.networkError;
    }
    return false;
  }
}
