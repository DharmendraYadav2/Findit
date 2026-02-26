import 'package:badges/badges.dart' as badges;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:findit/Admin/Report.dart';
import 'package:findit/Admin/approve.dart';
import 'package:findit/Admin/manageuser.dart';
import 'package:findit/Login.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:popover/popover.dart';

import '../function/data.dart' hide report;
import 'notif.dart';

class Admin_home extends StatefulWidget {
  final username;

  const Admin_home({super.key, required this.username});

  @override
  State<Admin_home> createState() => _Admin_homeState();
}

class _Admin_homeState extends State<Admin_home> {
  bool isLoading = true;
  int pendingCount = 0;
  int claimCount = 0;
  int user = 0;
  int approved = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadrecent();
    loadReport();
  }

  @override
  List<Map<String, dynamic>> recentpost = [];
  Future<void> loadrecent() async {
    setState(() {
      isLoading = true;
    });
    final items = await getAdminrecentpost();
    setState(() {
      recentpost = items;
      isLoading = false;
    });
  }

  Future<void> loadReport() async {
    final result = await getReportCounts();
    setState(() {
      pendingCount = result["pending"] ?? 0;
      claimCount = result["pendingClaim"] ?? 0;
      user = result["studentcount"] ?? 0;
      approved = result["approved"] ?? 0;
    });
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: MediaQuery.of(context).size.height / 9,
          elevation: 5,
          shadowColor: Colors.black,
          backgroundColor: Colors.blue[900],
          title: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Welcome,",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(context,
                            MaterialPageRoute(builder: (context) => StLogin()));
                      },
                      child: Icon(
                        Icons.logout,
                        size: 28,
                        color: Colors.white,
                      ))
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${widget.username.length > 10 ? widget.username.substring(0, 10) + "..." : widget.username} ",
                    style: TextStyle(
                        fontSize: 25,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                  AdminNotificationBadge(),
                ],
              ),
            ],
          )),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: EdgeInsets.only(
              top: MediaQuery.of(context).size.height / 30,
              left: MediaQuery.of(context).size.width / 45,
              right: MediaQuery.of(context).size.width / 45),
          child: Column(
            children: [
              Material(
                elevation: 3.0,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: MediaQuery.of(context).size.height / 8,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey,
                          blurRadius: 1,
                          blurStyle: BlurStyle.solid),
                    ],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        "VES COLLEGE OF ARTS,SCIENCE \n   AND COMMERCE(AUTONOMOUS)",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            fontSize: 17),
                      ),
                      Image.asset(
                        "assets/images/ves.png",
                        height: 60,
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        height: MediaQuery.of(context).size.height / 8,
                        width: MediaQuery.of(context).size.width / 3.6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFEA2113),
                                Color(0xFFD51A13),
                                Color(0xFFC11414)
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            Image.asset(
                              "assets/images/pend.png",
                              height: 36,
                              width: 50,
                            ),
                            Text(
                              "$pendingCount",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 17),
                            ),
                            Text(
                              "Pending",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        height: MediaQuery.of(context).size.height / 8,
                        width: MediaQuery.of(context).size.width / 3.6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.lightGreenAccent.shade700,
                                Colors.green.shade500,
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            Image.asset(
                              "assets/images/approve.png",
                              height: 36,
                              width: 50,
                            ),
                            Text(
                              "$approved",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 17),
                            ),
                            Text(
                              "Approved",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        height: MediaQuery.of(context).size.height / 8,
                        width: MediaQuery.of(context).size.width / 3.6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.purple.shade400,
                                Colors.deepPurple.shade700
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            Image.asset(
                              "assets/images/user.png",
                              height: 36,
                              width: 50,
                            ),
                            Text(
                              "$user",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 17),
                            ),
                            Text(
                              "User",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        height: MediaQuery.of(context).size.height / 8,
                        width: MediaQuery.of(context).size.width / 3.6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomLeft,
                              colors: [
                                Color(0xFFFFE0B2),
                                Color(0xFFFFB74D),
                                Color(0xFFF57C00),
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            Image.asset(
                              "assets/images/claim1.png",
                              height: 36,
                              width: 50,
                            ),
                            Text(
                              "$claimCount",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 17),
                            ),
                            Text(
                              "Claimed",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Material(
                    elevation: 3.0,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) => Approve()));
                      },
                      child: Ink(
                        height: MediaQuery.of(context).size.height / 20,
                        width: MediaQuery.of(context).size.width / 2.4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.lightGreenAccent.shade700,
                                Colors.green.shade500,
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/images/approve.png",
                              height: 27,
                              width: 50,
                            ),
                            Text(
                              "Approve",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Material(
                    elevation: 3.0,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ManageUser()));
                      },
                      child: Ink(
                        height: MediaQuery.of(context).size.height / 20,
                        width: MediaQuery.of(context).size.width / 2.1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.purple.shade400,
                                Colors.deepPurple.shade700
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              "assets/images/person.png",
                              height: 27,
                              width: 40,
                            ),
                            Text(
                              "Manage User",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Material(
                    elevation: 3.0,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Report(),
                            ));
                      },
                      child: Ink(
                        height: MediaQuery.of(context).size.height / 20,
                        width: MediaQuery.of(context).size.width / 2.3,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFEA2113),
                                Color(0xFFD51A13),
                                Color(0xFFC11414)
                              ]),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey,
                                blurRadius: 1,
                                blurStyle: BlurStyle.solid),
                          ],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/images/report.png",
                              height: 27,
                              width: 50,
                            ),
                            Text(
                              "Report",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                  height: MediaQuery.of(context).size.height / 22,
                  width: MediaQuery.of(context).size.width,
                  child: Text(
                    "Recents Post",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 18),
                  )),
              isLoading
                  ? Center(child: CircularProgressIndicator())
                  : recentpost.isEmpty
                      ? Center(child: Text("No approved items"))
                      : Column(
                          children: [
                            for (var item in recentpost.length >= 3
                                ? recentpost.sublist(recentpost.length - 3)
                                : recentpost)
                              Card(
                                color: Colors.white,
                                margin: EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 6),
                                child: ListTile(
                                  leading: item['status'] == "approved"
                                      ? Icon(Icons.check_circle,
                                          color: Colors.green)
                                      : item['status'] == "rejected"
                                          ? Icon(Icons.close, color: Colors.red)
                                          : null,
                                  title: Text(
                                    item['claim'].toString().toLowerCase() ==
                                            'claimed'
                                        ? "${item['itemName']} has claimed"
                                        : "${item['itemName']} has ${item['status']}",
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/cal.png",
                                        fit: BoxFit.cover,
                                        height: 10,
                                        width: 10,
                                      ),
                                      SizedBox(
                                        width: 4,
                                      ),
                                      Text("${item['date'].toString()} "),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Image.asset(
                                        "assets/images/clock.png",
                                        fit: BoxFit.cover,
                                        height: 10,
                                        width: 10,
                                      ),
                                      SizedBox(
                                        width: 4,
                                      ),
                                      Text(" ${item['time'].toString()}"),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
            ],
          ),
        ),
      ),
    );
  }
}
