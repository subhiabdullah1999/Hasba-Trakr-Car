import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart'; // مكتبة الصلاحيات
import '../services/car_security_service.dart';
import 'car_device_page.dart';
import 'type_selctor_page.dart'; // ستحتاجه فقط إذا لم يكن هناك ID مخزن

class SplashScreen extends StatefulWidget {
  final String? savedID;
  final String? userType;
  const SplashScreen({super.key, this.savedID, this.userType});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  void _initializeApp() async {
    // طلب كافة الصلاحيات (نفس الدالة الأصلية في main)
    await requestPermissions();

    if (widget.savedID != null) {
       CarSecurityService().startListeningForCommands(widget.savedID!);
    }

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      if (widget.savedID != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const CarAppDevice()));
      } else {
        // في حال عدم وجود رقم هاتف مسجل يذهب لصفحة الإعداد الأول
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AppTypeSelector()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 100, color: Colors.blue),
            const SizedBox(height: 20),
            const Text("HASBA TRACKER - DEVICE", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.blue),
          ],
        ),
      ),
    );
  }
}

Future<void> requestPermissions() async {
  // 1. طلب الصلاحيات العادية أولاً
  Map<Permission, PermissionStatus> statuses = await [
    Permission.location,      // الموقع
    Permission.notification,  // الإشعارات
    Permission.sensors,       // الحساسات
    Permission.phone,         // الاتصال
  ].request();

  // 2. إذا تم قبول الموقع العادي، نطلب الآن "الموقع دائماً" و "تجاهل تحسين البطارية"
  if (statuses[Permission.location]!.isGranted) {
    await Permission.locationAlways.request();
  }

  // 3. طلب استثناء البطارية (ضروري جداً لجهاز Redmi)
  if (!await Permission.ignoreBatteryOptimizations.isGranted) {
    await Permission.ignoreBatteryOptimizations.request();
  }
  
  print("✅ تم تحديث كافة الصلاحيات: $statuses");
}