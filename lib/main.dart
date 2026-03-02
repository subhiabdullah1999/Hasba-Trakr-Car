import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ui/splash_page.dart';
import 'services/car_security_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await requestPermissions();
  // تأكد من تحديث رابط Firebase الخاص بك هنا
  FirebaseDatabase.instance.databaseURL = "https://car-location-67e15-default-rtdb.firebaseio.com/";

  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? carID = prefs.getString('car_id');

  runApp(MaterialApp(
    title: 'Hasba Car Device',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(), // تطبيق الجهاز يفضل أن يكون داكن دائماً
    home: SplashScreen(savedID: carID, userType: 'device'),
  ));
}