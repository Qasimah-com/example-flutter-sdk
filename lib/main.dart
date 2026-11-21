import 'package:flutter/material.dart';
import 'package:qasimha_checkout/qasimha_checkout.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qasimha Checkout',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0F6E56)),
      home: const CheckoutPage(),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const String _returnUrl = 'qasimha-example://checkout/return';

  final _paymentUrl = TextEditingController();
  final _success = TextEditingController(text: _returnUrl);
  final _failure = TextEditingController(text: _returnUrl);
  final _cancel = TextEditingController(text: _returnUrl);
  final _amount = TextEditingController(text: '1200');
  final _publicKey = TextEditingController();

  Presentation _presentation = Presentation.systemBrowser;
  String _language = 'ar';
  bool _busy = false;
  String? _outcome;
  double _promoAmount = 1200;
  String _promoKey = '';

  @override
  void dispose() {
    for (final c in [
      _paymentUrl,
      _success,
      _failure,
      _cancel,
      _amount,
      _publicKey,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pay() async {
    final paymentUrl = Uri.tryParse(_paymentUrl.text.trim());
    final success = Uri.tryParse(_success.text.trim());
    final failure = Uri.tryParse(_failure.text.trim());
    final cancel = Uri.tryParse(_cancel.text.trim());
    if (paymentUrl == null ||
        success == null ||
        failure == null ||
        cancel == null) {
      setState(() => _outcome = 'Enter valid URLs.');
      return;
    }
    setState(() {
      _busy = true;
      _outcome = null;
    });
    String outcome;
    try {
      final result = await QasimhaCheckout.start(
        CheckoutOptions(
          paymentUrl: paymentUrl,
          merchantUrl: MerchantUrl(
            success: success,
            failure: failure,
            cancel: cancel,
          ),
          presentation: _presentation,
          language: _language,
        ),
      );
      outcome = switch (result) {
        CheckoutSuccess(:final orderId, :final orderReferenceId) =>
          'Success: order $orderId (reference ${orderReferenceId ?? '-'}).\n'
              'Confirm the order on your server before treating it as paid.',
        CheckoutFailure(:final status, :final orderId) =>
          'Failure: $status (order ${orderId ?? '-'}).',
        CheckoutCancelled(:final orderId) =>
          'Cancelled (order ${orderId ?? '-'}).',
      };
    } on ArgumentError catch (e) {
      outcome = 'Invalid options: ${e.message}';
    } on CheckoutException catch (e) {
      outcome = 'Could not open the checkout: ${e.code}';
    } on StateError catch (e) {
      outcome = e.message;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _outcome = outcome;
    });
  }

  void _refreshPromo() {
    setState(() {
      _promoAmount = double.tryParse(_amount.text.trim()) ?? 0;
      _promoKey = _publicKey.text.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Qasimha Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Checkout', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _paymentUrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'paymentUrl from your server',
              hintText: 'https://…/pay/…',
            ),
          ),
          TextField(
            controller: _success,
            decoration: const InputDecoration(labelText: 'merchantUrl.success'),
          ),
          TextField(
            controller: _failure,
            decoration: const InputDecoration(labelText: 'merchantUrl.failure'),
          ),
          TextField(
            controller: _cancel,
            decoration: const InputDecoration(labelText: 'merchantUrl.cancel'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Presentation>(
            initialValue: _presentation,
            decoration: const InputDecoration(labelText: 'Presentation'),
            items: const [
              DropdownMenuItem(
                value: Presentation.systemBrowser,
                child: Text('System browser sheet'),
              ),
              DropdownMenuItem(
                value: Presentation.webAuthenticationSession,
                child: Text('Web authentication session'),
              ),
            ],
            onChanged: (v) =>
                setState(() => _presentation = v ?? _presentation),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {_language},
            onSelectionChanged: (s) => setState(() => _language = s.first),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _pay,
            child: const Text('Pay with Qasimha'),
          ),
          if (_outcome != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_outcome!),
              ),
            ),
          ],
          const Divider(height: 40),
          Text('Promo', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          TextField(
            controller: _publicKey,
            decoration: const InputDecoration(
              labelText: 'Publishable key',
              hintText: 'pk_test_…',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _refreshPromo,
            child: const Text('Show promo'),
          ),
          const SizedBox(height: 12),
          QasimhaPromo(
            amount: _promoAmount,
            publicKey: _promoKey,
            lang: _language,
          ),
        ],
      ),
    );
  }
}
