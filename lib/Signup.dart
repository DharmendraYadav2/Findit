import 'dart:async';

import 'package:findit/Login.dart';
import 'package:findit/function/auth.dart';
import 'package:findit/verifyemail.dart';
import 'package:flutter/material.dart';

import 'Forget.dart';
import 'onboard.dart';

class signup extends StatefulWidget {
  const signup({super.key});

  @override
  State<signup> createState() => _signupState();
}

class _signupState extends State<signup> {
  String username = "";

  String email = "";
  String password = "";
  bool _obsecure = true;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    String mess = await sign_up(context, username, email, password);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Sign Successfully")));

    _formKey.currentState!.reset();
    setState(() => _isLoading = false);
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
                          onTap: () {},
                          child: GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            OnboardingPage()));
                              },
                              child: Icon(
                                Icons.arrow_back,
                                size: 40,
                                color: Colors.white,
                              ))),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                              top: MediaQuery.of(context).size.height / 39),
                          child: Text(
                            "Signup",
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
                              key: ValueKey("name"),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
                                } else if (value.toString().length < 3) {
                                  return 'Username is to Small';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                username = value!;
                              },
                              decoration: InputDecoration(
                                labelText: 'Enter your UserName',
                                floatingLabelStyle:
                                    TextStyle(color: Colors.blue[900]),
                                filled: true,
                                suffixIcon: Icon(
                                  Icons.person,
                                  color: Colors.blue[900],
                                ),
                                fillColor: Colors.white,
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
                            height: 10,
                          ),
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
                                } else if (!(value.toString().contains("@"))) {
                                  return 'Invalid Email';
                                } else {
                                  return null;
                                }
                              },
                              onSaved: (value) {
                                email = value!;
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter your email',
                                labelText: 'Email',
                                floatingLabelStyle:
                                    TextStyle(color: Colors.blue[900]),
                                filled: true,
                                suffixIcon: Icon(
                                  Icons.email,
                                  color: Colors.blue[900],
                                ),
                                fillColor: Colors.white,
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
                            height: 10,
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
                                if (value.length < 6) {
                                  return 'Password must be at least 8 characters';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                password = value!;
                              },
                              obscureText: _obsecure,
                              decoration: InputDecoration(
                                hintText: 'Enter your password',
                                labelText: 'Password',
                                floatingLabelStyle:
                                    TextStyle(color: Colors.blue[900]),
                                filled: true,
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obsecure = !_obsecure;
                                    });
                                  },
                                  icon: Icon(
                                    _obsecure
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.blue[900],
                                  ),
                                ),
                                fillColor: Colors.white,
                                focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.blue.shade900)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      _formKey.currentState!.save();
                                      setState(() => _isLoading = true);
                                      try {
                                        String mess = await sign_up(
                                            context, username, email, password);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                                SnackBar(content: Text(mess)));
                                      } catch (e) {
                                        _formKey.currentState!.reset();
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
                                          "Sign up",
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
                            height: 15,
                          ),
                          TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => StLogin(),
                                    ));
                              },
                              child: Text(
                                "Already Sign up ? Login",
                                style: TextStyle(color: Colors.blue[900]),
                              ))
                        ],
                      ),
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
