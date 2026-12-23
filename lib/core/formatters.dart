import 'dart:math';
import 'package:flutter/foundation.dart';

/// Small helper functions that turn raw data into nice text.
class Formatters {
  Formatters._();

  /// The currency chosen in Profile > Currency (EGP, USD or EUR).
  static final ValueNotifier<String> currencyValue =
      ValueNotifier<String>('EGP');

  static String get currency => currencyValue.value;
  static set currency(String value) => currencyValue.value = value;

  /// Fixed exchange rates (how many EGP = 1 unit of the currency).
  static const Map<String, double> _egpPerUnit = {
    'EGP': 1,
    'USD': 48.5,
    'EUR': 52.5
  };

  static const Map<String, String> currencyNames = {
    'EGP': 'Egyptian Pound',
    'USD': 'US Dollar',
    'EUR': 'Euro',
  };

  /// 15000 -> "15,000"
  static String number(num value) {
    final String digits = value.round().toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int fromEnd = digits.length - i;
      out.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) out.write(',');
    }
    return out.toString();
  }

  /// Price stored in EGP -> text in the user's currency.
  /// 540 -> "540 EGP"   or   540 -> "11 USD"
  static String money(num egp) {
    final double rate = _egpPerUnit[currency] ?? 1;
    return '${number(egp / rate)} $currency';
  }

  /// "08:00" -> "8:00 AM",  "15:30" -> "3:30 PM"
  static String time(String hhmm) {
    final parts = hhmm.split(':');
    int hour = int.parse(parts[0]);
    final String minute = parts.length > 1 ? parts[1] : '00';
    final String period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  /// 2.5 -> "2.5 hrs",  1.0 -> "1 hr",  3.0 -> "3 hrs"
  static String hours(num value) {
    final String text = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
    return value == 1 ? '$text hr' : '$text hrs';
  }

  /// DateTime -> "SAT, OCT 12"
  static String shortDate(DateTime date) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC'
    ];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  /// "Ahmed Sayed" -> "AS"
  static String initials(String name) {
    final words =
        name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first[0].toUpperCase();
    return (words.first[0] + words.last[0]).toUpperCase();
  }

  /// Distance between two GPS points in km (Haversine formula).
  static double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    double toRad(double deg) => deg * pi / 180;
    final double dLat = toRad(lat2 - lat1);
    final double dLng = toRad(lng2 - lng1);
    final double h = pow(sin(dLat / 2), 2) +
        cos(toRad(lat1)) * cos(toRad(lat2)) * pow(sin(dLng / 2), 2);
    return 6371 * 2 * asin(sqrt(h));
  }
}
