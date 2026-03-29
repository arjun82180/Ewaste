import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminManagePickups extends StatelessWidget {
  const AdminManagePickups({super.key});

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
        case "rejected":
          return 4;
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
      case 4:
        return "Rejected";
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
      case 4:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// 🔥 UPDATE STATUS + POINTS + NOTIFICATION
  Future<void> _updateStatus(
      BuildContext context,
      String docId,
      String userId,
      int newStatus,
      ) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      final pickupRef =
      firestore.collection("pickup_requests").doc(docId);

      /// 🔥 READ PICKUP DATA
      final pickupSnap = await pickupRef.get();
      final pickupData = pickupSnap.data() as Map<String, dynamic>;

      final int quantity =
          int.tryParse(pickupData["quantity"].toString()) ?? 0;

      final int earnedPoints = quantity * 50;

      /// 🔁 UPDATE PICKUP STATUS
      batch.update(pickupRef, {
        "status": newStatus,
      });

      /// 🎯 ADD POINTS (ONLY WHEN COMPLETED)
      if (newStatus == 3 && earnedPoints > 0) {
        final userRef =
        firestore.collection("users").doc(userId);

        batch.update(userRef, {
          "points": FieldValue.increment(earnedPoints),
        });
      }

      /// 🔔 CREATE NOTIFICATION
      final notifyRef =
      FirebaseFirestore.instance.collection("notifications").doc();

      batch.set(notifyRef, {
        "userId": userId,
        "title": "Pickup Completed 🎉",
        "message": "You earned ${quantity * 50} points",
        "read": false,
        "createdAt": FieldValue.serverTimestamp(),
      });


      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 3
                ? "Pickup completed 🎉 +$earnedPoints points"
                : "Status updated successfully",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  /// ❌ DELETE PICKUP
  Future<void> _deletePickup(
      BuildContext context, String docId) async {
    await FirebaseFirestore.instance
        .collection("pickup_requests")
        .doc(docId)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pickup deleted successfully")),
    );
  }

  /// ⚠️ CONFIRM DELETE
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Delete Pickup?"),
        content:
        const Text("This pickup request will be permanently deleted."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(context);
              _deletePickup(context, docId);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pickup Requests"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pickup_requests")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No pickup requests found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final status = _getStatus(data["status"]);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// ITEM + DELETE
                      Row(
                        children: [
                          const Icon(Icons.devices, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              data["itemName"] ?? "E-Waste",
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () =>
                                _confirmDelete(context, doc.id),
                          )
                        ],
                      ),

                      const SizedBox(height: 6),
                      Text("Qty: ${data["quantity"] ?? "-"}"),
                      Text("Address: ${data["address"] ?? "-"}"),

                      const SizedBox(height: 10),

                      Chip(
                        label: Text(_statusText(status)),
                        backgroundColor:
                        _statusColor(status).withOpacity(0.15),
                        labelStyle: TextStyle(
                          color: _statusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// ACTION BUTTONS
                      Row(
                        children: [
                          if (status == 0) ...[
                            _actionButton(
                              "Approve",
                              Colors.blue,
                                  () => _updateStatus(
                                  context, doc.id, data["userId"], 1),
                            ),
                            _actionButton(
                              "Reject",
                              Colors.red,
                                  () => _updateStatus(
                                  context, doc.id, data["userId"], 4),
                            ),
                          ],
                          if (status == 1)
                            _actionButton(
                              "Out for Pickup",
                              Colors.purple,
                                  () => _updateStatus(
                                  context, doc.id, data["userId"], 2),
                            ),
                          if (status == 2)
                            _actionButton(
                              "Complete",
                              Colors.green,
                                  () => _updateStatus(
                                  context, doc.id, data["userId"], 3),
                            ),
                        ],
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

  Widget _actionButton(
      String text, Color color, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(text),
        ),
      ),
    );
  }
}
