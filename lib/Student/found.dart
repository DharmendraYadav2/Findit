import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import '../function/data.dart';
import 'Home.dart';

class Found extends StatefulWidget {
  const Found({super.key});

  @override
  State<Found> createState() => _FoundState();
}

class _FoundState extends State<Found> {
  bool _isLoading = false;

  final List<String> category = [
    "Bag",
    "Umbrella",
    "Mobile",
    "Wallet",
    "Id card",
    "Bottle",
    "Book",
    "other"
  ];
  final List<String> person = [
    "Admin Office",
    "Library Staff",
  ];
  String? selectcategory;
  String? handoverlocation;
  File? _image;
  final picker = ImagePicker();
  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: Colors.blue[900]),
                title: const Text("Camera"),
                onTap: () async {
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.camera);
                  if (pickedFile != null) {
                    setState(() {
                      _image = File(pickedFile.path);
                    });
                  }
                  Navigator.pop(context); // close sheet
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: Colors.purple),
                title: const Text("Gallery"),
                onTap: () async {
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    setState(() {
                      _image = File(pickedFile.path);
                    });
                  }
                  Navigator.pop(context); // close sheet
                },
              ),
            ],
          ),
        );
      },
    );
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String itemname = '';
  String sel_cat = '';
  String sel_dt = '';
  String location = '';
  String des = '';
  String submitloc = '';
  TextEditingController dt = TextEditingController();
  Future<void> _pickdt() async {
    DateTime now = DateTime.now();
    DateTime? pickdt = await showDatePicker(
      initialDate: now,
      context: context,
      firstDate: DateTime(now.year, now.month, 1),
      lastDate: DateTime(now.year, now.month + 1, 0),
    );
    if (pickdt != null) {
      sel_dt = "${pickdt.day}/${pickdt.month}/${pickdt.year}";
      dt.text = sel_dt;
    }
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
                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).size.height / 18),
                      child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(
                            Icons.arrow_back,
                            size: 40,
                            color: Colors.white,
                          )),
                    )
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height / 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Submit Found Item",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold),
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
            child: Material(
              elevation: 3.0,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              child: Container(
                height: double.infinity,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30))),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Padding(
                            padding: EdgeInsets.only(
                                top: MediaQuery.of(context).size.height / 20),
                            child: Container(
                              height: MediaQuery.of(context).size.height / 7,
                              width: MediaQuery.of(context).size.width / 3.5,
                              decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2)),
                              child: _image == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          "assets/images/cam.png",
                                          height: 40,
                                          width: 40,
                                        ),
                                        SizedBox(height: 5),
                                        Text("Pick Image",
                                            style:
                                                TextStyle(color: Colors.black)),
                                      ],
                                    )
                                  : Image.file(
                                      _image!,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width / 14,
                              right: MediaQuery.of(context).size.width / 14),
                          child: TextFormField(
                            enabled: !_isLoading,
                            key: ValueKey('itemname'),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your itemname';
                              }
                              if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                                return 'Item name must contain only letters';
                              }
                              return null;
                            },
                            onSaved: (value) {
                              itemname = value!;
                            },
                            decoration: InputDecoration(
                              hintText: 'Enter Item Name',
                              labelText: 'Item Name',
                              floatingLabelStyle:
                                  TextStyle(color: Colors.blue[900]),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(
                                Icons.inventory_2_outlined,
                                color: Colors.blue[900],
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.blue.shade900),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width / 14,
                              right: MediaQuery.of(context).size.width / 14),
                          child: DropdownButtonFormField(
                            value: selectcategory,
                            hint: Text("Select Category"),
                            decoration: InputDecoration(
                              fillColor: Colors.white,
                              filled: true,
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.blue.shade900),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please select a category";
                              }
                              return null;
                            },
                            onSaved: (value) {
                              sel_cat = value!;
                            },
                            key: ValueKey("selectcat"),
                            items: category.map((cat) {
                              return DropdownMenuItem(
                                  value: cat,
                                  child:
                                      SizedBox(width: 120, child: Text(cat)));
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectcategory = value;
                              });
                            },
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width / 14,
                              right: MediaQuery.of(context).size.width / 14),
                          child: TextFormField(
                            enabled: !_isLoading,
                            controller: dt,
                            key: ValueKey("date"),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please select a category";
                              }
                              return null;
                            },
                            onSaved: (value) {
                              sel_dt = value!;
                            },
                            readOnly: true,
                            onTap: _pickdt,
                            decoration: InputDecoration(
                              hintText: 'Select Date',
                              labelText: 'Select Date',
                              floatingLabelStyle:
                                  TextStyle(color: Colors.blue[900]),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(
                                Icons.calendar_month_outlined,
                                color: Colors.blue[900],
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.blue.shade900),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width / 14,
                              right: MediaQuery.of(context).size.width / 14),
                          child: TextFormField(
                            enabled: !_isLoading,
                            key: ValueKey("location"),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter location";
                              }
                              int wordCount =
                                  value.trim().split(RegExp(r'\s+')).length;
                              if (wordCount > 20) {
                                return "Maximum 20 words allowed";
                              }
                              return null;
                            },
                            onSaved: (newValue) {
                              location = newValue!;
                            },
                            decoration: InputDecoration(
                              hintText: 'Location',
                              labelText: 'Location',
                              floatingLabelStyle:
                                  TextStyle(color: Colors.blue[900]),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: Icon(
                                Icons.location_on_outlined,
                                color: Colors.blue[900],
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.blue.shade900),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width / 14,
                              right: MediaQuery.of(context).size.width / 14),
                          child: SizedBox(
                            height: 80,
                            child: TextFormField(
                              enabled: !_isLoading,
                              key: ValueKey("description"),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter description";
                                }
                                int wordCount =
                                    value.trim().split(RegExp(r'\s+')).length;
                                if (wordCount > 50) {
                                  return "Maximum 50 words allowed";
                                }
                                return null;
                              },
                              onSaved: (newValue) {
                                des = newValue!;
                              },
                              decoration: InputDecoration(
                                hintText: 'Description',
                                labelText: 'Description',
                                floatingLabelStyle:
                                    TextStyle(color: Colors.blue[900]),
                                filled: true,
                                fillColor: Colors.white,
                                suffixIcon: Icon(
                                  Icons.description_outlined,
                                  color: Colors.blue[900],
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.blue.shade900),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width / 14,
                              right: MediaQuery.of(context).size.width / 14),
                          child: DropdownButtonFormField(
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a location';
                              }
                              return null;
                            },
                            onSaved: (newValue) {
                              submitloc = newValue!;
                            },
                            value: handoverlocation,
                            decoration: InputDecoration(
                              hintText: 'Where did you submit this item?',
                              fillColor: Colors.white,
                              filled: true,
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.blue.shade900),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: person.map((cat) {
                              return DropdownMenuItem(
                                  value: cat,
                                  child:
                                      SizedBox(width: 120, child: Text(cat)));
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                handoverlocation = value;
                              });
                            },
                          ),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        GestureDetector(
                          onTap: _isLoading
                              ? null
                              : () async {
                                  if (_formKey.currentState!.validate()) {
                                    if (_image == null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text("Please select an image")),
                                      );
                                      return;
                                    }

                                    _formKey.currentState!.save();
                                    setState(
                                        () => _isLoading = true); // show loader

                                    try {
                                      // Make sure Founditem is async
                                      await Founditem(
                                        itemname.trim(),
                                        sel_cat,
                                        sel_dt,
                                        location.trim(),
                                        des.trim(),
                                        submitloc,
                                        _image,
                                      );

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text("Successfully submitted")),
                                      );

                                      // Reset all fields
                                      setState(() {
                                        _formKey.currentState!.reset();
                                        _image = null;
                                        selectcategory = null;
                                        handoverlocation = null;
                                        dt.text = '';
                                      });
                                    } catch (e) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text("Error: $e")),
                                      );
                                    } finally {
                                      setState(() =>
                                          _isLoading = false); // hide loader
                                    }
                                  }
                                },
                          child: Material(
                            borderRadius: BorderRadius.circular(10),
                            elevation: 2.0,
                            child: Container(
                              height: MediaQuery.of(context).size.height / 14,
                              width: MediaQuery.of(context).size.width / 1.2,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.topRight,
                                  colors: [
                                    Colors.blue.shade600,
                                    Colors.blue.shade900
                                  ],
                                ),
                              ),
                              child: Center(
                                child: _isLoading
                                    ? SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3,
                                        ),
                                      )
                                    : Text(
                                        "Submit",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold),
                                      ),
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
