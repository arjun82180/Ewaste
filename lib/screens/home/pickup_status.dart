import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PickupStatusScreen extends StatelessWidget {
  const PickupStatusScreen({super.key});

  /// 🔁 STATUS PARSER
  int _getStatus(dynamic status) {
    if (status is int) return status;
    if (status is String) {
      switch (status.toLowerCase()) {
        case "pending":
          return 0;
        case "approved":
          return 1;
        case "out for pickup":
          return 2;
        case "completed":
          return 3;
      }
    }
    return 0;
  }

  String _statusText(int status) {
    switch (status) {
      case 0:
        return "Pending";
      case 1:
        return "Approved";
      case 2:
        return "Out for Pickup";
      case 3:
        return "Completed";
      default:
        return "Unknown";
    }
  }

  Color _statusColor(int status) {
    switch (status) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.blue;
      case 2:
        return Colors.purple;
      case 3:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  /// 🧹 AUTO DELETE OLD PICKUPS (KEEP ONLY 10)
  Future<void> _cleanupOldPickups(
      List<QueryDocumentSnapshot> docs) async {
    if (docs.length <= 10) return;

    final batch = FirebaseFirestore.instance.batch();

    for (int i = 10; i < docs.length; i++) {
      batch.delete(docs[i].reference);
    }

    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pickup Status"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pickup_requests")
            .where("userId", isEqualTo: userId)
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allDocs = snapshot.data!.docs;

          /// 🧹 AUTO DELETE OLD (>10)
          _cleanupOldPickups(allDocs);

          /// 🔟 SHOW ONLY RECENT 10
          final docs = allDocs.take(10).toList();

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No pickup requests yet 🚚",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final itemName =
                  data["itemName"]?.toString() ?? "E-Waste Item";
              final qty = data["quantity"]?.toString() ?? "-";
              final status = _getStatus(data["status"]);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🔹 HEADER
                      Row(
                        children: [
                          const Icon(Icons.devices,
                              color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              itemName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          /// 🗑️ MANUAL DELETE
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () =>
                                _confirmDelete(context, doc.id),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),
                      Text("Quantity: $qty"),

                      const SizedBox(height: 12),

                      /// 🔖 STATUS
                      Chip(
                        label: Text(
                          _statusText(status),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        backgroundColor:
                        _statusColor(status).withOpacity(0.15),
                        labelStyle: TextStyle(
                          color: _statusColor(status),
                        ),
                      ),

                      const SizedBox(height: 6),

                      /// ℹ️ MESSAGE
                      Text(
                        status == 0
                            ? "Waiting for admin approval"
                            : status == 1
                            ? "Pickup approved"
                            : status == 2
                            ? "Pickup agent on the way"
                            : "Pickup completed",
                        style:
                        const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// ❗ MANUAL DELETE CONFIRMATION
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Delete Pickup?"),
        content: const Text(
          "Do you really want to delete this pickup request?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              Navigator.pop(context);

              await FirebaseFirestore.instance
                  .collection("pickup_requests")
                  .doc(docId)
                  .delete();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Pickup request deleted"),
                ),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
