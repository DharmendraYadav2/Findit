import 'package:badges/badges.dart' as badges;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:popover/popover.dart';

class AdminNotificationBadge extends StatefulWidget {
  const AdminNotificationBadge({super.key});

  @override
  State<AdminNotificationBadge> createState() => _AdminNotificationBadgeState();
}

class _AdminNotificationBadgeState extends State<AdminNotificationBadge> {
  int unreadCount = 0;
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    fetchUnreadNotifications();
  }

  Future<void> fetchUnreadNotifications() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('admin_notifications')
        .orderBy('timestamp', descending: true)
        .get();

    List<Map<String, dynamic>> allNotifs = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    int count = allNotifs.where((n) => n['seen'] == false).length;

    setState(() {
      notifications = allNotifs;
      unreadCount = count;
    });
  }

  Future<void> markAllAsSeen() async {
    for (var notif in notifications) {
      if (notif['seen'] == false) {
        await FirebaseFirestore.instance
            .collection('admin_notifications')
            .doc(notif['id'])
            .update({'seen': true});
      }
    }
    fetchUnreadNotifications();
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
            bodyBuilder: (context) => StatefulBuilder(
              builder: (context, popoverSetState) => ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 250, maxHeight: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Divider(),
                    Flexible(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          final notif = notifications[index];
                          return ListTile(
                            title: Text(notif['itemName'] ?? ''),
                            subtitle: Text(
                                "${notif['type'] == 'lost' ? 'Lost' : notif['type'] == 'found' ? 'Found' : 'Claim'} by: ${notif['username'] ?? ''}"),
                            trailing: notif['seen'] == false
                                ? Icon(Icons.circle,
                                    color: Colors.blue[900], size: 10)
                                : IconButton(
                                    icon: Icon(Icons.delete,
                                        color: Colors.grey[700]),
                                    onPressed: () async {
                                      // Delete from Firestore
                                      await FirebaseFirestore.instance
                                          .collection('admin_notifications')
                                          .doc(notif['id'])
                                          .delete();

                                      // Remove from local list inside popover
                                      popoverSetState(() {
                                        notifications.removeAt(index);
                                        unreadCount = notifications
                                            .where((n) => n['seen'] == false)
                                            .length;
                                      });

                                      // Update badge in parent widget
                                      setState(() {});
                                    },
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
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
