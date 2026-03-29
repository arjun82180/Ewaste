import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

import 'add_ewaste.dart';
import 'ewaste_list.dart';
import 'pickup_request.dart';
import 'pickup_status.dart';
import 'reward_screen.dart';
import '../profile/profile_screen.dart';
import 'awareness_screen.dart';
import 'nearby_centers.dart';
import 'settings_screen.dart';
import 'notification_screen.dart';

class FinalDashboard extends StatefulWidget {
  const FinalDashboard({super.key});

  @override
  State<FinalDashboard> createState() => _FinalDashboardState();
}

class _FinalDashboardState extends State<FinalDashboard> {
  final user = FirebaseAuth.instance.currentUser;
  final player = AudioPlayer();
  StreamSubscription? _notificationSub;

  @override
  void initState() {
    super.initState();
    _listenNotifications();
  }

  /// 🔔 REALTIME NOTIFICATION LISTENER
  void _listenNotifications() {
    _notificationSub = FirebaseFirestore.instance
        .collection("notifications")
        .where("userId", isEqualTo: user!.uid)
        .where("read", isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docChanges.isNotEmpty) {
        final change = snapshot.docChanges.first;
        if (change.type == DocumentChangeType.added) {
          _playNotify();
        }
      }
    });
  }

  /// 🔊 SOUND + 📳 VIBRATION
  Future<void> _playNotify() async {
    await player.play(AssetSource("sounds/notify.mp3"));
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            /// 🔝 TOP HEADER
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.recycling, color: Colors.white),
                ),
                const SizedBox(width: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hi, ${user?.displayName ?? "User"} 👋",
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      "Recycle smart • Earn rewards ♻️",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                const Spacer(),

                /// 🔔 NOTIFICATION WITH BADGE
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("notifications")
                      .where("userId", isEqualTo: user!.uid)
                      .where("read", isEqualTo: false)
                      .snapshots(),
                  builder: (context, snap) {
                    int count = snap.hasData ? snap.data!.docs.length : 0;

                    return Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                  const NotificationScreen()),
                            );
                          },
                        ),
                        if (count > 0)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                "$count",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10),
                              ),
                            ),
                          )
                      ],
                    );
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ⭐ FEATURED CARD
            _featuredCard(
              context,
              title: "Schedule Pickup",
              subtitle: "Get +50 points per item",
              icon: Icons.local_shipping,
              color: Colors.green,
              screen: const AddPickupRequestScreen(),
            ),

            const SizedBox(height: 24),

            _sectionTitle("Quick Actions"),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _smallCard(
                    context,
                    title: "Add E-Waste",
                    icon: Icons.add_circle_outline,
                    color: Colors.teal,
                    screen: AddEwasteScreen(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _smallCard(
                    context,
                    title: "My E-Waste",
                    icon: Icons.list_alt,
                    color: Colors.blue,
                    screen: EwasteList(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _sectionTitle("Pickup & Tracking"),
            const SizedBox(height: 12),

            _wideTile(
              context,
              title: "Pickup Status",
              subtitle: "Track your request",
              icon: Icons.timeline,
              color: Colors.purple,
              screen: const PickupStatusScreen(),
            ),

            _wideTile(
              context,
              title: "Nearby Centers",
              subtitle: "Drop e-waste nearby",
              icon: Icons.map,
              color: Colors.orange,
              screen: const NearbyCentersScreen(),
            ),

            const SizedBox(height: 24),

            _sectionTitle("Rewards & Awareness"),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _smallCard(
                    context,
                    title: "Rewards",
                    icon: Icons.emoji_events,
                    color: Colors.amber,
                    screen: const RewardsScreen(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _smallCard(
                    context,
                    title: "Awareness",
                    icon: Icons.info_outline,
                    color: Colors.indigo,
                    screen: const AwarenessScreen(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle("Others"),
            const SizedBox(height: 12),

            _wideTile(
              context,
              title: "Settings",
              subtitle: "Language, notifications",
              icon: Icons.settings,
              color: Colors.grey,
              screen: const SettingsScreen(),
            ),
          ],
        ),
      ),
    );
  }

  /// ---------- UI HELPERS (UNCHANGED) ----------

  Widget _featuredCard(BuildContext context,
      {required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required Widget screen}) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient:
          LinearGradient(colors: [color, color.withOpacity(0.7)]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    Text(subtitle,
                        style: const TextStyle(color: Colors.white70)),
                  ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallCard(BuildContext context,
      {required String title,
        required IconData icon,
        required Color color,
        required Widget screen}) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6)
          ],
        ),
        child: Column(children: [
          CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color)),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _wideTile(BuildContext context,
      {required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required Widget screen}) {
    return InkWell(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color)),
          title:
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
}
