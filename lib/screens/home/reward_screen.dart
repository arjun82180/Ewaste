import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'badges_grid_screen.dart';
import '../utils/badge_helper.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  static const int minimumWithdrawPoints = 1000;

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int loadingIndex = -1;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Green Rewards"),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;

          final int available = data?["points"] ?? 0;
          final int redeemed = data?["redeemedPoints"] ?? 0;
          final int total = available + redeemed;

          final badge = getBadge(total);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// 🏆 WALLET (SAME UI)
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      children: [
                        const Icon(Icons.eco,
                            size: 60, color: Colors.green),
                        const SizedBox(height: 10),
                        const Text(
                          "Green Wallet",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                          children: [
                            _pointsBox(
                              label: "Total Earned",
                              value: total,
                              color: Colors.green,
                            ),
                            _pointsBox(
                              label: "Redeemed",
                              value: redeemed,
                              color: Colors.orange,
                            ),
                            _pointsBox(
                              label: "Available",
                              value: available,
                              color: Colors.blue,
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),
                        Text(badge,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),

                        const SizedBox(height: 18),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.emoji_events),
                            label: const Text("View My Badges"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BadgesGridScreen(
                                    userPoints: total,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                /// 🎁 GIFT STORE
                const Text("🎁 Gift Store",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Text("Minimum withdrawal: 1000 points",
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 14),

                // 🔹GIFTS
                _giftCard(index: 0, title: "₹500 Amazon Voucher", subtitle: "Online shopping", icon: Icons.shopping_cart, color: Colors.orange, cost: 1000, isVoucher: true, availablePoints: available),
                _giftCard(index: 1, title: "Mobile Recharge ₹749", subtitle: "Daily mobile usage", icon: Icons.phone_android, color: Colors.blue, cost: 1500, isVoucher: true, availablePoints: available),
                _giftCard(index: 2, title: "Steel Water Bottle", subtitle: "Eco-friendly daily use", icon: Icons.water_drop, color: Colors.teal, cost: 2000, isVoucher: false, availablePoints: available),
                _giftCard(index: 3, title: "Cloth Grocery Bag Set", subtitle: "Plastic-free lifestyle", icon: Icons.shopping_bag, color: Colors.green, cost: 2500, isVoucher: false, availablePoints: available),
                _giftCard(index: 4, title: "₹1000 Flipkart Voucher", subtitle: "Online shopping", icon: Icons.shopping_cart, color: Colors.indigo, cost: 2000, isVoucher: true, availablePoints: available),
                _giftCard(index: 5, title: "Bluetooth Earphones", subtitle: "Wireless music", icon: Icons.headphones, color: Colors.deepPurple, cost: 3500, isVoucher: false, availablePoints: available),
                _giftCard(index: 6, title: "₹1500 Amazon Voucher", subtitle: "Big savings", icon: Icons.card_giftcard, color: Colors.orange, cost: 3000, isVoucher: true, availablePoints: available),
                _giftCard(index: 7, title: "Plant Sapling", subtitle: "Grow green", icon: Icons.park, color: Colors.green, cost: 1200, isVoucher: false, availablePoints: available),
                _giftCard(index: 8, title: "Eco-Friendly Notebook", subtitle: "Recycled paper", icon: Icons.book, color: Colors.brown, cost: 1800, isVoucher: false, availablePoints: available),
                _giftCard(index: 9, title: "₹2500 Amazon Voucher", subtitle: "Mega shopping", icon: Icons.redeem, color: Colors.red, cost: 5000, isVoucher: true, availablePoints: available),
                _giftCard(index: 10, title: "Solar Power Bank", subtitle: "Green energy", icon: Icons.battery_charging_full, color: Colors.teal, cost: 4500, isVoucher: false, availablePoints: available),
                _giftCard(index: 11, title: "Reusable Coffee Mug", subtitle: "Plastic free", icon: Icons.coffee, color: Colors.brown, cost: 2200, isVoucher: false, availablePoints: available),
                _giftCard(index: 12, title: "₹5000 Amazon Voucher", subtitle: "Premium reward", icon: Icons.workspace_premium, color: Colors.amber, cost: 10000, isVoucher: true, availablePoints: available),
                _giftCard(index: 13, title: "Cotton T-Shirt", subtitle: "Eco fashion", icon: Icons.checkroom, color: Colors.blueGrey, cost: 4000, isVoucher: false, availablePoints: available),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🔢 POINT BOX
  Widget _pointsBox({
    required String label,
    required int value,
    required Color color,
  }) {
    return Column(
      children: [
        Text("$value",
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  /// 🎁 GIFT CARD (UI SAME)
  Widget _giftCard({
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required int cost,
    required bool isVoucher,
    required int availablePoints,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 6),
                  Text("$cost points required",
                      style: const TextStyle(
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: loadingIndex == index
                  ? null
                  : () => _handleRedeem(
                index,
                title,
                cost,
                isVoucher,
                availablePoints,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: loadingIndex == index
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text("Redeem"),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 REDEEM HANDLER
  Future<void> _handleRedeem(
      int index,
      String title,
      int cost,
      bool isVoucher,
      int availablePoints,
      ) async {
    if (availablePoints < cost ||
        availablePoints < RewardsScreen.minimumWithdrawPoints) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Insufficient points")),
      );
      return;
    }

    setState(() => loadingIndex = index);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final batch = FirebaseFirestore.instance.batch();

      final userRef =
      FirebaseFirestore.instance.collection("users").doc(uid);

      batch.update(userRef, {
        "points": FieldValue.increment(-cost),
        "redeemedPoints": FieldValue.increment(cost),
      });

      String? voucherCode;

      if (isVoucher) {
        voucherCode = generateVoucherCode();
        final voucherRef =
        FirebaseFirestore.instance.collection("vouchers").doc();

        batch.set(voucherRef, {
          "userId": uid,
          "rewardTitle": title,
          "voucherCode": voucherCode,
          "pointsUsed": cost,
          "status": "unused",
          "redeemedAt": FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      if (!mounted) return;

      if (isVoucher) {
        showVoucherSuccess(context, title, voucherCode!);
      } else {
        showGiftSuccess(context, title);
      }
    } finally {
      if (mounted) setState(() => loadingIndex = -1);
    }
  }
}

/// 🎟️ COUPON CODE
String generateVoucherCode() {
  const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  final time = DateTime.now().millisecondsSinceEpoch;
  return "GREEN-" +
      List.generate(8, (i) => chars[(time + i) % chars.length]).join();
}

/// 🎉 VOUCHER POPUP
void showVoucherSuccess(
    BuildContext context, String title, String code) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Voucher Generated 🎉"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title),
          const SizedBox(height: 12),
          SelectableText(
            code,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Done"))
      ],
    ),
  );
}

/// 🎁 GIFT POPUP
void showGiftSuccess(BuildContext context, String title) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Redeemed Successfully 🎉"),
      content: Text(
        "$title has been redeemed successfully.\nOur team will contact you soon.",
        textAlign: TextAlign.center,
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"))
      ],
    ),
  );
}
