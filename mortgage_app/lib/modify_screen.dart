import 'package:flutter/material.dart';
import 'mortgage.dart';

class ModifyScreen extends StatefulWidget {
  const ModifyScreen({super.key});

  @override
  State<ModifyScreen> createState() => _ModifyScreenState();
}

class _ModifyScreenState extends State<ModifyScreen> {
  // Radio button selection for years
  int _selectedYears = 30;
  final List<int> _yearOptions = [10, 15, 30];

  // Text controller for amount
  final TextEditingController _amountController = TextEditingController();

  // Interest rate ListView
  late List<double> _rateList;
  double _selectedRate = 0.035; // default 3.5%
  int _selectedRateIndex = 6; // index for 3.5% (starts at 2.0, step 0.25)

  late Mortgage _mortgage;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Build rate list from 2% to 15% with 0.25 increments
    _rateList = [];
    for (double r = 2.0; r <= 15.0; r += 0.25) {
      _rateList.add(double.parse(r.toStringAsFixed(2)));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Get the mortgage object passed from HomeScreen
      _mortgage = ModalRoute.of(context)!.settings.arguments as Mortgage;

      // Initialize fields from the mortgage object
      _selectedYears = _mortgage.getYears();
      if (![10, 15, 30].contains(_selectedYears)) _selectedYears = 30;

      _amountController.text = _mortgage.getAmount().toStringAsFixed(2);

      _selectedRate = _mortgage.getRate() * 100;
      // Find the closest rate in our list
      double minDiff = double.infinity;
      for (int i = 0; i < _rateList.length; i++) {
        double diff = (_rateList[i] - _selectedRate).abs();
        if (diff < minDiff) {
          minDiff = diff;
          _selectedRateIndex = i;
        }
      }
      _selectedRate = _rateList[_selectedRateIndex];

      _initialized = true;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MortgageV0'),
        backgroundColor: const Color(0xFF3949AB),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // hide back arrow; use DONE button
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Years - Radio Buttons
            RadioGroup<int>(
              groupValue: _selectedYears,
              onChanged: (int? value) {
                setState(() {
                  _selectedYears = value!;
                });
              },
              child: Row(
                children: [
                  const SizedBox(
                    width: 80,
                    child: Text(
                      'Years',
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ),
                  ..._yearOptions.map((year) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<int>(
                          value: year,
                          activeColor: Colors.red,
                        ),
                        Text(
                          '$year',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Amount - TextField
            Row(
              children: [
                const SizedBox(
                  width: 80,
                  child: Text(
                    'Amount',
                    style: TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF3949AB)),
                      ),
                    ),
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Interest Rate - Label + selected value display
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 100,
                  child: Text(
                    'Interest Rate',
                    style: TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                ),
                Text(
                  '${_selectedRate.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3949AB),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // ListView for interest rates
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ListView.builder(
                  itemCount: _rateList.length,
                  itemBuilder: (context, index) {
                    final rate = _rateList[index];
                    final isSelected = index == _selectedRateIndex;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedRateIndex = index;
                          _selectedRate = rate;
                        });
                      },
                      child: Container(
                        color: isSelected
                            ? const Color(0xFF3949AB).withValues(alpha: 0.15)
                            : Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          '${rate.toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? const Color(0xFF3949AB)
                                : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // DONE button
            Center(
              child: ElevatedButton(
                onPressed: _onDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black87,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  'DONE',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onDone() {
    // Parse amount
    double amount = double.tryParse(_amountController.text) ?? _mortgage.getAmount();

    // Update mortgage with new values
    _mortgage.setAmount(amount);
    _mortgage.setYears(_selectedYears);
    _mortgage.setRate(_selectedRate / 100); // convert % to decimal

    // Return the updated mortgage to HomeScreen
    Navigator.pop(context, _mortgage);
  }
}
