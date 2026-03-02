import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:hasba_trakar_car/services/car_security_service.dart';
import 'package:hasba_trakar_car/ui/car_device_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTypeSelector extends StatefulWidget {
  const AppTypeSelector({super.key});
  @override
  State<AppTypeSelector> createState() => _AppTypeSelectorState();
}

class _AppTypeSelectorState extends State<AppTypeSelector> {
  final TextEditingController _idController = TextEditingController();
  final CarSecurityService _service = CarSecurityService(); 

  // تم تعديل الدالة لتقبل فقط إعداد الجهاز
  void _setupAsDevice() async {
    if (_idController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إدخال رقم هاتف شريحة السيارة (المعرف)")),
      );
      return;
    }

    String carId = _idController.text;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // حفظ البيانات الضرورية لعمل النظام في الخلفية
    await prefs.setString('car_id', carId);
    await prefs.setString('user_type', 'device'); // تثبيت النوع كجهاز دائماً

    // تفعيل مستمع الأوامر فوراً (ضروري جداً لاستقبال أوامر الأدمن)
    _service.startListeningForCommands(carId);

    // التأكد من وجود إعدادات الحساسية الافتراضية في Firebase للسيارة الجديدة
    FirebaseDatabase.instance.ref().child('devices/$carId/sensitivity').get().then((snapshot) {
      if (!snapshot.exists) {
        FirebaseDatabase.instance.ref().child('devices/$carId/sensitivity').set(20);
      }
    });

    if (!mounted) return;
    
    // الانتقال مباشرة لصفحة الجهاز
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (context) => const CarAppDevice())
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // طابع داكن رسمي للجهاز
      body: Center( // جعل المحتوى في المنتصف تماماً
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.settings_remote, size: 100, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                "إعداد جهاز التتبع",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Text(
                "HASBA TRACKER - DEVICE SETUP",
                style: TextStyle(fontSize: 12, color: Colors.blue, letterSpacing: 1.2),
              ),
              const SizedBox(height: 50),
              TextField(
                controller: _idController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: "أدخل رقم هاتف الشريحة",
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white10,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              _btn(
                "تفعيل كجهاز تتبع وحماية", 
                Icons.vibration, 
                Colors.blue.shade900, 
                _setupAsDevice
              ),
              const SizedBox(height: 40),
              const Text(
                "ملاحظة: سيقوم هذا التطبيق بمراقبة الحساسات وإرسال الإشعارات إلى تطبيق الأدمن المرتبط بنفس الرقم.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(String t, IconData i, Color c, VoidCallback onPress) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 65), 
        backgroundColor: c,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
      ),
      onPressed: onPress,
      icon: Icon(i, color: Colors.white),
      label: Text(
        t, 
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}