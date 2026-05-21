import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../models/order.dart';
import '../providers/address_provider.dart';
import '../providers/user_provider.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsScreen({super.key, required this.order});

  String _formatDate(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${months[dt.month - 1]} ${dt.day}, ${dt.year}";
  }

  String _getProductImageUrl(String productId) {
    if (productId == 'structured_wool_coat') {
      return 'https://lh3.googleusercontent.com/aida-public/AB6AXuAYb-c4QA2F91s_5FGZra3KpCVB8afDyNPYYoBFxhKDkPLjjPuvhJgMcIBwK4-KPpI6xFGTXuAL_PKfeBbVhR8kf4WF3hWmSUlQV1hV-XP7NDKB3klYW2c6jQnV_41VWcXZJP8Tm2YUdykwfCwCiBspnSLccULMbljd2ndr1Sd0eSAMgjrDNUw-adyHOv9Iuh9ZDsOiHAllXqRmSfowWZ-wfrTs4sLQG9-hug2TfJmPEBLW4uLQ18TsT1OTIREYG4eP9zggoCDIJ4g';
    } else if (productId == 'noire_shoulder_bag') {
      return 'https://lh3.googleusercontent.com/aida-public/AB6AXuAytq0EC3TA0UMzEWRyzStvhUefnYdP-rI4RoJHhQr97vdVITiuU6Nt5XRhUts2lr5lt5o_YXyoB5PIHxqwIq8PbV3pzCsHsT-N-vOLGCu2JQo8v_zTG0IY0ExL6V-yelypC8wm5a-m1O-lhJQzYLThTQfP6WxtLK52dSX2GcMHBbmxUTRO6BkrW1QHkfqwo8olcTMkHoqiJu4lWanhvQrv1SCweKSr6-Tc29-cH58zXL_PPggV520I0O4-BJ8x6Y1pNlLbigNdp7U';
    }
    return 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?q=80&w=600';
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    
    final defaultAddress = addressProvider.addresses.isNotEmpty
        ? addressProvider.addresses.firstWhere((a) => a.isDefault,
            orElse: () => addressProvider.addresses.first)
        : null;

    final userName = userProvider.userData?.username ??
        userProvider.authUser?.displayName ??
        "JULIANNE MOORE";

    final isDelivered = order.status.toLowerCase() == 'delivered';

    return Scaffold(
      appBar: AppBar(
        title: const Text('ORDER DETAILS'),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: IconButton(
            icon: const Icon(Icons.chevron_left, size: 30),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        children: [
          // Order ID & Status Banner
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ORDER #${order.id.substring(0, 8).toUpperCase()}",
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDelivered ? Colors.green.withOpacity(0.1) : AppColors.onSurface.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        order.status.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          color: isDelivered ? Colors.green : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "Placed on ${_formatDate(order.createdAt)}",
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Items Title
          const Text(
            "ITEMS",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          // Itemized Breakdown
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(_getProductImageUrl(item.productId)),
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
                        item.name,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Qty: ${item.quantity}",
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "Rs. ${(item.price * item.quantity).toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )),

          const Divider(height: 48),

          // Pricing Summary
          _buildSummaryRow("Subtotal", "Rs. ${(order.totalAmount / 1.08).toStringAsFixed(2)}"),
          const SizedBox(height: 12),
          _buildSummaryRow("Shipping", "Free"),
          const SizedBox(height: 12),
          _buildSummaryRow("Estimated Tax (8%)", "Rs. ${(order.totalAmount - (order.totalAmount / 1.08)).toStringAsFixed(2)}"),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "TOTAL PRICE",
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                "Rs. ${order.totalAmount.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const Divider(height: 48),

          // Shipping Address Card
          const Text(
            "DELIVERY ADDRESS",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (defaultAddress != null)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    defaultAddress.title.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userName,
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
            )
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
              ),
              child: const Text(
                "No shipping address details found for this order.",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),

          const SizedBox(height: 40),

          // Payment Card Visualizer (Sleek Static credit card widget)
          const Text(
            "PAYMENT DETAILS",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _buildStaticLuxuryCreditCard(),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStaticLuxuryCreditCard() {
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
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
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
                        color: Color(0xFFD4AF37),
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
                const Text(
                  "4111 2222 3333 4444",
                  style: TextStyle(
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
                        const Text(
                          "JULIANNE MOORE",
                          style: TextStyle(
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
                        const Text(
                          "12/28",
                          style: TextStyle(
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
  }
}
