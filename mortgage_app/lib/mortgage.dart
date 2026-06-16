import 'dart:math';

class Mortgage {
  static const String _moneyPrefix = '\$';

  double _amount = 100000.0;
  int _years = 30;
  double _rate = 0.035;

  Mortgage() {
    _amount = 100000.0;
    _years = 30;
    _rate = 0.035;
  }

  void setAmount(double newAmount) {
    if (newAmount >= 0) _amount = newAmount;
  }

  void setYears(int newYears) {
    if (newYears >= 0) _years = newYears;
  }

  void setRate(double newRate) {
    if (newRate >= 0) _rate = newRate;
  }

  double getAmount() => _amount;

  String getFormattedAmount() => _formatMoney(_amount);

  int getYears() => _years;

  double getRate() => _rate;

  double monthlyPayment() {
    if (_rate == 0) return _amount / (_years * 12);
    final double mRate = _rate / 12;
    final double temp = pow(1 / (1 + mRate), _years * 12).toDouble();
    return _amount * mRate / (1 - temp);
  }

  String formattedMonthlyPayment() => _formatMoney(monthlyPayment());

  double totalPayment() => monthlyPayment() * _years * 12;

  String formattedTotalPayment() => _formatMoney(totalPayment());

  String _formatMoney(double value) {
    final parts = value.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    // Format with commas
    String result = '';
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result = ',$result';
      result = '${intPart[i]}$result';
      count++;
    }

    return '$_moneyPrefix$result.$decPart';
  }
}
