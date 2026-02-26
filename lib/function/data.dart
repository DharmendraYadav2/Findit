import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:intl/intl.dart';

import 'image_penata.dart';

void showSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
    ),
  );
}

Lostitem(String itemnm, String cat, String sel_dt, String loc, String des,
    File? imageFile) async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        String username = userData["Username"];
        String email = userData["email"];
        String? imageCid;

        if (imageFile != null) {
          PinataService pinata = PinataService();
          imageCid = await pinata.uploadImage(imageFile.path);
          if (imageCid == null) {
            print("Image upload failed");
          }
        }
        await FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .collection("lostitems")
            .add({
          "imageCid": imageCid,
          "itemName": itemnm,
          "category": cat,
          "selectedDate": sel_dt,
          "location": loc,
          "description": des,
          "username": username,
          "email": email,
          "status": "Pending",
          "claim": "Pending",
          "createdAt": FieldValue.serverTimestamp(),
        });
        await FirebaseFirestore.instance.collection("admin_notifications").add({
          "itemName": itemnm,
          "type": "lost",
          "username": username,
          "timestamp": FieldValue.serverTimestamp(),
          "seen": false,
        });
      } else {
        print("User document not found");
      }
    } else {
      print(" No user is logged in");
    }
  } catch (e) {
    print("Error adding lost item: $e");
  }
}

Founditem(
  String itemnm,
  String cat,
  String sel_dt,
  String loc,
  String des,
  String submit,
  File? imageFile,
) async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        String username = userData["Username"];
        String email = userData["email"];
        String? imageCid;

        if (imageFile != null) {
          PinataService pinata = PinataService();
          imageCid = await pinata.uploadImage(imageFile.path);
          if (imageCid == null) {
            print("Image upload failed");
          }
        }
        await FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .collection("founditems")
            .add({
          "imageCid": imageCid,
          "itemName": itemnm,
          "category": cat,
          "selectedDate": sel_dt,
          "location": loc,
          "description": des,
          "username": username,
          "email": email,
          "status": "Pending",
          "createdAt": FieldValue.serverTimestamp(),
        });
        await FirebaseFirestore.instance.collection("admin_notifications").add({
          "itemName": itemnm,
          "type": "found",
          "username": username,
          "timestamp": FieldValue.serverTimestamp(),
          "seen": false,
        });
      } else {
        print("User document not found");
      }
    } else {
      print(" No user is logged in");
    }
  } catch (e) {
    print("Error adding lost item: $e");
  }
}

Future<List<Map<String, dynamic>>> getLostItems() async {
  List<Map<String, dynamic>> lostItems = [];

  try {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    for (var userDoc in usersSnapshot.docs) {
      final lostItemsSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userDoc.id)
          .collection("lostitems")
          .where('status', isEqualTo: 'Pending')
          .get();

      for (var itemDoc in lostItemsSnapshot.docs) {
        final itemData = itemDoc.data();
        if (itemData["createdAt"] != null) {
          lostItems.add({
            "itemName": itemData["itemName"] ?? "",
            "location": itemData["location"] ?? "",
            "imageCid": itemData["imageCid"] ?? "",
            "createdAt": itemData["createdAt"],
          });
        }
      }
    }

    lostItems.sort((a, b) =>
        (b["createdAt"] as Timestamp).compareTo(a["createdAt"] as Timestamp));

    // Return only top 3 latest
    if (lostItems.length > 3) {
      lostItems = lostItems.sublist(0, 3);
    }
  } catch (e) {
    print("Error fetching lost items: $e");
  }

  return lostItems;
}

Stream<List<Map<String, dynamic>>> getUnseenAdminNotifications() {
  return FirebaseFirestore.instance
      .collection("admin_notifications")
      .where("seen", isEqualTo: false)
      .orderBy("timestamp", descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      var data = doc.data(); // no cast needed
      data['id'] = doc.id;
      return data;
    }).toList();
  });
}

Future<Map<String, List<Map<String, dynamic>>>> fetchAllItems() async {
  List<Map<String, dynamic>> lostItems = [];
  List<Map<String, dynamic>> foundItems = [];

  try {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    for (var userDoc in usersSnapshot.docs) {
      String username = userDoc.data()["Username"] ?? "";
      String email = userDoc.data()["email"] ?? "";

      final lostSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userDoc.id)
          .collection("lostitems")
          .where("status", isEqualTo: "Pending")
          .get();

      for (var doc in lostSnapshot.docs) {
        var data = doc.data();
        lostItems.add({
          "itemName": data["itemName"] ?? "",
          "location": data["location"] ?? "",
          "selectedDate": data["selectedDate"] ?? "",
          "description": data["description"] ?? "",
          "imageCid": data["imageCid"],
          "category": data["category"] ?? "",
          "username": username,
          "email": email,
          "userId": userDoc.id, // Add userId
          "itemId": doc.id,
        });
      }

      final foundSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userDoc.id)
          .collection("founditems")
          .where("status", isEqualTo: "Pending")
          .get();

      for (var doc in foundSnapshot.docs) {
        var data = doc.data();
        foundItems.add({
          "itemName": data["itemName"] ?? "",
          "location": data["location"] ?? "",
          "selectedDate": data["selectedDate"] ?? "",
          "description": data["description"] ?? "",
          "imageCid": data["imageCid"],
          "category": data["category"] ?? "",
          "username": username,
          "email": email,
          "userId": userDoc.id,
          "itemId": doc.id,
        });
      }
    }
  } catch (e) {
    print("Error fetching items: $e");
  }

  return {"lost": lostItems, "found": foundItems};
}

Future<void> sendNotification(Map<String, dynamic> found) async {
  try {
    final notificationData = {
      'itemName': found['itemName'],
      'time': FieldValue.serverTimestamp(),
      'date': found['selectedDate'],
    };

    await FirebaseFirestore.instance
        .collection('st_notification')
        .add(notificationData);

    print("Notification sent for ${found['itemName']}");
  } catch (e) {
    print("Failed to send notification: $e");
  }
}

/*Future<List<Map<String, dynamic>>> approve_reject() async {
  List<Map<String, dynamic>> apprRejList = [];

  try {
    final usersSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    for (var userDoc in usersSnapshot.docs) {
      final approvedSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userDoc.id)
          .collection("admin_approved_reject")
          .get();

      for (var itemDoc in approvedSnapshot.docs) {
        final itemData = itemDoc.data();
        if (itemData.isNotEmpty) {
          apprRejList.add({
            'userId': itemData['userId'] ?? "",
            'itemId': itemData['itemId'] ?? "",
            "itemName": itemData["itemName"] ?? "",
            "status": itemData["status"] ?? "",
            "time": itemData["time"] ?? "",
          });
        }
      }
    }
  } catch (e) {
    print("Error fetching approved/rejected items: $e");
  }

  return apprRejList;
}*/
Future<List<Map<String, dynamic>>> getAdminApprovedRejectItems() async {
  List<Map<String, dynamic>> items = [];

  try {
    final snapshot = await FirebaseFirestore.instance
        .collection("admin_approved_reject")
        .where("status", isEqualTo: "approved")
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data["time"] != null) {
        final dateTime = (data['time'] as Timestamp).toDate();
        final formattedDate =
            DateFormat('dd MMM yyyy').format(dateTime); // e.g., 02 Sep 2025
        final formattedTime = DateFormat('hh:mm a').format(dateTime);
        items.add({
          "itemName": data["itemName"] ?? "",
          "date": formattedDate,
          "time": formattedTime,
        });
      }
    }

    items.sort(
        (a, b) => (b["time"] as Timestamp).compareTo(a["time"] as Timestamp));
  } catch (e) {
    print("Error fetching items: $e");
  }

  return items;
}

Future<List<Map<String, dynamic>>> getAdminrecentpost() async {
  List<Map<String, dynamic>> items = [];

  try {
    final snapshot = await FirebaseFirestore.instance
        .collection("admin_approved_reject")
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data["time"] != null) {
        final dateTime = (data['time'] as Timestamp).toDate();
        final formattedDate =
            DateFormat('dd MMM yyyy').format(dateTime); // e.g., 02 Sep 2025
        final formattedTime = DateFormat('hh:mm a').format(dateTime);
        items.add({
          "itemName": data["itemName"] ?? "",
          "date": formattedDate,
          "time": formattedTime,
          "Claim": data["Claim"],
          "status": data["status"] ?? "",
        });
      }
    }

    items.sort(
        (a, b) => (b["time"] as Timestamp).compareTo(a["time"] as Timestamp));
    if (items.length > 3) {
      items = items.sublist(0, 3);
    }
  } catch (e) {
    print("Error fetching items: $e");
  }

  return items;
}

Future<Map<String, int>> getReportCounts() async {
  try {
    int pendingCount = 0;
    int approvedCount = 0;
    int claimCount = 0;

    // Fetch all users
    final userSnapshot =
        await FirebaseFirestore.instance.collection("users").get();

    // Filter only student users (trim to remove extra spaces)
    final studentUsers = userSnapshot.docs.where((doc) {
      final role = (doc.data()['Role'] ?? "").toString().trim().toLowerCase();
      return role == "student";
    }).toList();

    // Loop over each student
    for (var userDoc in studentUsers) {
      // LOST ITEMS
      final lostSnapshot =
          await userDoc.reference.collection("lostitems").get();
      for (var doc in lostSnapshot.docs) {
        final status =
            (doc.data()['status'] ?? "").toString().trim().toLowerCase();
        if (status == "pending") pendingCount++;
      }

      // FOUND ITEMS
      final foundSnapshot =
          await userDoc.reference.collection("founditems").get();
      for (var doc in foundSnapshot.docs) {
        final status =
            (doc.data()['status'] ?? "").toString().trim().toLowerCase();
        if (status == "pending") pendingCount++;
      }
    }

    // ADMIN APPROVED/REJECT COLLECTION
    final adminSnapshot = await FirebaseFirestore.instance
        .collection("admin_approved_reject")
        .get();
    for (var doc in adminSnapshot.docs) {
      final data = doc.data();
      if ((data['status'] ?? "").toString().trim().toLowerCase() ==
          "approved") {
        approvedCount++;
      }
      if ((data['claim'] ?? "").toString().trim().toLowerCase() == "claimed") {
        claimCount++;
      }
    }

    int studentCount = studentUsers.length;

    print("Pending Count: $pendingCount");
    print("Approved Count: $approvedCount");
    print("Claim Count: $claimCount");
    print("Student Count: $studentCount");

    return {
      "pending": pendingCount,
      "approved": approvedCount,
      "pendingClaim": claimCount,
      "studentcount": studentCount,
    };
  } catch (e) {
    print("Error fetching counts: $e");
    return {
      "pending": 0,
      "approved": 0,
      "pendingClaim": 0,
      "studentcount": 0,
    };
  }
}

Future<List<Map<String, dynamic>>> getAllLostFoundReport({
  String? selectedDate,
}) async {
  try {
    final usersSnapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("Role", isEqualTo: "student")
        .get();

    List<Map<String, dynamic>> reportData = [];

    for (var userDoc in usersSnapshot.docs) {
      final userData = userDoc.data();
      String username = userData["Username"] ?? "";
      String email = userData["email"] ?? "";

      // Lost items
      final lostSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userDoc.id)
          .collection("lostitems")
          .get();

      int lostCount = 0;
      int claimedCount = 0;

      for (var lostDoc in lostSnapshot.docs) {
        Map<String, dynamic> item = lostDoc.data();
        if (item["selectedDate"] != null) {
          if (selectedDate == null || item["selectedDate"] == selectedDate) {
            lostCount++;
            if ((item["claim"] ?? "").toString().toLowerCase() == "claimed") {
              claimedCount++;
            }
          }
        }
      }

      // Found items
      final foundSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userDoc.id)
          .collection("founditems")
          .get();

      int foundCount = 0;
      for (var foundDoc in foundSnapshot.docs) {
        Map<String, dynamic> item = foundDoc.data();
        if (item["selectedDate"] != null) {
          if (selectedDate == null || item["selectedDate"] == selectedDate) {
            foundCount++;
          }
        }
      }

      reportData.add({
        "username": username,
        "email": email,
        "lost": lostCount,
        "found": foundCount,
        "claimed": claimedCount,
      });
    }

    return reportData;
  } catch (e) {
    print(" Error in getAllLostFoundReport: $e");
    return [];
  }
}
