import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManageUser extends StatefulWidget {
  const ManageUser({super.key});

  @override
  State<ManageUser> createState() => _ManageUserState();
}

class _ManageUserState extends State<ManageUser> {
  List<Map<String, dynamic>> usersData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsersData();
  }

  Future<void> fetchUsersData() async {
    try {
      final usersSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .where("Role", isEqualTo: "student")
          .get();

      List<Map<String, dynamic>> tempList = [];

      for (var userDoc in usersSnapshot.docs) {
        final userData = userDoc.data();
        String username = userData["Username"] ?? "";
        String email = userData["email"] ?? "";

        Timestamp? dateTimestamp = userData["date"];
        DateTime? date = dateTimestamp?.toDate();
        Timestamp? lastLoginTimestamp = userData["lastLogin"];
        DateTime? lastLogin = lastLoginTimestamp?.toDate();

        final lostSnapshot = await FirebaseFirestore.instance
            .collection("users")
            .doc(userDoc.id)
            .collection("lostitems")
            .get();

        int lostCount = lostSnapshot.docs.length;
        int claimedCount = lostSnapshot.docs
            .where((doc) =>
                (doc.data()["claim"] ?? "").toString().toLowerCase() ==
                "claimed")
            .length;

        final foundSnapshot = await FirebaseFirestore.instance
            .collection("users")
            .doc(userDoc.id)
            .collection("founditems")
            .get();

        int foundCount = foundSnapshot.docs.length;

        tempList.add({
          "username": username,
          "email": email,
          "lost": lostCount,
          "found": foundCount,
          "claimed": claimedCount,
          "date": date,
          "lastlogin": lastLogin
        });
      }

      setState(() {
        usersData = tempList;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching user data: $e");
      setState(() => isLoading = false);
    }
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
                Padding(
                  padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height / 18, left: 5),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child:
                        Icon(Icons.arrow_back, size: 40, color: Colors.white),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height / 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        "Manage User",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding:
                EdgeInsets.only(top: MediaQuery.of(context).size.height / 3.5),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: usersData.length,
                    itemBuilder: (context, index) {
                      final user = usersData[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 20),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height / 5,
                          width: double.infinity,
                          child: Card(
                            elevation: 2.0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                SizedBox(width: 5),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Text(user["username"] ?? "",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Text(user["email"] ?? "",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Text(
                                      "Joined At: ${user["date"] != null ? DateFormat('dd MMM yyyy').format(user["date"]) : ""}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Last Login: ${user["lastlogin"] != null ? DateFormat('dd MMM yyyy').format(user["date"]) : ""}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _buildStatCard(
                                            "Lost",
                                            user["lost"] ?? 0,
                                            Colors.red[700]!),
                                        _buildStatCard(
                                            "Found",
                                            user["found"] ?? 0,
                                            Colors.green[700]!),
                                        _buildStatCard(
                                            "Claim",
                                            user["claimed"] ?? 0,
                                            Colors.orange[600]!),
                                      ],
                                    )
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
    );
  }

  Widget _buildStatCard(String title, int value, Color color) {
    return SizedBox(
      height: MediaQuery.of(context).size.height / 15,
      width: MediaQuery.of(context).size.width / 4,
      child: Card(
        color: color,
        elevation: 2.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            Text(value.toString(),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
