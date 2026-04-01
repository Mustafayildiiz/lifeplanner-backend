import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_servis.dart';
import '../utils/veri_store.dart';
import '../services/bildirim_servisi.dart';

class KayitOlSayfasi extends StatefulWidget {
  const KayitOlSayfasi({super.key});

  @override
  State<KayitOlSayfasi> createState() => _KayitOlSayfasiState();
}

class _KayitOlSayfasiState extends State<KayitOlSayfasi> {
  final TextEditingController _isimController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();
  final TextEditingController _sifreTekrarController = TextEditingController();

  DateTime? _dogumTarihi;
  final ApiServis _apiServis = ApiServis();
  bool _yukleniyor = false;

  void _kayitOl() async {
    if (_isimController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _sifreController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen tüm alanları doldurunuz.")));
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(_emailController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lütfen geçerli bir e-posta adresi giriniz! (Örn: isim@mail.com)"))
      );
      return;
    }

    if (_sifreController.text != _sifreTekrarController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Şifreler eşleşmiyor!")));
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      print("1. Adım: Kullanıcı Kaydı Başlıyor...");

      bool kayitBasarili = await _apiServis.kullaniciEkle(
          _isimController.text,
          _emailController.text,
          _sifreController.text,
          _dogumTarihi
      );

      if (kayitBasarili) {
        print("1. Adım Başarılı: Kayıt OK. Şimdi giriş yapılıyor...");

        await Future.delayed(const Duration(seconds: 1));

        KullaniciProfil? yeniKullanici = await _apiServis.girisYap(
            _emailController.text,
            _sifreController.text
        );

        if (yeniKullanici != null && yeniKullanici.id != null) {
          print("2. Adım Başarılı: Giriş yapıldı. ID: ${yeniKullanici.id}");

          if (_dogumTarihi != null) {
            print("Doğum tarihi tespit edildi: $_dogumTarihi. Hatırlatma hazırlanıyor...");

            DateTime simdi = DateTime.now();
            DateTime hedefTarih = DateTime(simdi.year, _dogumTarihi!.month, _dogumTarihi!.day, 9, 0);

            if (hedefTarih.isBefore(DateTime(simdi.year, simdi.month, simdi.day))) {
              hedefTarih = DateTime(simdi.year + 1, _dogumTarihi!.month, _dogumTarihi!.day, 9, 0);
            }

            print("Hedef Hatırlatma Tarihi: $hedefTarih");

            HatirlatmaModel dogumGunuModeli = HatirlatmaModel(
              id: null,
              metin: "Doğum Günü: ${_isimController.text}",
              aciklama: "İyi ki doğdun! 🎂🎁",
              saat: "09:00",
              tarih: hedefTarih,
              cuzdanMi: false,
              gelirMi: false,
              tekrar: TekrarModel(
                  siklik: TekrarSikligi.yil,
                  aralik: 1,
                  bitisTuru: BitisTuru.sonsuz
              ),
            );

            bool dbSonuc = await _apiServis.hatirlatmaEkle(yeniKullanici.id!, dogumGunuModeli);
            if(dbSonuc) print("Veritabanına Hatırlatma Eklendi.");
            else print("Veritabanına eklenirken hata oluştu!");

            int bildirimId = _isimController.text.hashCode;
            await BildirimServisi.bildirimPlanla(
              id: bildirimId,
              baslik: "Doğum Günü 🎉",
              icerik: "İyi ki doğdun ${_isimController.text}! Kendine bir hediye almayı unutma.",
              tarih: hedefTarih,
            );
            print("TELEFON BİLDİRİMİ KURULDU (Loglarda görünmeli)");

          } else {
            print("Doğum tarihi seçilmemiş, hatırlatma atlanıyor.");
          }

          if (!mounted) return;
          setState(() => _yukleniyor = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Kayıt Başarılı! Giriş yapabilirsiniz.")));
          Navigator.pop(context); // Giriş ekranına dön

        } else {
          print("HATA: Kayıt oldu ama otomatik giriş yapılamadı (Kullanıcı null döndü).");
          throw Exception("Giriş başarısız");
        }
      } else {
        print("HATA: Kullanıcı kaydı başarısız (Email kullanılıyor olabilir).");
        if (!mounted) return;
        setState(() => _yukleniyor = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("❌ Kayıt başarısız!")));
      }
    } catch (e) {
      print("BÜYÜK HATA: $e");
      if (!mounted) return;
      setState(() => _yukleniyor = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Bir hata oluştu: $e")));
    }
  }

  Future<void> _tarihSec() async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF2C4F81))),
        child: child!,
      ),
    );

    if (secilen != null) {
      setState(() => _dogumTarihi = secilen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          SizedBox(width: size.width, height: size.height, child: Image.asset('assets/arka_plan.png', fit: BoxFit.cover)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Kayıt Ol", style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.w600, color: const Color(0xFF2C4F81))),
                    const SizedBox(height: 10),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black),
                        children: const [
                          TextSpan(text: "LifePlanner", style: TextStyle(color: Color(0xFFF7A735))),
                          TextSpan(text: " ile hayatını planlamaya başla."),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildInputKutusu(_isimController, "İsim", Icons.person_outline),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _tarihSec,
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(color: const Color(0xFFE5E5E5), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(2, 2))]),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, color: Colors.black54),
                            const SizedBox(width: 15),
                            Text(_dogumTarihi == null ? "Doğum Tarihi" : "${_dogumTarihi!.day}.${_dogumTarihi!.month}.${_dogumTarihi!.year}", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF222222))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInputKutusu(_emailController, "E-Posta", Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 20),
                    _buildInputKutusu(_sifreController, "Şifre", Icons.lock_outline, sifreli: true),
                    const SizedBox(height: 20),
                    _buildInputKutusu(_sifreTekrarController, "Şifre tekrar", Icons.lock_outline, sifreli: true),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _yukleniyor ? null : _kayitOl,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2C4F81), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        child: _yukleniyor ? const CircularProgressIndicator(color: Colors.white) : Text("Kayıt Ol", style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(onPressed: () => Navigator.pop(context), child: Text("Giriş Yap", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black))),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputKutusu(TextEditingController controller, String hint, IconData ikon, {bool sifreli = false, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFE5E5E5), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(2, 2))]),
      child: TextField(controller: controller, obscureText: sifreli, keyboardType: keyboardType, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF222222)), decoration: InputDecoration(hintText: hint, hintStyle: GoogleFonts.inter(color: Colors.black54, fontSize: 18), prefixIcon: Icon(ikon, color: Colors.black54), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10))),
    );
  }
}