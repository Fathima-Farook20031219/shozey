import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/firebase_config.dart';
import 'order_history_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _phoneController = TextEditingController();
  
  // Add FocusNodes for better focus management
  late final FocusNode _nameFocus;
  late final FocusNode _addressFocus;
  late final FocusNode _cityFocus;
  late final FocusNode _postalCodeFocus;
  late final FocusNode _phoneFocus;
  
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    print('[CheckoutScreen] initState - controllers initialized');
    _nameFocus = FocusNode();
    _addressFocus = FocusNode();
    _cityFocus = FocusNode();
    _postalCodeFocus = FocusNode();
    _phoneFocus = FocusNode();
  }

  @override
  void dispose() {
    print('[CheckoutScreen] dispose - cleaning up controllers and focus nodes');
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    _phoneController.dispose();
    
    _nameFocus.dispose();
    _addressFocus.dispose();
    _cityFocus.dispose();
    _postalCodeFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    print('[CheckoutScreen] _placeOrder called');
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final currentUser = AuthService().currentUser;

    print('Firebase apps: ${Firebase.apps.map((app) => app.name).join(', ')}');
    print('Firebase project: ${Firebase.app().options.projectId}');
    print('Current Auth user: uid=${currentUser?.uid}, email=${currentUser?.email}');

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login before placing an order.')),
      );
      Navigator.pushNamed(context, '/login');
      return;
    }

    if (!FirebaseConfig.initialized) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Firebase is not initialized on this platform. Please run on Android/iOS or configure Firebase for Windows.',
          ),
        ),
      );
      setState(() {
        _isPlacingOrder = false;
      });
      return;
    }

    if (cartProvider.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty. Add items before checking out.')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isPlacingOrder = true;
    });

    try {
      await FirestoreService().placeOrder(
        userId: currentUser.uid,
        userEmail: currentUser.email ?? '',
        customerName: _nameController.text.trim(),
        total: cartProvider.totalAmount + 5,
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        phone: _phoneController.text.trim(),
        items: cartProvider.cartItems,
      );
      print('Order placed successfully via FirestoreService');
      
      if (FirestoreService().usedOrderFallback) {
        print('WARNING: Order saved locally due to Firestore error: ${FirestoreService().orderErrorMessage}');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order saved locally. Firestore error: ${FirestoreService().orderErrorMessage}')),
        );
      } else {
        print('Order successfully saved to Firestore');
      }
      cartProvider.clearCart();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully.')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $error')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isPlacingOrder = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('[CheckoutScreen] build - rebuilding');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      resizeToAvoidBottomInset: true,
      body: _buildCheckoutForm(),
    );
  }

  Widget _buildCheckoutForm() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.disabled,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delivery Address',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              focusNode: _nameFocus,
              autofocus: false,
              textInputAction: TextInputAction.next,
              enableSuggestions: true,
              autocorrect: false,
              maxLines: 1,
              decoration: InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_addressFocus);
              },
              validator: (value) =>
                  value?.isEmpty == true ? 'Enter your name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              focusNode: _addressFocus,
              autofocus: false,
              textInputAction: TextInputAction.next,
              enableSuggestions: true,
              autocorrect: false,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Street Address',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_cityFocus);
              },
              validator: (value) =>
                  value?.isEmpty == true ? 'Enter address' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cityController,
              focusNode: _cityFocus,
              autofocus: false,
              textInputAction: TextInputAction.next,
              enableSuggestions: true,
              autocorrect: false,
              maxLines: 1,
              decoration: InputDecoration(
                labelText: 'City',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_postalCodeFocus);
              },
              validator: (value) => value?.isEmpty == true ? 'Enter city' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _postalCodeController,
              focusNode: _postalCodeFocus,
              autofocus: false,
              textInputAction: TextInputAction.next,
              enableSuggestions: false,
              autocorrect: false,
              maxLines: 1,
              decoration: InputDecoration(
                labelText: 'Postal Code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_phoneFocus);
              },
              validator: (value) =>
                  value?.isEmpty == true ? 'Enter postal code' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              focusNode: _phoneFocus,
              autofocus: false,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.phone,
              enableSuggestions: false,
              autocorrect: false,
              maxLines: 1,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onFieldSubmitted: (_) {
                FocusScope.of(context).unfocus();
              },
              validator: (value) =>
                  value?.isEmpty == true ? 'Enter phone number' : null,
            ),
            const SizedBox(height: 24),
            _buildOrderSummary(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isPlacingOrder ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isPlacingOrder
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Proceed Checkout',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal'),
                  Text('\$${cartProvider.totalAmount.toStringAsFixed(2)}'),
                ],
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Shipping'),
                  Text('\$5.00'),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    '\$${(cartProvider.totalAmount + 5).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
