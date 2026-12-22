import 'package:haveno_client_dart/haveno_client_dart.dart';
import 'package:test/test.dart';

void main() {
  group('HavenoUtils', () {
    test('converts XMR to atomic units and back accurately', () {
      expect(HavenoUtils.xmrToAtomicUnits('1'), HavenoUtils.auPerXmr);
      expect(
        HavenoUtils.xmrToAtomicUnits('0.123456789012'),
        BigInt.from(123456789012),
      );
      expect(
        HavenoUtils.xmrToAtomicUnits('0.1234567890125'),
        BigInt.from(123456789013),
      );
      expect(
        HavenoUtils.atomicUnitsToXmrString(BigInt.from(1500000000000)),
        '1.5',
      );
      expect(HavenoUtils.atomicUnitsToXmr(BigInt.from(500000000000)), 0.5);
    });

    test('performs BigInt math helpers', () {
      final a = BigInt.from(2000000000000);
      final b = BigInt.from(1000000000000);
      expect(HavenoUtils.divide(a, b), 2.0);
      expect(HavenoUtils.multiply(b, 1.5), BigInt.from(1500000000000));
      expect(HavenoUtils.percentageDiff(a, b), 0.5);
      expect(HavenoUtils.abs(-b), b);
      expect(HavenoUtils.max(a, b), a);
      expect(() => HavenoUtils.divide(a, BigInt.zero), throwsArgumentError);
    });

    test('validates payment method ids and manipulates form fields', () {
      expect(HavenoUtils.getPaymentMethodId('pix'), 'PIX');
      expect(
        HavenoUtils.getPaymentMethodId(PaymentAccountForm_FormId.SEPA),
        'SEPA',
      );
      expect(
        () => HavenoUtils.getPaymentMethodId('NOT_A_METHOD'),
        throwsArgumentError,
      );

      final form = PaymentAccountForm(
        id: PaymentAccountForm_FormId.SEPA,
        fields: [
          PaymentAccountFormField(
            id: PaymentAccountFormField_FieldId.ACCOUNT_NAME,
            value: 'Alice',
          ),
        ],
      );
      expect(
        HavenoUtils.hasFormField(
          form,
          PaymentAccountFormField_FieldId.ACCOUNT_NAME,
        ),
        isTrue,
      );
      expect(
        HavenoUtils.getFormValue(
          form,
          PaymentAccountFormField_FieldId.ACCOUNT_NAME,
        ),
        'Alice',
      );
      HavenoUtils.setFormValue(
        form,
        PaymentAccountFormField_FieldId.ACCOUNT_NAME,
        'Bob',
      );
      expect(HavenoUtils.formToString(form), 'ACCOUNT_NAME: Bob');
    });
  });

  group('TaskLooper', () {
    test('runs repeatedly and stops cleanly', () async {
      var runs = 0;
      final looper = TaskLooper(() async {
        runs++;
      });
      looper.start(const Duration(milliseconds: 25));
      await Future<void>.delayed(const Duration(milliseconds: 90));
      looper.stop();
      final atStop = runs;
      expect(atStop, greaterThanOrEqualTo(2));
      expect(looper.isStarted, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(runs, atStop);
    });
  });
}
