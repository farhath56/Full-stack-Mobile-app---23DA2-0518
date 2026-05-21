import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/user_provider.dart';
import '../repositories/order_repository.dart';
import '../models/order.dart';
import 'order_details_screen.dart';
import 'main_navigation_scaffold.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userId = userProvider.authUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ONE MAN'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainNavigationScaffold()),
              (route) => false,
            );
          },
        ),
      ),
      body: userId == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.onSurfaceVariant),
                  const SizedBox(height: 24),
                  const Text(
                    "PLEASE LOG IN",
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Log in to view your order history.",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : StreamBuilder<List<OrderModel>>(
              stream: OrderRepository().getUserOrders(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.onSurface),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        "Error loading orders: ${snapshot.error}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                final orders = snapshot.data ?? [];
                if (orders.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.onSurfaceVariant),
                          const SizedBox(height: 24),
                          const Text(
                            "NO ORDERS YET",
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Your order history is empty. Start shopping to place an order.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const MainNavigationScaffold()),
                                (route) => false,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.inverseSurface,
                              foregroundColor: AppColors.inversePrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text("CONTINUE SHOPPING"),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  itemCount: orders.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 32.0),
                        child: Text(
                          "MY ORDERS",
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.0,
                            color: AppColors.onSurface,
                          ),
                        ),
                      );
                    }

                    final order = orders[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: _buildOrderCard(context, order),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final bool isDelivered = order.status.toLowerCase() == 'delivered';
    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final otherItemsCount = order.items.length - 1;

    String subtitleText = "";
    if (firstItem != null) {
      subtitleText = "Qty: ${firstItem.quantity}";
      if (otherItemsCount > 0) {
        subtitleText += " (+ $otherItemsCount more ${otherItemsCount == 1 ? 'item' : 'items'})";
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ORDER #${order.id.substring(0, 8).toUpperCase()}",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDelivered
                      ? Colors.green.withOpacity(0.1)
                      : AppColors.onSurface.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: isDelivered
                        ? Colors.green
                        : AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (firstItem != null)
            Row(
              children: [
                Container(
                  width: 80,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(_getProductImageUrl(firstItem.productId)),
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
                        firstItem.name,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitleText,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Rs. ${order.totalAmount.toStringAsFixed(2)}",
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
            ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderDetailsScreen(order: order),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              side: BorderSide(
                color: AppColors.outlineVariant.withOpacity(0.5),
              ),
            ),
            child: Text(
              "VIEW DETAILS",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getProductImageUrl(String productId) {
    if (productId == 'structured_wool_coat') {
      return 'https://lh3.googleusercontent.com/aida-public/AB6AXuAYb-c4QA2F91s_5FGZra3KpCVB8afDyNPYYoBFxhKDkPLjjPuvhJgMcIBwK4-KPpI6xFGTXuAL_PKfeBbVhR8kf4WF3hWmSUlQV1hV-XP7NDKB3klYW2c6jQnV_41VWcXZJP8Tm2YUdykwfCwCiBspnSLccULMbljd2ndr1Sd0eSAMgjrDNUw-adyHOv9Iuh9ZDsOiHAllXqRmSfowWZ-wfrTs4sLQG9-hug2TfJmPEBLW4uLQ18TsT1OTIREYG4eP9zggoCDIJ4g';
    } else if (productId == 'noire_shoulder_bag') {
      return 'https://lh3.googleusercontent.com/aida-public/AB6AXuAytq0EC3TA0UMzEWRyzStvhUefnYdP-rI4RoJHhQr97vdVITiuU6Nt5XRhUts2lr5lt5o_YXyoB5PIHxqwIq8PbV3pzCsHsT-N-vOLGCu2JQo8v_zTG0IY0ExL6V-yelypC8wm5a-m1O-lhJQzYLThTQfP6WxtLK52dSX2GcMHBbmxUTRO6BkrW1QHkfqwo8olcTMkHoqiJu4lWanhvQrv1SCweKSr6-Tc29-cH58zXL_PPggV520I0O4-BJ8x6Y1pNlLbigNdp7U';
    }
    return 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?q=80&w=600';
  }
}
