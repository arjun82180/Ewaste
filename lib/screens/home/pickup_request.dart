import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddPickupRequestScreen extends StatefulWidget {
  const AddPickupRequestScreen({super.key});

  @override
  State<AddPickupRequestScreen> createState() =>
      _AddPickupRequestScreenState();
}

class _AddPickupRequestScreenState
    extends State<AddPickupRequestScreen> {
  final addressController = TextEditingController();
  final dateController = TextEditingController();

  String? selectedItemId;
  String? selectedItemName;
  int selectedQuantity = 0;

  bool loading = false;

  final uid = FirebaseAuth.instance.currentUser!.uid;

  // ================= SUBMIT PICKUP =================
  Future<void> submitPickup() async {
    if (selectedItemId == null ||
        selectedQuantity == 0 ||
        addressController.text.isEmpty ||
        dateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    try {
      setState(() => loading = true);

      final batch = FirebaseFirestore.instance.batch();

      final pickupRef = FirebaseFirestore.instance
          .collection("pickup_requests")
          .doc();

      final ewasteRef = FirebaseFirestore.instance
          .collection("ewaste")
          .doc(selectedItemId);

      /// 🔥 CREATE PICKUP
      batch.set(pickupRef, {
        "userId": uid,
        "itemId": selectedItemId,
        "itemName": selectedItemName,
        "quantity": selectedQuantity, // ✅ NEVER NULL
        "address": addressController.text.trim(),
        "pickupDate": dateController.text.trim(),
        "status": "Pending",
        "createdAt": Timestamp.now(),
      });

      /// 🔥 REMOVE ITEM FROM EWASTE AFTER PICKUP
      batch.delete(ewasteRef);

      await batch.commit();

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pickup scheduled successfully 🚚")),
      );

      Navigator.pop(context);
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Schedule Pickup"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔽 EWASTE DROPDOWN
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("ewaste")
                  .where("userId", isEqualTo: uid)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const CircularProgressIndicator();
                }

                if (snap.data!.docs.isEmpty) {
                  return const Text(
                    "No e-waste found",
                    style: TextStyle(color: Colors.grey),
                  );
                }

                return DropdownButtonFormField<String>(
                  value: selectedItemId,
                  decoration: const InputDecoration(
                    labelText: "Select E-Waste Item",
                    border: OutlineInputBorder(),
                  ),
                  items: snap.data!.docs.map((doc) {
                    final data =
                    doc.data() as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(
                        "${data["itemName"]} (Qty: ${data["quantity"]})",
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    final doc = snap.data!.docs
                        .firstWhere((d) => d.id == value);
                    final data =
                    doc.data() as Map<String, dynamic>;

                    /// 🔥 QUANTITY SAFE CONVERSION
                    int q = 0;
                    if (data["quantity"] is int) {
                      q = data["quantity"];
                    } else if (data["quantity"] is String) {
                      q = int.tryParse(data["quantity"]) ?? 0;
                    }

                    setState(() {
                      selectedItemId = doc.id;
                      selectedItemName = data["itemName"];
                      selectedQuantity = q;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            /// 📦 QUANTITY DISPLAY
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Quantity",
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "$selectedQuantity",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// 📍 ADDRESS
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Pickup Address",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            /// 📅 DATE
            TextField(
              controller: dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Pickup Date",
                border: OutlineInputBorder(),
              ),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(
                    const Duration(days: 30),
                  ),
                  initialDate: DateTime.now(),
                );

                if (d != null) {
                  dateController.text =
                  "${d.day}/${d.month}/${d.year}";
                }
              },
            ),

            const SizedBox(height: 30),

            /// 🚚 SUBMIT
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : submitPickup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding:
                  const EdgeInsets.symmetric(vertical: 14),
                ),
                child: loading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  "Schedule Pickup",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
