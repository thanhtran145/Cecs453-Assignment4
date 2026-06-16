import 'package:flutter/material.dart';
import 'mortgage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Mortgage mortgage = Mortgage();
  bool _termsChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MortgageV0'),
        backgroundColor: const Color(0xFF3949AB),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Amount', mortgage.getFormattedAmount()),
            _buildDivider(),
            _buildInfoRow('Years', '${mortgage.getYears()}'),
            _buildDivider(),
            _buildInfoRow('Interest Rate', '${(mortgage.getRate() * 100).toStringAsFixed(2)}%'),
            _buildDivider(),
            _buildInfoRow('Monthly Payment', mortgage.formattedMonthlyPayment()),
            _buildDivider(),
            _buildInfoRow('Total Payment', mortgage.formattedTotalPayment()),
            _buildDivider(),

            // Terms and Conditions Checkbox
            Row(
              children: [
                Checkbox(
                  value: _termsChecked,
                  activeColor: const Color(0xFF3949AB),
                  onChanged: (bool? value) {
                    if (value == true) {
                      _showTermsDialog();
                    } else {
                      setState(() {
                        _termsChecked = false;
                      });
                    }
                  },
                ),
                const Text(
                  'Terms and Conditions',
                  style: TextStyle(fontSize: 15),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // MODIFY DATA button
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  // Navigate to modify screen and wait for result
                  final result = await Navigator.pushNamed(
                    context,
                    '/modify',
                    arguments: mortgage,
                  );
                  if (result != null && result is Mortgage) {
                    setState(() {
                      mortgage = result;
                      _termsChecked = false;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black87,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  'MODIFY DATA',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 0.5, color: Colors.grey);
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Terms and Conditions'),
          content: const SingleChildScrollView(
            child: Text(
              'By using this mortgage calculator, you agree to the following:\n\n'
              '1. The calculations provided are estimates only and should not be '
              'considered financial advice.\n\n'
              '2. Actual mortgage payments may vary based on lender terms, '
              'credit scores, and other financial factors.\n\n'
              '3. Interest rates are subject to change without notice.\n\n'
              '4. We are not responsible for any financial decisions made based '
              'on these calculations.\n\n'
              'Do you accept these terms and conditions?',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _termsChecked = false;
                });
              },
              child: const Text('DECLINE'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _termsChecked = true;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3949AB),
                foregroundColor: Colors.white,
              ),
              child: const Text('ACCEPT'),
            ),
          ],
        );
      },
    );
  }
}
