import 'package:flutter/material.dart';

class AwarenessScreen extends StatelessWidget {
  const AwarenessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("E-Waste Awareness"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            /// 🔥 HEADER CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Recycle Today, Save Tomorrow 🌍",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Learn how responsible e-waste disposal protects the environment and human health.",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 📘 WHAT IS E-WASTE
            _infoCard(
              icon: Icons.devices,
              title: "What is E-Waste?",
              content:
              "E-waste refers to discarded or obsolete electronic devices such as "
                  "mobile phones, laptops, computers, batteries, chargers, TVs, "
                  "refrigerators, and other electrical equipment.",
            ),

            /// ♻️ WHY RECYCLING MATTERS
            _infoCard(
              icon: Icons.recycling,
              title: "Why is Recycling Important?",
              content:
              "E-waste contains toxic substances like lead, mercury, and cadmium. "
                  "Improper disposal can pollute soil and water. Recycling helps recover "
                  "valuable materials and reduces environmental damage.",
            ),

            /// ⚠️ EFFECTS OF IMPROPER DISPOSAL
            _infoCard(
              icon: Icons.warning,
              title: "Harmful Effects of E-Waste",
              content:
              "• Causes air, soil, and water pollution\n"
                  "• Leads to serious health issues\n"
                  "• Increases greenhouse gas emissions\n"
                  "• Wastes reusable metals and resources",
            ),

            /// 🌱 HOW YOU CAN HELP
            _infoCard(
              icon: Icons.volunteer_activism,
              title: "How You Can Help",
              content:
              "• Submit e-waste through authorized collection centers\n"
                  "• Avoid throwing electronics in regular dustbins\n"
                  "• Repair or donate usable devices\n"
                  "• Spread awareness among friends and family",
            ),

            /// 🏛️ GOVERNMENT & RESPONSIBILITY
            _infoCard(
              icon: Icons.account_balance,
              title: "Government Guidelines",
              content:
              "The Government of India promotes safe e-waste management through "
                  "authorized recyclers. Citizens are encouraged to follow official "
                  "guidelines for disposal and recycling.",
            ),

            const SizedBox(height: 20),

            /// 🌟 FOOTER MESSAGE
            Center(
              child: Text(
                "Small steps today can make a greener tomorrow 🌿",
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 REUSABLE PREMIUM CARD
  static Widget _infoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: Icon(icon, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
