import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiju_charity_app/rashikh/rashik_homepage.dart';
import 'login_page.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late SharedPreferences prefs;

  Future<void> localDB() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    localDB();
    Timer(const Duration(seconds: 0), () {
      var user = prefs.getString("phone_number");
      if (user == null) {
        callRemoveUntil(const LoginPage(), context);
      } else {
        callRemoveUntil(const RashikHomePage(), context);
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SizedBox(
        height: height,
        width: width,
        // color: cDarkTheme,
      ),
    );
  }
}
callRemoveUntil(var className, var context){
  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
  className), (Route<dynamic> route) => true);
}