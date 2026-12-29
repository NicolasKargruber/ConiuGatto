import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

enum PurchaseOutcome {
  success,

  /// Nothing to report: the user backed out, or another purchase is already running.
  cancelled,

  /// The store accepted the purchase, but the payment is not completed yet.
  pending,
  failed;

  factory PurchaseOutcome.fromException(PlatformException e) {
    return switch (PurchasesErrorHelper.getErrorCode(e)) {
      PurchasesErrorCode.purchaseCancelledError ||
      PurchasesErrorCode.operationAlreadyInProgressError => PurchaseOutcome.cancelled,
      PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
      _ => PurchaseOutcome.failed,
    };
  }
}
