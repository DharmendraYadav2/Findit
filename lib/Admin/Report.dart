import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../function/data.dart';

class Report extends StatefulWidget {
  const Report({super.key});

  @override
  State<Report> createState() => _ReportState();
}

class _ReportState extends State<Report> {
  String dt = "Select Date";

  // Pick month
  Future<void> _pickDate() async {
    DateTime now = DateTime.now();

    // Normal calendar
    DateTime? pickdt = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickdt != null) {
      // Format as d/m/yyyy
      String formattedDate = "${pickdt.day}/${pickdt.month}/${pickdt.year}";

      setState(() {
        dt = formattedDate; // store full date string
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Top blue header
          Container(
            height: MediaQuery.of(context).size.height,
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
                        "Report",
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

          // White body
          Padding(
            padding:
                EdgeInsets.only(top: MediaQuery.of(context).size.height / 3.5),
            child: Material(
              elevation: 3.0,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    // Month & Year selectors
                    Row(
                      children: [
                        const SizedBox(width: 20),
                        GestureDetector(
                          onTap: _pickDate,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height / 18,
                            width: MediaQuery.of(context).size.width / 3,
                            child: Card(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.calendar_month_outlined),
                                  Text(dt,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Table
                    Expanded(
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: getAllLostFoundReport(selectedDate: dt),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          if (snapshot.hasError) {
                            return Center(
                                child: Text("Error: ${snapshot.error}"));
                          }

                          final data = snapshot.data ?? [];

                          int totalLost = 0;
                          int totalFound = 0;
                          int totalClaimed = 0;
                          for (var row in data) {
                            totalLost += ((row["lost"] ?? 0) as num).toInt();
                            totalFound += ((row["found"] ?? 0) as num).toInt();
                            totalClaimed +=
                                ((row["claimed"] ?? 0) as num).toInt();
                          }

                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text("Lost: $totalLost",
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                    Text("Found: $totalFound",
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                    Text("Claimed: $totalClaimed",
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),

                              // Table
                              data.isEmpty
                                  ? const Center(
                                      child: Text(
                                        "No record",
                                        style: TextStyle(
                                            fontStyle: FontStyle.italic,
                                            color: Colors.grey),
                                      ),
                                    )
                                  : Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            left: 5, right: 5),
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.vertical,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: DataTable(
                                              border:
                                                  TableBorder.all(width: 1.5),
                                              columns: const [
                                                DataColumn(
                                                    label: Text("Name",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16))),
                                                DataColumn(
                                                    label: Text("Email",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16))),
                                                DataColumn(
                                                    label: Text("Total Lost",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16))),
                                                DataColumn(
                                                    label: Text("Total Found",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16))),
                                                DataColumn(
                                                    label: Text("Total Claimed",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16))),
                                              ],
                                              rows: data.map((row) {
                                                return DataRow(cells: [
                                                  DataCell(Text(
                                                      row["username"] ?? "")),
                                                  DataCell(
                                                      Text(row["email"] ?? "")),
                                                  DataCell(Text(
                                                      row["lost"].toString())),
                                                  DataCell(Text(
                                                      row["found"].toString())),
                                                  DataCell(Text(row["claimed"]
                                                      .toString())),
                                                ]);
                                              }).toList(),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          );
                        },
                      ),
                    )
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
