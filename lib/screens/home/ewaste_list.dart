import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EwasteList extends StatelessWidget {
  const EwasteList({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My E-Waste"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("ewaste")
            .where("userId", isEqualTo: userId)
            .orderBy("createdAt", descending: true) // 🔥 RECENT FIRST
            .limit(10) // 🔥 ONLY LAST 10
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No e-waste added yet"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final itemName =
                  data["itemName"]?.toString() ?? "Unknown Item";
              final quantity =
                  data["quantity"]?.toString() ?? "0";
              final status =
                  data["status"]?.toString() ?? "Pending";

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading:
                  const Icon(Icons.devices, color: Colors.green),

                  title: Text(
                    itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Quantity: $quantity"),
                        const SizedBox(height: 4),
                        Text(
                          "Status: $status",
                          style: TextStyle(
                            color: status == "Completed"
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// 🗑️ DELETE BUTTON
                  trailing: IconButton(
                    icon:
                    const Icon(Icons.delete, color: Colors.red),
                    onPressed: () =>
                        _confirmDelete(context, doc.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 🔥 CONFIRM DELETE DIALOG
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Delete E-Waste?"),
        content: const Text(
            "Are you sure you want to delete this e-waste item?"),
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
                  .collection("ewaste")
                  .doc(docId)
                  .delete();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("E-Waste deleted successfully"),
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
