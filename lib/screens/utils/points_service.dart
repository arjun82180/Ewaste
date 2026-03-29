import 'package:cloud_firestore/cloud_firestore.dart';

class PointsService {
  static Future<void> completePickup({
    required String pickupId,
    required String userId,
  }) async {
    final firestore = FirebaseFirestore.instance;

    await firestore.runTransaction((transaction) async {
      final userRef = firestore.collection("users").doc(userId);
      final pickupRef =
      firestore.collection("pickup_requests").doc(pickupId);

      final userSnap = await transaction.get(userRef);

      int currentPoints = 0;
      if (userSnap.exists &&
          userSnap.data() != null &&
          userSnap.data()!.containsKey("points")) {
        currentPoints = userSnap["points"];
      }

      /// ✅ PICKUP COMPLETE
      transaction.update(pickupRef, {
        "status": 3,
        "completedAt": Timestamp.now(),
      });

      /// 🎯 +10 POINTS
      transaction.set(
        userRef,
        {"points": currentPoints + 10},
        SetOptions(merge: true),
      );
    });
  }
}
