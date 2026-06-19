import 'package:flutter/material.dart';
import 'package:freedom_pay/freedom_pay.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Freedom Pay Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF00A72E),
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00A72E),
          secondary: Color(0xFF00C853),
          surface: Color(0xFF1E1E1E),
          background: Color(0xFF121212),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E1E1E),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const CheckoutPage(),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> with SingleTickerProviderStateMixin {
  final _freedomPay = const FreedomPay();
  
  // Controllers for config fields
  final _merchantIdController = TextEditingController(text: '542615'); // Test Merchant ID
  final _secretKeyController = TextEditingController(text: 'your_secret_key');
  FreedomPayRegion _selectedRegion = FreedomPayRegion.kz;
  
  // Payment Request Parameters
  double _amount = 1500.0;
  String _currency = 'KZT';
  String _orderId = 'ORDER-${DateTime.now().millisecondsSinceEpoch}';
  String _userId = 'USER-777';
  String _description = 'Freedom Premium Subscription';
  bool _testingMode = true;
  bool _autoClearing = true;
  
  // Contact details
  final _emailController = TextEditingController(text: 'customer@example.com');
  final _phoneController = TextEditingController(text: '+77771234567');

  FreedomPayResult? _paymentResult;
  bool _isLoading = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _merchantIdController.dispose();
    _secretKeyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (_merchantIdController.text.isEmpty || _secretKeyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Merchant ID and Secret Key')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _paymentResult = null;
    });

    try {
      // 1. Initialize SDK
      await _freedomPay.initialize(
        merchantId: _merchantIdController.text.trim(),
        secretKey: _secretKeyController.text.trim(),
        region: _selectedRegion,
      );

      // 2. Build payment request
      final request = FreedomPayPaymentRequest(
        amount: _amount,
        currency: _currency,
        orderId: _orderId,
        userId: _userId,
        description: _description,
        testingMode: _testingMode,
        autoClearing: _autoClearing,
        userEmail: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        userPhone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      );

      // 3. Start Native Payment Flow
      final result = await _freedomPay.startPayment(request: request);

      setState(() {
        _paymentResult = result;
        // Generate new order ID for subsequent test
        _orderId = 'ORDER-${DateTime.now().millisecondsSinceEpoch}';
      });
    } catch (e) {
      setState(() {
        _paymentResult = FreedomPayResult(
          status: FreedomPayResultStatus.failed,
          error: e.toString(),
        );
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FREEDOM PAY',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: Color(0xFF00A72E),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCartSummary(),
              const SizedBox(height: 24),
              _buildSettingsCard(),
              const SizedBox(height: 24),
              _buildCustomerCard(),
              const SizedBox(height: 24),
              if (_paymentResult != null) ...[
                _buildResultCard(),
                const SizedBox(height: 24),
              ],
              _buildPayButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartSummary() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A1E), Color(0xFF121212)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00A72E).withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _description,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.shopping_bag_outlined, color: Color(0xFF00A72E)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Order: $_orderId',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const Divider(height: 32, color: Colors.grey),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              Text(
                '$_amount $_currency',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00C853),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Merchant Credentials',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _merchantIdController,
              decoration: const InputDecoration(
                labelText: 'Merchant ID',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.store),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _secretKeyController,
              decoration: const InputDecoration(
                labelText: 'Secret Key',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<FreedomPayRegion>(
              value: _selectedRegion,
              decoration: const InputDecoration(
                labelText: 'Gateway Region',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.public),
              ),
              items: FreedomPayRegion.values.map((region) {
                return DropdownMenuItem(
                  value: region,
                  child: Text(region.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedRegion = val;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Customer Contact Info',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'User Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'User Phone',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final res = _paymentResult!;
    Color color;
    IconData icon;
    String title;

    switch (res.status) {
      case FreedomPayResultStatus.success:
        color = const Color(0xFF00C853);
        icon = Icons.check_circle_outline;
        title = 'Payment Successful';
        break;
      case FreedomPayResultStatus.failed:
        color = Colors.redAccent;
        icon = Icons.error_outline;
        title = 'Payment Failed';
        break;
      case FreedomPayResultStatus.cancelled:
        color = Colors.orangeAccent;
        icon = Icons.cancel_outlined;
        title = 'Payment Cancelled';
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          if (res.transactionId != null) ...[
            const SizedBox(height: 12),
            Text(
              'Transaction ID: ${res.transactionId}',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ],
          if (res.error != null) ...[
            const SizedBox(height: 8),
            Text(
              'Error Details: ${res.error}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPayButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF00A72E), Color(0xFF00C853)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00A72E).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _processPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'PAY NOW',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
