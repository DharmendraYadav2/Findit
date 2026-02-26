import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:findit/Admin/AdminHome.dart';
import 'package:findit/Forget.dart';
import 'package:findit/Signup.dart';
import 'package:findit/Student/Home.dart';
import 'package:findit/function/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class StLogin extends StatefulWidget {
  const StLogin({super.key});

  @override
  State<StLogin> createState() => _StLoginState();
}

class _StLoginState extends State<StLogin> with SingleTickerProviderStateMixin {
  bool remember = false;
  late TabController _tabController;
  String stemail = "";
  String stpassword = "";
  String ademail = "";
  String adpassword = "";
  bool _isLoading = false;

  bool _isObscure = true;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /*Future<void> signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignIn _googleSignIn = GoogleSignIn();

      // 🔹 Ensure account picker shows every time
      await _googleSignIn.signOut();

      // Start Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return; // user cancelled

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      final username = userCredential.user!.displayName ??
          userCredential.user!.email ??
          "users";

      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({
        "email": userCredential.user!.email,
        "username": username,
        "lastLogin": FieldValue.serverTimestamp(),
        "Role": "student",
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Signed in successfully as $username")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => St_Home(username: username),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google Sign-In failed: $e")),
      );
    }
  }*/

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> updateLastLogin() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .update({
        "lastLogin": FieldValue.serverTimestamp(), // stores current timestamp
      });
    }
  }

  Widget studentLoginUI() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding:
                  EdgeInsets.only(top: MediaQuery.of(context).size.height / 39),
              child: Text(
                "Student Login",
                style: TextStyle(
                    color: Colors.blue[900],
                    fontWeight: FontWeight.bold,
                    fontSize: 30),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 20,
        ),
        Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(
                    left: MediaQuery.of(context).size.width / 14,
                    right: MediaQuery.of(context).size.width / 14),
                child: TextFormField(
                  enabled: !_isLoading,
                  key: ValueKey("email"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Email';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    stemail = value!;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    labelText: 'Email',
                    floatingLabelStyle: TextStyle(color: Colors.blue[900]),
                    filled: true,
                    suffixIcon: Icon(
                      Icons.person,
                      color: Colors.blue[900],
                    ),
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.blue.shade900),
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
                  key: ValueKey("password"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    stpassword = value!;
                  },
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    labelText: 'Password',
                    floatingLabelStyle: TextStyle(color: Colors.blue[900]),
                    filled: true,
                    suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isObscure = !_isObscure;
                          });
                        },
                        icon: Icon(
                          _isObscure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.blue[900],
                        )),
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.blue.shade900)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 8,
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: MediaQuery.of(context).size.width / 12,
                  right: MediaQuery.of(context).size.width / 14,
                ),
                child: Row(
                  children: [
                    /*Checkbox(
                      value: remember,
                      activeColor: Colors.blue[900],
                      onChanged: (bool? value) {
                        setState(() {
                          remember = value ?? false;
                        });
                      },
                    )*/
                    /*Text(
                      "Remember me",
                      style: TextStyle(
                        color: Colors.blue[900],
                        fontSize: 13,
                      ),
                    ),*/
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Forget_pass(),
                          ),
                        );
                      },
                      child: Text(
                        "Forget Password ?",
                        style: TextStyle(
                          color: Colors.blue[900],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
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
                          _formKey.currentState!.save();
                          setState(() => _isLoading = true); // show loader

                          try {
                            // Make sure log_in is async and returns Future<String>
                            String mess =
                                await log_in(context, stemail, stpassword);

                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(mess)));

                            _formKey.currentState!.reset();
                          } catch (e) {
                          } finally {
                            setState(() => _isLoading = false);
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
                        colors: [Colors.blue.shade600, Colors.blue.shade900],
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
                              "Login",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              /*GestureDetector(
                onTap: () {
                  /*signInWithGoogle(context);*/
                },
                child: Material(
                  borderRadius: BorderRadius.circular(10),
                  elevation: 2.0,
                  child: Container(
                    height: MediaQuery.of(context).size.height / 14,
                    width: MediaQuery.of(context).size.width / 1.2,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/images/google.png",
                          fit: BoxFit.contain,
                          height: 30,
                          width: 50,
                        ),
                        Text(
                          "Continue with Google",
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              )*/
            ],
          ),
        )
      ],
    );
  }

  Widget AdminLoginUI() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding:
                  EdgeInsets.only(top: MediaQuery.of(context).size.height / 39),
              child: Text(
                "Admin Login",
                style: TextStyle(
                    color: Colors.blue[900],
                    fontWeight: FontWeight.bold,
                    fontSize: 30),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 20,
        ),
        Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(
                    left: MediaQuery.of(context).size.width / 14,
                    right: MediaQuery.of(context).size.width / 14),
                child: TextFormField(
                  enabled: !_isLoading,
                  key: ValueKey('email'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Email';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    ademail = value!;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    labelText: 'Email',
                    floatingLabelStyle: TextStyle(color: Colors.blue[900]),
                    filled: true,
                    suffixIcon: Icon(
                      Icons.person,
                      color: Colors.blue[900],
                    ),
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.blue.shade900),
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
                  key: ValueKey('password'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    adpassword = value!;
                  },
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    labelText: 'Password',
                    floatingLabelStyle: TextStyle(color: Colors.blue[900]),
                    filled: true,
                    suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isObscure = !_isObscure;
                          });
                        },
                        icon: Icon(
                          _isObscure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.blue[900],
                        )),
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.blue.shade900)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 8,
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: MediaQuery.of(context).size.width / 12,
                  right: MediaQuery.of(context).size.width / 14,
                ),
                child: Row(
                  children: [
                    /*Checkbox(
                      value: remember,
                      activeColor: Colors.blue[900],
                      onChanged: (bool? value) {
                        setState(() {
                          remember = value ?? false;
                        });
                      },
                    )*/
                    /*Text(
                      "Remember me",
                      style: TextStyle(
                        color: Colors.blue[900],
                        fontSize: 13,
                      ),
                    ),*/
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Forget_pass(),
                          ),
                        );
                      },
                      child: Text(
                        "Forget Password ?",
                        style: TextStyle(
                          color: Colors.blue[900],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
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
                          _formKey.currentState!.save();
                          setState(() => _isLoading = true); // show loader

                          try {
                            // Make sure log_in is async and returns Future<String>
                            String mess =
                                await Adminlog_in(context, ademail, adpassword);

                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(mess)));

                            _formKey.currentState!.reset();
                          } catch (e) {
                          } finally {
                            setState(() => _isLoading = false);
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
                        colors: [Colors.blue.shade600, Colors.blue.shade900],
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
                              "Login",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              /*GestureDetector(
                onTap: () {

                },
                child: Material(
                  borderRadius: BorderRadius.circular(10),
                  elevation: 2.0,
                  child: Container(
                    height: MediaQuery.of(context).size.height / 14,
                    width: MediaQuery.of(context).size.width / 1.2,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/images/google.png",
                          fit: BoxFit.contain,
                          height: 30,
                          width: 50,
                        ),
                        Text(
                          "Continue with Google",
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              )*/
            ],
          ),
        )
      ],
    );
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
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => signup()));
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
                      top: MediaQuery.of(context).size.height / 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Fin",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold),
                      ),
                      RotatedBox(
                          quarterTurns: 3,
                          child: Icon(
                            Icons.search_sharp,
                            size: 45,
                            color: Colors.white,
                          )),
                      Text(
                        "it",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 40,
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
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.blue[900],
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.blue[900],
                      tabs: const [
                        Tab(text: "Student"),
                        Tab(text: "Admin"),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(controller: _tabController, children: [
                        studentLoginUI(),
                        AdminLoginUI(),
                      ]),
                    )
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
