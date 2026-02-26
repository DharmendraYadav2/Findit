import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../function/data.dart';

class Approve extends StatefulWidget {
  const Approve({super.key});

  @override
  State<Approve> createState() => _ApproveState();
}

class _ApproveState extends State<Approve> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> lostItems = [];
  List<Map<String, dynamic>> foundItems = [];
  List<Map<String, dynamic>> approvedItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    loadItems();
    loadApprovedItems();
  }

  Future<void> loadItems() async {
    setState(() => isLoading = true);
    try {
      final items = await fetchAllItems();
      setState(() {
        lostItems = items["lost"]!;
        foundItems = items["found"]!;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading items: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> loadApprovedItems() async {
    final items = await getAdminApprovedRejectItems();
    setState(() {
      approvedItems = items;
    });
  }

  Future<void> updateItemStatus({
    required BuildContext context,
    required Map<String, dynamic> item,
    required String action,
    Map<String, dynamic>? matchedFound,
  }) async {
    try {
      final status = action == 'approve' ? 'approved' : 'rejected';

      final lostRef = FirebaseFirestore.instance
          .collection('users')
          .doc(item['userId'])
          .collection('lostitems')
          .doc(item['itemId']);
      if ((await lostRef.get()).exists) {
        await lostRef.update({'status': status});
      }

      if (matchedFound != null && matchedFound.isNotEmpty) {
        final foundRef = FirebaseFirestore.instance
            .collection('users')
            .doc(matchedFound['userId'])
            .collection('founditems')
            .doc(matchedFound['itemId']);
        if ((await foundRef.get()).exists) {
          await foundRef.update({'status': status});
        }
      }

      await FirebaseFirestore.instance.collection('admin_approved_reject').add({
        'itemName': item['itemName'],
        'status': status,
        'userId': item['userId'],
        'itemId': item['itemId'],
        'claim': 'Pending',
        'time': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance.collection('st_notification').add({
        'itemName': item['itemName'],
        'status': status,
        'userId': item['userId'],
        'itemId': item['itemId'],
        'seen': false,
        'time': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${item['itemName']} status updated to $status')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update item status: $e')),
      );
    }
  }

  Future<void> updateFoundItem({
    required BuildContext context,
    required Map<String, dynamic> item,
    required String action,
  }) async {
    try {
      final status = action == 'approve' ? 'approved' : 'rejected';

      final foundref = FirebaseFirestore.instance
          .collection('users')
          .doc(item['userId'])
          .collection('founditems')
          .doc(item['itemId']);

      if ((await foundref.get()).exists) {
        await foundref.update({'status': status});
      }

      await FirebaseFirestore.instance.collection('admin_approved_reject').add({
        'itemName': item['itemName'],
        'status': status,
        'userId': item['userId'],
        'itemId': item['itemId'],
        'claim': 'claim',
        'time': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance.collection('st_notification').add({
        'itemName': item['itemName'],
        'status': status,
        'userId': item['userId'],
        'itemId': item['itemId'],
        'seen': false,
        'time': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${item['itemName']} status updated to $status')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update item status: $e')),
      );
    }
  }

  Future<void> sendNotification(Map<String, dynamic> found) async {
    try {
      final notificationData = {
        'itemName': found['itemName'],
        'time': FieldValue.serverTimestamp(),
        'date': found['selectedDate'],
        'status': 'found',
        'seen': [],
      };

      await FirebaseFirestore.instance
          .collection('st_notification')
          .add(notificationData);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Message is Sent")));

      print("Notification sent for ${found['itemName']}");
    } catch (e) {
      print("Failed to send notification: $e");
    }
  }

  Widget buildLostItemCard(Map<String, dynamic> lost) {
    final matchedFound = foundItems.firstWhere(
      (f) =>
          f['itemName'] == lost['itemName'] &&
          f['category'] == lost['category'] &&
          f['description'] == lost['description'],
      orElse: () => {},
    );

    final bool hasMatch = matchedFound.isNotEmpty;

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog.adaptive(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text("Item Details"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // LOST ITEM
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Item: ${lost['itemName']}"),
                            Text("Category: ${lost['category']}"),
                            Text("Reported by: ${lost['username']}"),
                            Text("Location: ${lost['location']}"),
                            Text("Date: ${lost['selectedDate']}"),
                            Text("Description: ${lost['description'] ?? ''}"),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      lost["imageCid"] != null && lost["imageCid"] != ""
                          ? Image.network(
                              "https://gateway.pinata.cloud/ipfs/${lost['imageCid']}",
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset("assets/images/lost.png",
                                    height: 80, width: 80);
                              },
                            )
                          : Image.asset("assets/images/lost.png",
                              height: 80, width: 80),
                    ],
                  ),
                  SizedBox(height: 16),

                  hasMatch
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("Item: ${matchedFound['itemName']}"),
                                  Text("Category: ${matchedFound['category']}"),
                                  Text(
                                      "Reported by: ${matchedFound['username']}"),
                                  Text("Location: ${matchedFound['location']}"),
                                  Text("Date: ${matchedFound['selectedDate']}"),
                                  Text(
                                      "Description: ${matchedFound['description'] ?? ''}"),
                                ],
                              ),
                            ),
                            SizedBox(width: 10),
                            matchedFound["imageCid"] != null &&
                                    matchedFound["imageCid"] != ""
                                ? Image.network(
                                    "https://gateway.pinata.cloud/ipfs/${matchedFound['imageCid']}",
                                    height: 80,
                                    width: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                          "assets/images/found.png",
                                          height: 80,
                                          width: 80);
                                    },
                                  )
                                : Image.asset("assets/images/found.png",
                                    height: 80, width: 80),
                          ],
                        )
                      : SizedBox.shrink(),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Close"),
              ),
            ],
          ),
        );
      },
      child: Card(
        elevation: 2,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Column(
                children: [
                  Container(
                    height: 24,
                    width: 60,
                    color: hasMatch ? Colors.green : Colors.red,
                    child: Center(
                      child: Text(
                        hasMatch ? "Found" : "Lost",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  // Show Found image if matched, otherwise Lost image
                  hasMatch
                      ? (matchedFound["imageCid"] != null &&
                              matchedFound["imageCid"] != ""
                          ? Image.network(
                              "https://gateway.pinata.cloud/ipfs/${matchedFound['imageCid']}",
                              height: 70,
                              width: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset("assets/images/found.png",
                                    height: 70, width: 70);
                              },
                            )
                          : Image.asset("assets/images/found.png",
                              height: 70, width: 70))
                      : (lost["imageCid"] != null && lost["imageCid"] != ""
                          ? Image.network(
                              "https://gateway.pinata.cloud/ipfs/${lost['imageCid']}",
                              height: 70,
                              width: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset("assets/images/lost.png",
                                    height: 70, width: 70);
                              },
                            )
                          : Image.asset("assets/images/lost.png",
                              height: 70, width: 70)),
                ],
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Item: ${lost['itemName']}",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text("Category: ${lost['category']}"),
                    Text("Reported by: ${lost['username']}"),
                    Text("Location: ${lost['location']}"),
                    Text("Date: ${lost['selectedDate']}"),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () {
                            updateItemStatus(
                              context: context,
                              item: lost,
                              matchedFound: hasMatch ? matchedFound : null,
                              action: 'approve',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      ' ${lost['itemName']} : has Approved ')),
                            );
                            setState(() {
                              lostItems.remove(lost);
                              if (hasMatch) {
                                foundItems.remove(matchedFound);
                              }
                            });
                          },
                          icon: Icon(
                            Icons.check,
                            color: Colors.green,
                            size: 30,
                          ),
                        ),
                        SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            updateItemStatus(
                              context: context,
                              item: lost,
                              matchedFound: hasMatch ? matchedFound : null,
                              action: 'reject',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      ' ${lost['itemName']} : has Reject ')),
                            );
                            setState(() {
                              lostItems.remove(lost);
                              if (hasMatch) {
                                foundItems.remove(matchedFound);
                              }
                            });
                          },
                          icon: Icon(
                            Icons.close,
                            color: Colors.red,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildFoundItemCard(Map<String, dynamic> found) {
    final match = lostItems.any((l) => l['itemName'] == found['itemName']);
    if (match) return Container();

    String imageUrl = found["imageCid"] != null && found["imageCid"] != ""
        ? "https://gateway.pinata.cloud/ipfs/${found['imageCid']}"
        : "assets/images/found.png";

    return GestureDetector(
      onTap: () {
        // Show dialog with details
        showDialog(
          context: context,
          builder: (context) => AlertDialog.adaptive(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text("Found Item Details"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Item: ${found['itemName']}"),
                            Text("Category: ${found['category']}"),
                            Text("Reported by: ${found['username']}"),
                            Text("Location: ${found['location']}"),
                            Text("Date: ${found['selectedDate']}"),
                            Text("Description: ${found['description'] ?? ''}"),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      found["imageCid"] != null && found["imageCid"] != ""
                          ? Image.network(
                              "https://gateway.pinata.cloud/ipfs/${found['imageCid']}",
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset("assets/images/found.png",
                                    height: 80, width: 80);
                              },
                            )
                          : Image.asset("assets/images/found.png",
                              height: 80, width: 80),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Close"),
              ),
            ],
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Card(
          color: Colors.white,
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Column(
                  children: [
                    Container(
                      height: 24,
                      width: 60,
                      color: Colors.green,
                      child: Center(
                        child: Text("Found",
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    SizedBox(height: 8),
                    Image.network(
                      imageUrl,
                      height: 70,
                      width: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset("assets/images/found.png",
                            height: 70, width: 70);
                      },
                    ),
                  ],
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Item: ${found['itemName']}",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Category: ${found['category']}"),
                      Text("Reported by: ${found['username']}"),
                      Text("Location: ${found['location']}"),
                      Text("Date: ${found['selectedDate']}"),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              sendNotification(found);
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange),
                            child: Text("Notify",
                                style: TextStyle(color: Colors.white)),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          /* ElevatedButton(
                            onPressed: () {
                              updateFoundItem(
                                context: context,
                                item: found,
                                action: 'approve',
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        ' ${found['itemName']} : has Claim ')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green),
                            child: Text("Approve",
                                style: TextStyle(color: Colors.white)),
                          )*/
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height / 3.5,
            width: double.infinity,
            color: Colors.blue[900],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height / 18),
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
                Center(
                  child: Text(
                    "Approve or Reject Item",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding:
                EdgeInsets.only(top: MediaQuery.of(context).size.height / 3.5),
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.blue[900],
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.blue[900],
                      tabs: const [
                        Tab(text: "Pending"),
                        Tab(text: "Approved"),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          isLoading
                              ? Center(child: CircularProgressIndicator())
                              : ListView(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  children: [
                                    ...lostItems.map(
                                      (item) => Padding(
                                        padding: const EdgeInsets.only(
                                            bottom:
                                                12), // spacing between cards
                                        child: buildLostItemCard(item),
                                      ),
                                    ),
                                    ...foundItems.map(
                                      (item) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: buildFoundItemCard(item),
                                      ),
                                    ),
                                  ],
                                ),
                          isLoading
                              ? Center(child: CircularProgressIndicator())
                              : approvedItems.isEmpty
                                  ? Center(child: Text("No approved items"))
                                  : ListView.builder(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10),
                                      itemCount: approvedItems.length,
                                      itemBuilder: (context, index) {
                                        final item = approvedItems[index];
                                        return Card(
                                          color: Colors.white,
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          child: ListTile(
                                            title: Text(
                                                "${item['itemName']} has Approved."),
                                            subtitle: Text(
                                                "${item['date'].toString()}  ${item['time'].toString()} "), // Format date if needed
                                            leading: Icon(Icons.check_circle,
                                                color: Colors.green),
                                          ),
                                        );
                                      },
                                    ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
