import 'package:egypt_explorer/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests for the small helper functions (run with: flutter test).
void main() {
  test('number adds thousands separators', () {
    expect(Formatters.number(540), '540');
    expect(Formatters.number(15000), '15,000');
    expect(Formatters.number(1234567), '1,234,567');
  });

  test('time converts 24h to 12h', () {
    expect(Formatters.time('08:00'), '8:00 AM');
    expect(Formatters.time('12:30'), '12:30 PM');
    expect(Formatters.time('15:00'), '3:00 PM');
    expect(Formatters.time('00:00'), '12:00 AM');
  });

  test('hours', () {
    expect(Formatters.hours(2.5), '2.5 hrs');
    expect(Formatters.hours(1.0), '1 hr');
    expect(Formatters.hours(3.0), '3 hrs');
  });

  test('initials', () {
    expect(Formatters.initials('Ahmed Sayed'), 'AS');
    expect(Formatters.initials('ahmed'), 'A');
  });

  test('money uses the chosen currency', () {
    Formatters.currency = 'EGP';
    expect(Formatters.money(540), '540 EGP');
    Formatters.currency = 'USD';
    expect(Formatters.money(970), '20 USD');
    Formatters.currency = 'EGP';
  });

  test('distance Pyramids -> Egyptian Museum is about 12 km', () {
    final km = Formatters.distanceKm(29.9792, 31.1342, 30.0478, 31.2336);
    expect(km, inInclusiveRange(11, 13));
  });
}
