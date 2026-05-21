import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_colors.dart';
import '../providers/user_provider.dart';
import '../providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../models/order.dart';
import '../repositories/order_repository.dart';
import 'address_screen.dart';
import 'orders_screen.dart';
import 'cart_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController(text: "4111 2222 3333 4444");
  final _expiryController = TextEditingController(text: "12/28");
  final _cvvController = TextEditingController(text: "321");
  final _cardHolderController = TextEditingController();
  bool _isCardSelected = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Populate card holder name from logged-in user's profile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final name = userProvider.userData?.username ??
          userProvider.authUser?.displayName ??
          userProvider.authUser?.email?.split('@').first ??
          '';
      _cardHolderController.text = name.toUpperCase();
    });
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  void _placeOrder(BuildContext context, AddressProvider addressProvider, String? userId) async {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to complete your checkout.")),
      );
      return;
    }

    if (addressProvider.addresses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add a shipping address before placing order.")),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    // Simulate payment gateway delay
    await Future.delayed(const Duration(seconds: 2));

    try {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final cartItems = cartProvider.items;

      final newOrder = OrderModel(
        id: FirebaseFirestore.instance.collection('orders').doc().id,
        userId: userId,
        totalAmount: cartProvider.total,
        createdAt: DateTime.now(),
        items: cartItems.map((ci) => OrderItem(
          productId: ci.productId,
          name: ci.title,
          quantity: ci.quantity,
          price: ci.price,
        )).toList(),
        status: 'Processing',
      );
      await OrderRepository().createOrder(newOrder);

      // Clear cart after successful order
      cartProvider.clear();

      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text("Order placed successfully!"),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OrdersScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Failed to place order: $e"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final userProvider = Provider.of<UserProvider>(context);
    final addressProvider = Provider.of<AddressProvider>(context);
    final isLoggedIn = userProvider.authUser != null;
    final userId = userProvider.authUser?.uid;

    if (isLoggedIn && !addressProvider.isLoading && addressProvider.addresses.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please add a shipping address first."),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AddressScreen()),
        );
      });
    }

    final defaultAddress = addressProvider.addresses.isNotEmpty
        ? addressProvider.addresses.firstWhere((a) => a.isDefault,
            orElse: () => addressProvider.addresses.first)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ONE MAN'),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: IconButton(
            icon: const Icon(Icons.chevron_left, size: 30),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
        ],
      ),
      body: _isProcessing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.onSurface),
                  const SizedBox(height: 24),
                  Text(
                    "PROCESSING PAYMENT...",
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Securing your items. Please do not close the app.",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: SingleChildScrollView(
                            child: _buildForms(context, isLoggedIn, defaultAddress, addressProvider),
                          ),
                        ),
                        const SizedBox(width: 48),
                        Expanded(
                          flex: 5,
                          child: SingleChildScrollView(
                            child: _buildRightSummaryPanel(context, addressProvider, userId),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      children: [
                        _buildForms(context, isLoggedIn, defaultAddress, addressProvider),
                        _buildRightSummaryPanel(context, addressProvider, userId),
                        const SizedBox(height: 120),
                      ],
                    ),
            ),
      bottomNavigationBar: isDesktop || _isProcessing
          ? null
          : _buildMobileStickyCTA(context, addressProvider, userId),
    );
  }

  Widget _buildForms(
    BuildContext context,
    bool isLoggedIn,
    dynamic defaultAddress,
    AddressProvider addressProvider,
  ) {
    final name = Provider.of<UserProvider>(context).userData?.username ??
        Provider.of<UserProvider>(context).authUser?.displayName ??
        "JULIANNE MOORE";

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFormSection(
            step: "01/03",
            title: "Shipping Address",
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isLoggedIn) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.lock_outline, size: 48, color: AppColors.onSurfaceVariant),
                        const SizedBox(height: 16),
                        const Text(
                          "CHECKOUT SECURELY",
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Please log in or sign up to continue to checkout.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (defaultAddress == null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.error.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.location_off_outlined, size: 48, color: AppColors.error),
                        const SizedBox(height: 16),
                        const Text(
                          "NO SHIPPING ADDRESS",
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "You must set a shipping address to complete checkout.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const AddressScreen()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.inverseSurface,
                            foregroundColor: AppColors.inversePrimary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("ADD SHIPPING ADDRESS"),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: AppColors.outlineVariant.withOpacity(0.3)),
                    ),
                    color: AppColors.surfaceContainerLowest,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                defaultAddress.title.toUpperCase(),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const AddressScreen()),
                                  );
                                },
                                child: const Text(
                                  "EDIT",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            name.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            defaultAddress.addressLine,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${defaultAddress.city}, ${defaultAddress.postalCode}",
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 48),
          _buildFormSection(
            step: "02/03",
            title: "Payment Method",
            content: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isCardSelected = true),
                        child: _buildPaymentMethodCard(
                          icon: Icons.credit_card,
                          title: "Credit Card",
                          subtitle: "VISA, MASTERCARD",
                          isSelected: _isCardSelected,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isCardSelected = false),
                        child: _buildPaymentMethodCard(
                          icon: Icons.account_balance_wallet_outlined,
                          title: "Digital Wallet",
                          subtitle: "APPLE PAY, PAYPAL",
                          isSelected: !_isCardSelected,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_isCardSelected) ...[
                  const SizedBox(height: 32),
                  // Premium Card Visualizer
                  _buildPremiumCreditCardVisualizer(),
                  const SizedBox(height: 32),
                  _buildTextInput(
                    "CARD NUMBER",
                    "0000 0000 0000 0000",
                    controller: _cardNumberController,
                    suffixIcon: Icons.contactless_outlined,
                    readOnly: true,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return "Required";
                      if (val.trim().replaceAll(' ', '').length < 16) {
                        return "Invalid card number";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildTextInput(
                    "CARD HOLDER",
                    "JULIANNE MOORE",
                    controller: _cardHolderController,
                    readOnly: true,
                    validator: (val) => val == null || val.trim().isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextInput(
                          "EXPIRY DATE",
                          "MM/YY",
                          controller: _expiryController,
                          readOnly: true,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return "Required";
                            if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(val.trim())) {
                              return "Use MM/YY format";
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _buildTextInput(
                          "CVV",
                          "123",
                          controller: _cvvController,
                          obscureText: true,
                          readOnly: true,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return "Required";
                            if (val.trim().length < 3) return "Invalid CVV";
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payment, color: AppColors.onSurfaceVariant),
                        const SizedBox(width: 16),
                        const Text(
                          "Apple Pay / PayPal option selected.",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCreditCardVisualizer() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _cardNumberController,
        _cardHolderController,
        _expiryController,
      ]),
      builder: (context, child) {
        String cardNum = _cardNumberController.text.isNotEmpty
            ? _cardNumberController.text
            : "•••• •••• •••• ••••";
        String cardHolder = _cardHolderController.text.isNotEmpty
            ? _cardHolderController.text.toUpperCase()
            : "CARDHOLDER NAME";
        String cardExpiry = _expiryController.text.isNotEmpty
            ? _expiryController.text
            : "MM/YY";

        return Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF2E2E2E), Color(0xFF0F0F0F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Subtle background geometric art
              Positioned(
                right: -20,
                bottom: -20,
                child: Opacity(
                  opacity: 0.05,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "ONE MAN MEMBER",
                          style: TextStyle(
                            color: Color(0xFFD4AF37), // Metallic gold
                            fontFamily: 'Manrope',
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                            fontSize: 10,
                          ),
                        ),
                        Icon(
                          Icons.contactless_outlined,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Chip
                        Container(
                          width: 40,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD4AF37),
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                            gradient: LinearGradient(
                              colors: [Color(0xFFE5C060), Color(0xFFB89735)],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      cardNum,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Courier',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "CARDHOLDER",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontFamily: 'Inter',
                                fontSize: 8,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cardHolder,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "EXPIRES",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontFamily: 'Inter',
                                fontSize: 8,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cardExpiry,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormSection({
    required String step,
    required String title,
    required Widget content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              "STEP $step",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        content,
      ],
    );
  }

  Widget _buildTextInput(
    String label,
    String hint, {
    required TextEditingController controller,
    IconData? suffixIcon,
    bool obscureText = false,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          validator: validator,
          style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AppColors.outlineVariant,
            ),
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, color: AppColors.onSurfaceVariant)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surfaceContainerLowest : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppColors.outlineVariant.withOpacity(0.5) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    letterSpacing: 1.0,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primaryDim : AppColors.outlineVariant,
                width: 2,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: isSelected
                ? Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryDim,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildRightSummaryPanel(
    BuildContext context,
    AddressProvider addressProvider,
    String? userId,
  ) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cartItems = cartProvider.items;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Order Summary",
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 32),
            // Dynamic cart items from CartProvider
            ...cartItems.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: _buildSummaryItem(
                item.title,
                "Size: ${item.size} × ${item.quantity}",
                "Rs. ${(item.price * item.quantity).toStringAsFixed(2)}",
                item.imageUrl,
              ),
            )),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildSubRow("Subtotal", "Rs. ${cartProvider.subtotal.toStringAsFixed(2)}"),
                  const SizedBox(height: 16),
                  _buildSubRow("Shipping", "Complimentary"),
                  const SizedBox(height: 16),
                  _buildSubRow("Tax (8.5%)", "Rs. ${cartProvider.tax.toStringAsFixed(2)}"),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        "Rs. ${cartProvider.total.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (MediaQuery.of(context).size.width >= 1024)
              ElevatedButton(
                onPressed: () => _placeOrder(context, addressProvider, userId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.inverseSurface,
                  foregroundColor: AppColors.inversePrimary,
                  minimumSize: const Size.fromHeight(64),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text(
                  "PLACE ORDER",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                "By placing your order, you agree to ONE MAN's\nTerms of Service and Privacy Policy.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  color: AppColors.onSurfaceVariant,
                  letterSpacing: 1.5,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String title,
    String subtitle,
    String price,
    String imgUrl,
  ) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: NetworkImage(imgUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                price,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Text(
          val,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileStickyCTA(
    BuildContext context,
    AddressProvider addressProvider,
    String? userId,
  ) {
    final cartProvider = Provider.of<CartProvider>(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "TOTAL AMOUNT",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                "Rs. ${cartProvider.total.toStringAsFixed(2)}",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _placeOrder(context, addressProvider, userId),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.inverseSurface,
              foregroundColor: AppColors.inversePrimary,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text(
              "CONFIRM AND PAY",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
