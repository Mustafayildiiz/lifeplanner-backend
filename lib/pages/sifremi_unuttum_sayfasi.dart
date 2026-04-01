import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_servis.dart';

class SifremiUnuttumSayfasi extends StatefulWidget {
  const SifremiUnuttumSayfasi({super.key});

  @override
  State<SifremiUnuttumSayfasi> createState() => _SifremiUnuttumSayfasiState();
}

class _SifremiUnuttumSayfasiState extends State<SifremiUnuttumSayfasi> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _kodController = TextEditingController();
  final TextEditingController _yeniSifreController = TextEditingController();

  final ApiServis _apiServis = ApiServis();

  int _adim = 1;
  bool _yukleniyor = false;

  void _kodGonder() async {
    if (_emailController.text.isEmpty) return;

    setState(() => _yukleniyor = true);
    bool sonuc = await _apiServis.sifreSifirlamaKoduIste(_emailController.text);
    setState(() => _yukleniyor = false);

    if (sonuc) {
      setState(() => _adim = 2);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kod gönderildi! Java konsoluna bakınız.")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bu email ile kayıtlı kullanıcı bulunamadı.")));
    }
  }

  void _sifreyiDegistir() async {
    if (_kodController.text.isEmpty || _yeniSifreController.text.isEmpty) return;

    setState(() => _yukleniyor = true);
    bool sonuc = await _apiServis.sifreyiYenile(_emailController.text, _kodController.text, _yeniSifreController.text);
    setState(() => _yukleniyor = false);

    if (sonuc) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Şifre başarıyla değiştirildi! Giriş yapabilirsiniz.")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kod hatalı veya süre aşımı.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Şifre Sıfırlama", style: GoogleFonts.inter())),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_adim == 1) ...[
              const Icon(Icons.lock_reset, size: 80, color: Color(0xFF2C4F81)),
              const SizedBox(height: 20),
              Text("E-Posta Adresinizi Girin", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("Size 4 haneli bir doğrulama kodu göndereceğiz (Konsola).", textAlign: TextAlign.center, style: GoogleFonts.inter(color: Colors.grey)),
              const SizedBox(height: 30),
              _input(_emailController, "E-Posta", Icons.email),
              const SizedBox(height: 20),
              _buton("Kod Gönder", _kodGonder),
            ] else ...[
              const Icon(Icons.mark_email_read, size: 80, color: Color(0xFFF7A735)),
              const SizedBox(height: 20),
              Text("Kodu ve Yeni Şifreyi Girin", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              _input(_kodController, "4 Haneli Kod", Icons.numbers, keyboard: TextInputType.number),
              const SizedBox(height: 15),
              _input(_yeniSifreController, "Yeni Şifre", Icons.lock, sifreli: true),
              const SizedBox(height: 20),
              _buton("Şifreyi Değiştir", _sifreyiDegistir),
            ]
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String hint, IconData i, {bool sifreli = false, TextInputType keyboard = TextInputType.text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
      child: TextField(controller: c, obscureText: sifreli, keyboardType: keyboard, decoration: InputDecoration(border: InputBorder.none, hintText: hint, prefixIcon: Icon(i))),
    );
  }

  Widget _buton(String text, VoidCallback onk) {
    return SizedBox(
      width: double.infinity, height: 50,
      child: ElevatedButton(
        onPressed: _yukleniyor ? null : onk,
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2C4F81), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: _yukleniyor ? const CircularProgressIndicator(color: Colors.white) : Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
    );
  }
}