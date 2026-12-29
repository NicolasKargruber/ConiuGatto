import 'package:coniugatto/domain/models/enums/purchase_outcome.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  PurchaseOutcome outcomeOf(PurchasesErrorCode code) =>
      PurchaseOutcome.fromException(PlatformException(code: '${code.index}'));

  group('PurchaseOutcome.fromException', () {
    test('treats a user cancellation as cancelled', () {
      expect(outcomeOf(PurchasesErrorCode.purchaseCancelledError), PurchaseOutcome.cancelled);
    });

    test('ignores a tap while another purchase is running', () {
      expect(outcomeOf(PurchasesErrorCode.operationAlreadyInProgressError), PurchaseOutcome.cancelled);
    });

    test('reports a pending payment as pending', () {
      expect(outcomeOf(PurchasesErrorCode.paymentPendingError), PurchaseOutcome.pending);
    });

    test('reports store, network and unknown errors as failed', () {
      expect(outcomeOf(PurchasesErrorCode.storeProblemError), PurchaseOutcome.failed);
      expect(outcomeOf(PurchasesErrorCode.networkError), PurchaseOutcome.failed);
      expect(PurchaseOutcome.fromException(PlatformException(code: 'unexpected')), PurchaseOutcome.failed);
    });
  });
}
