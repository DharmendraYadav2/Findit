import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:findit/Student/found.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../function/data.dart';

class View_item extends StatefulWidget {
  const View_item({super.key});

  @override
  State<View_item> createState() => _View_itemState();
}

class _View_itemState extends State<View_item> {
  String? selectCategory = "All";
  String dt = "Date"; // used for filtering
  String display = ""; // user-friendly date display
  List<Map<String, dynamic>> lostItems = [];
  List<Map<String, dynamic>> foundItems = [];
  bool isLoading = true;

  final List<String> category = [
    "All",
    "Bag",
    "Umbrella",
    "Mobile",
    "Wallet",
    "Id card",
    "Bottle",
    "Book",
    "other"
  ];

  @override
  void initState() {
    super.initState();
    loadLostItems();
  }

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  Future<List<Map<String, dynamic>>> fetchLostItems() async {
    List<Map<String, dynamic>> lostItems = [];

    try {
      final usersSnapshot =
          await FirebaseFirestore.instance.collection('users').get();

      for (var userDoc in usersSnapshot.docs) {
        final lostItemsSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(userDoc.id)
            .collection('lostitems')
            .where('claim', isEqualTo: 'Pending')
            .get();

        for (var itemDoc in lostItemsSnapshot.docs) {
          Map<String, dynamic> itemData = itemDoc.data();
          itemData['userId'] = userDoc.id;
          itemData['itemId'] = itemDoc.id;
          lostItems.add(itemData);
        }
      }
    } catch (e) {
      print("Error fetching lost items: $e");
    }

    return lostItems;
  }

  void _onClaimPressed(
      Map<String, dynamic> item, String itemnm, String username) async {
    final lostDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(item['userId'])
        .collection('lostitems')
        .doc(item['itemId']);

    final adminDocQuery = FirebaseFirestore.instance
        .collection('admin_approved_reject')
        .where('itemId', isEqualTo: item['itemId'])
        .limit(1)
        .get();
    await FirebaseFirestore.instance.collection("admin_notifications").add({
      "itemName": itemnm,
      "username": username,
      "type": "claimed",
      "timestamp": FieldValue.serverTimestamp(),
      "seen": false,
    });

    try {
      final querySnapshot = await adminDocQuery;
      if (querySnapshot.docs.isEmpty) {
        throw 'No matching admin document found';
      }
      final adminDoc = querySnapshot.docs.first.reference;

      final batch = FirebaseFirestore.instance.batch();

      batch.update(lostDoc, {'claim': 'claimed'});

      batch.update(adminDoc, {'claim': 'claimed'});

      await batch.commit();
      setState(() {
        lostItems.removeWhere((element) => element['itemId'] == item['itemId']);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Item successfully claimed!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error processing claim: $e")),
      );
    }
  }

  Future<void> loadLostItems() async {
    setState(() => isLoading = true);
    try {
      final items = await fetchLostItems();
      setState(() {
        lostItems = items;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading lost items: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    DateTime now = DateTime.now();
    DateTime? pickDate = await showDatePicker(
      initialDate: now,
      context: context,
      firstDate: DateTime(now.year, now.month, 1),
      lastDate: DateTime(now.year + 1),
    );

    if (pickDate != null) {
      setState(() {
        dt = "${pickDate.day}/${pickDate.month}/${pickDate.year}";
        List<String> months = [
          "Jan",
          "Feb",
          "Mar",
          "Apr",
          "May",
          "Jun",
          "Jul",
          "Aug",
          "Sep",
          "Oct",
          "Nov",
          "Dec"
        ];
        display =
            "${pickDate.day} ${months[pickDate.month - 1]} ${pickDate.year}";
      });
    }
  }

  List<Map<String, dynamic>> get filteredItems {
    return lostItems.where((item) {
      bool categoryMatch = selectCategory == null || selectCategory == "All"
          ? true
          : item['category'] == selectCategory;

      // Filter by date
      bool dateMatch = dt == "Date" ? true : item['selectedDate'] == dt;

      return categoryMatch && dateMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            width: double.infinity,
            color: Colors.blue[900],
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height / 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon:
                          Icon(Icons.arrow_back, size: 40, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                SizedBox(height: MediaQuery.of(context).size.height / 20),
                Center(
                  child: Text(
                    "View Item",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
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
              elevation: 3.0,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.of(context).size.width / 14),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search Item',
                          prefixIcon:
                              Icon(Icons.search_sharp, color: Colors.blue[900]),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        SizedBox(width: 10),
                        Material(
                          elevation: 0.5,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width / 3,
                            child: DropdownButtonFormField(
                              isExpanded: true,
                              value: selectCategory,
                              items: category.map((cat) {
                                return DropdownMenuItem(
                                    value: cat, child: Text(cat));
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectCategory = value;
                                });
                              },
                              decoration: InputDecoration(
                                  fillColor: Colors.white,
                                  filled: true,
                                  border: InputBorder.none),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Material(
                          elevation: 0.5,
                          child: InkWell(
                            onTap: _pickDate,
                            child: Container(
                              height: MediaQuery.of(context).size.height / 16,
                              width: MediaQuery.of(context).size.width / 3,
                              color: Colors.white,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Icon(Icons.calendar_month_outlined,
                                      color: Colors.blue[900]),
                                  Text(display.isEmpty ? "Date" : display),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Expanded(
                      child: isLoading
                          ? Center(child: CircularProgressIndicator())
                          : filteredItems.isEmpty
                              ? Center(child: Text("No items found"))
                              : ListView.builder(
                                  itemCount: filteredItems.length,
                                  itemBuilder: (context, index) {
                                    final item = filteredItems[index];
                                    final bool isFoundItem =
                                        foundItems.contains(item);

                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              20,
                                          vertical: 6),
                                      child: Material(
                                        elevation: 1,
                                        borderRadius: BorderRadius.circular(5),
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Image.asset(
                                                    isFoundItem
                                                        ? "assets/images/found.png"
                                                        : "assets/images/lost.png",
                                                    height: 30,
                                                    width: 40,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    "${isFoundItem ? "Found Item" : "Lost Item"}: ${item['itemName']}",
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 18),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Image.asset(
                                                      "assets/images/pin.png",
                                                      height: 20,
                                                      width: 40),
                                                  SizedBox(width: 8),
                                                  Text(
                                                      "${item['location']} : ${item['selectedDate']}"),
                                                ],
                                              ),
                                              SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Image.asset(
                                                      "assets/images/description.png",
                                                      height: 20,
                                                      width: 40),
                                                  SizedBox(width: 8),
                                                  Expanded(
                                                      child: Text(
                                                          item['description'])),
                                                ],
                                              ),
                                              SizedBox(height: 10),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  TextButton(
                                                    onPressed: () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (context) =>
                                                            AlertDialog
                                                                .adaptive(
                                                          backgroundColor:
                                                              Colors.white,
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .zero,
                                                          ),
                                                          title: Text(
                                                              "${isFoundItem ? "Found" : "Lost"} Item Details"),
                                                          content: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Expanded(
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .min,
                                                                  children: [
                                                                    Text(
                                                                        "Item: ${item['itemName']}"),
                                                                    Text(
                                                                        "Location: ${item['location']}"),
                                                                    Text(
                                                                        "Date: ${item['selectedDate']}"),
                                                                    Text(
                                                                        "Description: ${item['description']}"),
                                                                  ],
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  width: 10),
                                                              item["imageCid"] !=
                                                                      null
                                                                  ? Image
                                                                      .network(
                                                                      "https://gateway.pinata.cloud/ipfs/${item['imageCid']}",
                                                                      height:
                                                                          80,
                                                                      width: 80,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    )
                                                                  : Image.asset(
                                                                      isFoundItem
                                                                          ? "assets/images/found.png"
                                                                          : "assets/images/lost.png",
                                                                      height:
                                                                          80,
                                                                      width: 80,
                                                                    ),
                                                            ],
                                                          ),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      context),
                                                              child:
                                                                  Text("Close"),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                    child: Text(
                                                      "View",
                                                      style: TextStyle(
                                                        color: Colors.blue[900],
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 10),
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      if (item['status'] ==
                                                              'approved' &&
                                                          item['userId'] ==
                                                              currentUserId) {
                                                        _onClaimPressed(
                                                            item,
                                                            "${item['itemName']}",
                                                            "${item['username']}");
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          SnackBar(
                                                              content: Text(
                                                                  "Item claimed successfully!")),
                                                        );
                                                      } else {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                              builder:
                                                                  (context) =>
                                                                      Found()),
                                                        );
                                                      }
                                                    },
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                            backgroundColor:
                                                                Colors
                                                                    .blue[900]),
                                                    child: Text(
                                                      (item['status'] ==
                                                                  'approved' &&
                                                              item['userId'] ==
                                                                  currentUserId)
                                                          ? "Claim"
                                                          : "Found",
                                                      style: TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
