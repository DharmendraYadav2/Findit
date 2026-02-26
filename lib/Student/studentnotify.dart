import 'package:badges/badges.dart' as badges;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:popover/popover.dart';

class StudentNotificationBadge extends StatefulWidget {
  const StudentNotificationBadge({super.key});

  @override
  State<StudentNotificationBadge> createState() =>
      _StudentNotificationBadgeState();
}

class _StudentNotificationBadgeState extends State<StudentNotificationBadge> {
  int unreadCount = 0;
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    // Fetch notifications for current user
    final userSnapshot = await FirebaseFirestore.instance
        .collection('st_notification')
        .where('userId', isEqualTo: currentUserId)
        .get();

    // Fetch all global "found" notifications
    final globalSnapshot = await FirebaseFirestore.instance
        .collection('st_notification')
        .where('status', isEqualTo: 'found')
        .get();

    final userNotifs = userSnapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    final globalNotifs = globalSnapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    final allNotifs = [...userNotifs, ...globalNotifs];

    // Count unread for this user
    final count = allNotifs.where((n) {
      if (n['userId'] == currentUserId) {
        // personal notification
        return n['seen'] == false;
      } else {
        // global notification
        final seenBy = List<String>.from(n['seenBy'] ?? []);
        return !seenBy.contains(currentUserId);
      }
    }).length;

    setState(() {
      notifications = allNotifs;
      unreadCount = count;
    });
  }

  Future<void> markAllAsSeen() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    final batch = FirebaseFirestore.instance.batch();

    for (var notif in notifications) {
      final docRef = FirebaseFirestore.instance
          .collection('st_notification')
          .doc(notif['id']);

      if (notif['userId'] == currentUserId) {
        // Personal notifications
        if (notif['seen'] == false) {
          batch.update(docRef, {'seen': true});
        }
      } else {
        // Global notifications -> update seenBy per user
        final seenBy = List<String>.from(notif['seenBy'] ?? []);
        if (!seenBy.contains(currentUserId)) {
          batch.update(docRef, {
            'seenBy': FieldValue.arrayUnion([currentUserId])
          });
        }
      }
    }

    await batch.commit();
    fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return badges.Badge(
      position: badges.BadgePosition.topEnd(top: -2, end: 2),
      showBadge: true,
      badgeContent: Text(
        unreadCount.toString(),
        style: const TextStyle(
            color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
      ),
      badgeStyle: const badges.BadgeStyle(
        badgeColor: Colors.red,
        padding: EdgeInsets.all(6),
        elevation: 2,
      ),
      child: IconButton(
        icon: Icon(
          Icons.notifications,
          color: Colors.yellow[700],
          size: 35,
        ),
        onPressed: () {
          showPopover(
            context: context,
            bodyBuilder: (context) => ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 250,
                maxHeight: 400,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Notifications',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Divider(),
                  Flexible(
                    child: notifications.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text("No notifications"),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: notifications.length,
                            itemBuilder: (context, index) {
                              final notif = notifications[index];
                              final isPersonal = notif['userId'] ==
                                  FirebaseAuth.instance.currentUser?.uid;

                              bool isSeen;
                              if (isPersonal) {
                                isSeen = notif['seen'] == true;
                              } else {
                                final seenBy =
                                    List<String>.from(notif['seenBy'] ?? []);
                                isSeen = seenBy.contains(
                                    FirebaseAuth.instance.currentUser?.uid);
                              }

                              return ListTile(
                                title: Text(notif['itemName'] ?? ''),
                                subtitle: Text(
                                  notif['status'] == 'found'
                                      ? "This item is found, please collect it from admin office"
                                      : "Status: ${notif['status'] ?? ''}",
                                ),
                                trailing: isSeen
                                    ? IconButton(
                                        icon: Icon(Icons.delete,
                                            color: Colors.grey[700]),
                                        onPressed: () async {
                                          await FirebaseFirestore.instance
                                              .collection('st_notification')
                                              .doc(notif['id'])
                                              .delete();
                                          fetchNotifications();
                                        },
                                      )
                                    : Icon(Icons.circle,
                                        color: Colors.blue[900], size: 10),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            direction: PopoverDirection.bottom,
          ).then((_) {
            markAllAsSeen();
          });
        },
      ),
    );
  }
}
