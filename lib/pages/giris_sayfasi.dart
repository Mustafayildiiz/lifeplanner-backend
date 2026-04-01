import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifeplanner/pages/sifremi_unuttum_sayfasi.dart';
import '../services/api_servis.dart';
import '../utils/veri_store.dart';
import 'ana_sayfa.dart';
import 'cuzdan_sayfasi.dart';
import 'navigasyon_sayfasi.dart';

class GirisSayfasi extends StatefulWidget {
  final KullaniciProfil? secilenProfil;

  const GirisSayfasi({super.key, this.secilenProfil});

  @override
  State<GirisSayfasi> createState() => _GirisSayfasiState();
}

class _GirisSayfasiState extends State<GirisSayfasi> {
  final TextEditingController _isimController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();

  final ApiServis _apiServis = ApiServis();
  bool _yukleniyor = false;

  @override
  void initState() {
    super.initState();
    if (widget.secilenProfil != null) {
      _isimController.text = widget.secilenProfil!.isim;
    }
  }

  void _girisYap() async {
    if (_isimController.text.isEmpty || _sifreController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen bilgileri doldurunuz.")),
      );
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      var kullanicilar = await _apiServis.kullanicilariGetir();

      KullaniciProfil? bulunan = kullanicilar.firstWhere(
        (k) => k.isim.toLowerCase() == _isimController.text.toLowerCase(),
        orElse: () =>
            KullaniciProfil(isim: "", avatarYolu: ""),
      );

      setState(() => _yukleniyor = false);


      if (bulunan.id != null && bulunan.sifre == _sifreController.text) {
        print("Giriş Başarılı: ${bulunan.isim}");
        VeriStore.kullaniciSec(bulunan);

        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  NavigasyonSayfasi(kullaniciIsmi: bulunan.isim),
            ),
            (route) => false,
          );
        }
      } else {
        if (mounted) {
          String hataMesaji = "Kullanıcı bulunamadı!";
          if (bulunan.id != null && bulunan.sifre != _sifreController.text) {
            hataMesaji = "Şifre yanlış!";
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(hataMesaji),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _yukleniyor = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bağlantı hatası: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            width: size.width,
            height: size.height,
            child: Image.asset('assets/arka_plan.png', fit: BoxFit.cover),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Giriş Yap",
                      style: GoogleFonts.inter(
                        fontSize: 40,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C4F81),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF000000),
                          ),
                          children: const [
                            TextSpan(
                              text: "LifePlanner",
                              style: TextStyle(color: Color(0xFFF7A735)),
                            ),
                            TextSpan(text: " hesabına giriş yap."),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),

                    // İSİM INPUT
                    _buildInputKutusu(
                      controller: _isimController,
                      hint: "İsim",
                      ikon: Icons.person_outline,
                    ),
                    const SizedBox(height: 20),

                    // ŞİFRE INPUT
                    _buildInputKutusu(
                      controller: _sifreController,
                      hint: "Şifre",
                      ikon: Icons.lock_outline,
                      sifreli: true,
                    ),

                    const SizedBox(height: 50),

                    SizedBox(
                      width: 340,
                      height: 80,
                      child: ElevatedButton(
                        onPressed: _yukleniyor ? null : _girisYap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C4F81),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                        ),
                        child: _yukleniyor
                            ? const CircularProgressIndicator(
                                color: Color(0xFFF5F5F5),
                              )
                            : Text(
                                "Giriş Yap",
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFF5F5F5),
                                ),
                              ),
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SifremiUnuttumSayfasi(),
                          ),
                        );
                      },
                      child: Text(
                        "Şifremi Unuttum?",
                        style: GoogleFonts.inter(color: Colors.grey[700]),
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Geri Dön",
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF222222),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputKutusu({
    required TextEditingController controller,
    required String hint,
    required IconData ikon,
    bool sifreli = false,
  }) {
    return Container(
      width: 362,
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E5E5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            offset: const Offset(4, 4),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        obscureText: sifreli,
        style: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF222222),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            color: Colors.black54,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(ikon, color: Colors.black54),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}
