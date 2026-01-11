import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gadgets/screens/checkoutpage.dart';
import 'package:gadgets/screens/login.dart';
import 'package:gadgets/screens/productpage.dart';
import 'package:gadgets/screens/register.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:gadgets/utill/recentlyviewed.dart';

import 'screens/home.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: FirebaseOptions(
      apiKey: "AIzaSyCFQLLL8a_4sqqFZMuCOW41E7IJfPH4v4M",
      appId:  "1:856276416659",
      messagingSenderId: "856276416659",
      projectId: "whatsapp-dd9b9",
      storageBucket: "whatsapp-dd9b9.appspot.com",
  )
  );

  runApp(Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false,
      home: Home(),);
  }
}
