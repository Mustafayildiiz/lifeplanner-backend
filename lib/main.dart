import 'package:flutter/material.dart';
import 'package:lifeplanner/pages/navigasyon_sayfasi.dart';
import 'package:lifeplanner/pages/profil_secim_sayfasi.dart';
import 'pages/giris_sayfasi.dart';
import 'pages/ana_sayfa.dart';
import 'services/bildirim_servisi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BildirimServisi.baslat();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LifePlanner',
      theme: ThemeData(
        fontFamily: 'Inter',
        useMaterial3: true,
      ),
      home: const ProfilSecimSayfasi(),
    );
  }
}