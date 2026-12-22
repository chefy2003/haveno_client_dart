import '../generated/pb.pb.dart';

/// Collection of utility helpers ported from `haveno-ts` (`HavenoUtils`).
class HavenoUtils {
  HavenoUtils._();

  /// Number of atomic units (piconero) per 1 XMR (`10^12`).
  static final BigInt auPerXmr = BigInt.from(1000000000000);

  /// Converts an XMR amount (decimal string or [num]) into atomic units
  /// (piconero) using exact integer rounding (half up) to avoid floating-point
  /// drift.
  static BigInt xmrToAtomicUnits(Object amountXmr) {
    final raw = amountXmr.toString().trim();
    if (raw.isEmpty) {
      throw ArgumentError.value(amountXmr, 'amountXmr', 'must not be empty');
    }
    final negative = raw.startsWith('-');
    final unsigned = negative || raw.startsWith('+') ? raw.substring(1) : raw;
    final parts = unsigned.split('.');
    if (parts.length > 2) {
      throw FormatException('Invalid XMR amount: $raw');
    }
    final wholeStr = parts[0].isEmpty ? '0' : parts[0];
    final fracStr = parts.length == 2 ? parts[1] : '';
    final whole = BigInt.parse(wholeStr);
    final paddedFrac = fracStr.padRight(13, '0');
    var atomic = whole * auPerXmr + BigInt.parse(paddedFrac.substring(0, 12));
    // Half-up rounding on the 13th fractional digit.
    if (paddedFrac.codeUnitAt(12) >= 53 /* '5' */ ) {
      atomic += BigInt.one;
    }
    return negative ? -atomic : atomic;
  }

  /// Converts atomic units (piconero) as [BigInt], [int], or decimal [String]
  /// into an XMR [double].
  static double atomicUnitsToXmr(Object amountAtomicUnits) {
    final au = _parseBigInt(amountAtomicUnits);
    return double.parse(atomicUnitsToXmrString(au));
  }

  /// Converts atomic units (piconero) into an exact decimal XMR string without
  /// trailing zeros.
  static String atomicUnitsToXmrString(Object amountAtomicUnits) {
    final au = _parseBigInt(amountAtomicUnits);
    final negative = au.isNegative;
    final absAu = au.abs();
    final whole = absAu ~/ auPerXmr;
    final frac = (absAu % auPerXmr).toString().padLeft(12, '0');
    final trimmed = frac.replaceFirst(RegExp(r'0+$'), '');
    final sign = negative && absAu != BigInt.zero ? '-' : '';
    return trimmed.isEmpty ? '$sign$whole' : '$sign$whole.$trimmed';
  }

  /// Divides two [BigInt] values and returns the ratio as a [double] rounded
  /// to 12 decimal places.
  static double divide(BigInt a, BigInt b) {
    if (b == BigInt.zero) {
      throw ArgumentError('Division by zero');
    }
    final scale = auPerXmr;
    final scaled = (a * scale) ~/ b;
    return atomicUnitsToXmr(scaled);
  }

  /// Multiplies a [BigInt] by a [BigInt] or [num] with half-up rounding to the
  /// nearest integer.
  static BigInt multiply(BigInt a, Object b) {
    if (b is BigInt) return a * b;
    if (b is int) return a * BigInt.from(b);
    if (b is num || b is String) {
      final factorAu = xmrToAtomicUnits(b);
      final product = a * factorAu;
      final half = auPerXmr ~/ BigInt.two;
      return product.isNegative
          ? (product - half) ~/ auPerXmr
          : (product + half) ~/ auPerXmr;
    }
    throw ArgumentError.value(b, 'b', 'Expected BigInt, num, or String');
  }

  /// Returns the relative difference `(a - b) / a` as a [double].
  static double percentageDiff(BigInt a, BigInt b) => divide(a - b, a);

  /// Returns the absolute value of [a].
  static BigInt abs(BigInt a) => a.abs();

  /// Returns the larger of [a] and [b].
  static BigInt max(BigInt a, BigInt b) => a >= b ? a : b;

  // ------------------------- PAYMENT ACCOUNT FORMS --------------------------

  /// Validates and normalizes a payment method id from a [String] or
  /// [PaymentAccountForm_FormId].
  static String getPaymentMethodId(Object id) {
    if (id is PaymentAccountForm_FormId) {
      return id.name;
    }
    if (id is String) {
      final normalized = id.trim().toUpperCase();
      for (final value in PaymentAccountForm_FormId.values) {
        if (value.name == normalized) return value.name;
      }
      throw ArgumentError.value(id, 'id', 'Invalid payment method: $id');
    }
    throw ArgumentError.value(
      id,
      'id',
      'Expected String or PaymentAccountForm_FormId',
    );
  }

  /// Formats a [PaymentAccountForm] into readable `FIELD: VALUE` lines.
  static String formToString(PaymentAccountForm form) {
    final buf = StringBuffer();
    for (final field in form.fields) {
      buf.writeln('${field.id.name}: ${field.value}');
    }
    return buf.toString().trimRight();
  }

  /// Returns `true` if [form] contains a field with [fieldId].
  static bool hasFormField(
    PaymentAccountForm form,
    PaymentAccountFormField_FieldId fieldId,
  ) {
    return form.fields.any((f) => f.id == fieldId);
  }

  /// Reads the value of [fieldId] from [form], throwing [ArgumentError] if
  /// missing.
  static String getFormValue(
    PaymentAccountForm form,
    PaymentAccountFormField_FieldId fieldId,
  ) {
    for (final field in form.fields) {
      if (field.id == fieldId) return field.value;
    }
    throw ArgumentError('PaymentAccountForm does not have field $fieldId');
  }

  /// Sets the value of [fieldId] in [form], throwing [ArgumentError] if
  /// missing.
  static void setFormValue(
    PaymentAccountForm form,
    PaymentAccountFormField_FieldId fieldId,
    String value,
  ) {
    for (final field in form.fields) {
      if (field.id == fieldId) {
        field.value = value;
        return;
      }
    }
    throw ArgumentError('PaymentAccountForm does not have field $fieldId');
  }

  static BigInt _parseBigInt(Object value) {
    if (value is BigInt) return value;
    if (value is int) return BigInt.from(value);
    if (value is String) return BigInt.parse(value.trim());
    throw ArgumentError.value(value, 'amountAtomicUnits', 'Invalid BigInt');
  }
}
