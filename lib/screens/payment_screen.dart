import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
import 'login_screen.dart';

enum PaymentMethod {
  card,
  mobileWallet,
  inAppBalance,
  cashOnDelivery,
}

class PaymentScreen extends StatefulWidget {
  final List<Parcel> parcels;
  final double totalAmount;
  final double? batchSavings;
  final bool requiresLogin;

  const PaymentScreen({
    super.key,
    required this.parcels,
    required this.totalAmount,
    this.batchSavings,
    this.requiresLogin = false,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.card;
  final _promoCodeController = TextEditingController();
  String? _appliedPromoCode;
  double _promoDiscount = 0.0;
  bool _isProcessing = false;

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  double get _subtotal => widget.totalAmount;
  double get _batchDiscount => widget.batchSavings ?? 0.0;
  double get _promoDiscountAmount => _promoDiscount;
  double get _total => _subtotal - _batchDiscount - _promoDiscountAmount;

  void _applyPromoCode() {
    // Mock promo code validation
    if (_promoCodeController.text.toUpperCase() == 'SAVE10') {
      setState(() {
        _appliedPromoCode = _promoCodeController.text.toUpperCase();
        _promoDiscount = _subtotal * 0.1; // 10% discount
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Promo code applied!')),
      );
    } else if (_promoCodeController.text.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid promo code')),
      );
    }
  }

  Future<void> _processPayment() async {
    // Check if login is required
    if (widget.requiresLogin) {
      final loginResult = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
      
      if (loginResult != true) {
        // User didn't login, cancel payment
        return;
      }
    }

    setState(() => _isProcessing = true);

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isProcessing = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSuccessScreen(
            totalAmount: _total,
            paymentMethod: _selectedMethod,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Payment Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryRow('Subtotal', '\$${_subtotal.toStringAsFixed(2)}'),
                    if (_batchDiscount > 0) ...[
                      const SizedBox(height: 8),
                      _buildSummaryRow(
                        'Batch Discount',
                        '-\$${_batchDiscount.toStringAsFixed(2)}',
                        isDiscount: true,
                      ),
                    ],
                    if (_promoDiscountAmount > 0) ...[
                      const SizedBox(height: 8),
                      _buildSummaryRow(
                        'Promo Code Discount',
                        '-\$${_promoDiscountAmount.toStringAsFixed(2)}',
                        isDiscount: true,
                      ),
                    ],
                    const Divider(height: 24),
                    _buildSummaryRow(
                      'Total',
                      '\$${_total.toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Promo Code
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Promo Code',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _promoCodeController,
                            decoration: InputDecoration(
                              hintText: 'Enter promo code',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _applyPromoCode,
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                    if (_appliedPromoCode != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.primaryOrange,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Promo code $_appliedPromoCode applied',
                              style: TextStyle(
                                color: AppTheme.primaryOrange,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Payment Methods
            Text(
              'Payment Method',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildPaymentMethodOption(
              PaymentMethod.card,
              'Credit/Debit Card',
              Icons.credit_card,
            ),
            _buildPaymentMethodOption(
              PaymentMethod.mobileWallet,
              'Mobile Wallet',
              Icons.account_balance_wallet,
            ),
            _buildPaymentMethodOption(
              PaymentMethod.inAppBalance,
              'In-App Balance',
              Icons.account_balance,
            ),
            _buildPaymentMethodOption(
              PaymentMethod.cashOnDelivery,
              'Cash on Delivery',
              Icons.money,
            ),
            const SizedBox(height: 24),
            // Process Payment Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text('Pay \$${_total.toStringAsFixed(2)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isDiscount ? AppTheme.primaryOrange : AppTheme.textPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isDiscount ? AppTheme.primaryOrange : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodOption(
    PaymentMethod method,
    String label,
    IconData icon,
  ) {
    final isSelected = _selectedMethod == method;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = method),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppTheme.primaryOrange : AppTheme.border,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected
                ? AppTheme.primaryOrange.withOpacity(0.05)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppTheme.primaryOrange : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppTheme.primaryOrange : AppTheme.textPrimary,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryOrange,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentSuccessScreen extends StatelessWidget {
  final double totalAmount;
  final PaymentMethod paymentMethod;

  const PaymentSuccessScreen({
    super.key,
    required this.totalAmount,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primaryOrange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 60,
                  color: AppTheme.primaryOrange,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Payment Successful!',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Amount: \$${totalAmount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Method: ${_getPaymentMethodName(paymentMethod)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPaymentMethodName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.card:
        return 'Credit/Debit Card';
      case PaymentMethod.mobileWallet:
        return 'Mobile Wallet';
      case PaymentMethod.inAppBalance:
        return 'In-App Balance';
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
    }
  }
}

