import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifeplanner/pages/profil_secim_sayfasi.dart';
import '../utils/veri_store.dart';
import '../services/api_servis.dart';
import 'hatirlatma_detay_sayfasi.dart';
import 'cuzdan_detay_sayfasi.dart';
import 'giris_sayfasi.dart';

class AnaSayfa extends StatefulWidget {
  final String kullaniciIsmi;
  final VoidCallback onCuzdanaGecis;

  const AnaSayfa({
    super.key,
    required this.kullaniciIsmi,
    required this.onCuzdanaGecis,
  });

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  late String _saat;
  late String _dakika;
  late Timer _zamanlayici;
  final ApiServis _apiServis = ApiServis();

  @override
  void initState() {
    super.initState();
    _zamanGuncelle();
    _verileriGetir();

    _zamanlayici = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) _zamanGuncelle();
    });
  }

  void _verileriGetir() async {
    if (VeriStore.aktifKullanici == null || VeriStore.aktifKullanici!.id == null) return;

    print("Veriler çekiliyor (Cüzdan + Hatırlatmalar)...");


    var islemler = await _apiServis.islemleriGetir(VeriStore.aktifKullanici!.id!);

    var hatirlatmalar = await _apiServis.hatirlatmalariGetir(VeriStore.aktifKullanici!.id!);

    if (mounted) {
      setState(() {
        VeriStore.aktifKullanici!.cuzdanIslemleri = islemler;
        VeriStore.aktifKullanici!.bugununHatirlatmalari = hatirlatmalar;
        print("Güncelleme Tamam: ${islemler.length} İşlem, ${hatirlatmalar.length} Hatırlatma");
      });
    }
  }

  void _zamanGuncelle() {
    final DateTime simdi = DateTime.now();
    setState(() {
      _saat = simdi.hour.toString().padLeft(2, '0');
      _dakika = simdi.minute.toString().padLeft(2, '0');
    });
  }

  @override
  void dispose() {
    _zamanlayici.cancel();
    super.dispose();
  }

  String _selamlamaMesajiGetir() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) return "Günaydın,";
    if (hour >= 12 && hour < 18) return "Tünaydın,";
    if (hour >= 18 && hour < 24) return "İyi Akşamlar,";
    return "İyi Geceler,";
  }

  void _cikisYap() {
    VeriStore.aktifKullanici = null;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilSecimSayfasi(),
      ),
          (route) => false,
    );
  }

  List<HatirlatmaModel> _getBugunListesi() {
    DateTime bugun = DateTime.now();
    List<HatirlatmaModel> liste = [];

    if (VeriStore.aktifKullanici != null) {
      for (var hatirlatma in VeriStore.aktifKullanici!.bugununHatirlatmalari) {
        if (hatirlatma.tarih != null) {
          bool ayniGun = hatirlatma.tarih!.day == bugun.day &&
              hatirlatma.tarih!.month == bugun.month &&
              hatirlatma.tarih!.year == bugun.year;

          if (ayniGun) {
            liste.add(hatirlatma);
          }
        }
      }
      var bugununIslemleri = VeriStore.aktifKullanici!.cuzdanIslemleri.where(
            (islem) =>
        islem.tarih.year == bugun.year &&
            islem.tarih.month == bugun.month &&
            islem.tarih.day == bugun.day,
      );

      for (var islem in bugununIslemleri) {
        liste.add(
          HatirlatmaModel(
            id: islem.id,
            metin: islem.isim,
            miktar: islem.tutar,
            gelirMi: islem.gelirMi,
            cuzdanMi: true,
            saat: null,
            aciklama: islem.aciklama,
          ),
        );
      }
    }
    return liste;
  }

  void _detayaGit(HatirlatmaModel item) async {
    if (VeriStore.aktifKullanici == null) return;

    if (item.cuzdanMi) {
      try {
        IslemModel originalIslem;
        if (item.id != null) {
          originalIslem = VeriStore.aktifKullanici!.cuzdanIslemleri.firstWhere(
                  (element) => element.id == item.id,
              orElse: () => VeriStore.aktifKullanici!.cuzdanIslemleri.first
          );
        } else {
          originalIslem = VeriStore.aktifKullanici!.cuzdanIslemleri.firstWhere(
                (element) =>
            element.isim == item.metin &&
                element.tutar == item.miktar &&
                element.gelirMi == item.gelirMi,
          );
        }

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CuzdanDetaySayfasi(islem: originalIslem),
          ),
        );
        _verileriGetir();
      } catch (e) {
        debugPrint("Hata: $e");
      }
    } else {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HatirlatmaDetaySayfasi(hatirlatma: item),
        ),
      );

      if (result == true) {
        _verileriGetir();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double toplamGelir = 0;
    double toplamGider = 0;

    if (VeriStore.aktifKullanici != null) {
      for (var islem in VeriStore.aktifKullanici!.cuzdanIslemleri) {
        if (islem.gelirMi) {
          toplamGelir += islem.tutar;
        } else {
          toplamGider += islem.tutar;
        }
      }
    }
    double kalanBakiye = toplamGelir - toplamGider;

    final bugunListesi = _getBugunListesi();
    DateTime bugun = DateTime.now();
    List<String> aylar = [
      "", "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
      "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"
    ];
    List<String> gunler = [
      "", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"
    ];
    String uzunTarihFormatli = "${bugun.day} ${aylar[bugun.month]} ${gunler[bugun.weekday]}";

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/arka_plan.png',
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        Image.asset(
                          'assets/logo.png',
                          width: 92,
                          height: 92,
                        ),
                        const SizedBox(width: 10),

                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "LifePlanner",
                              style: GoogleFonts.inter(
                                fontSize: 32,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        GestureDetector(
                          onTap: _cikisYap,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                              border: Border.all(
                                color: Colors.redAccent.withOpacity(0.5),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.logout_rounded,
                              color: Colors.redAccent,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _selamlamaMesajiGetir(),
                                  style: GoogleFonts.inter(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                  maxLines: 1,
                                ),
                              ),

                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  widget.kullaniciIsmi,
                                  style: GoogleFonts.inter(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                  maxLines: 1,
                                ),
                              ),

                              const SizedBox(height: 5),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  uzunTarihFormatli,
                                  style: GoogleFonts.inter(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF222222),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: const Color(0xFFECECEC),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                offset: const Offset(4, 4),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 40,
                                left: 18,
                                child: Text(
                                  _saat,
                                  style: GoogleFonts.holtwoodOneSc(
                                    fontSize: 50,
                                    color: const Color(0xFF1E1E1E),
                                    height: 1.0,
                                  ),
                                ),
                              ),
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _doluNokta(),
                                    const SizedBox(height: 8),
                                    _doluNokta(),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 40,
                                right: 20,
                                child: Text(
                                  _dakika,
                                  style: GoogleFonts.holtwoodOneSc(
                                    fontSize: 35,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF5C5C5C),
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    Text(
                      "Aylık kalan miktar",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF3A3A3A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 280,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            offset: const Offset(4, 4),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: Text(
                              kalanBakiye >= 0 ? "+" : "-",
                              style: GoogleFonts.inter(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          Expanded(
                            child: Container(
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                border: Border(
                                  right: BorderSide(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                ),
                              ),
                              child: Text(
                                "${kalanBakiye.abs().toStringAsFixed(2)} ₺",
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: widget.onCuzdanaGecis,
                            child: Container(
                              width: 50,
                              alignment: Alignment.center,
                              color: Colors.transparent,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _doluNokta(),
                                  const SizedBox(height: 4),
                                  _doluNokta(),
                                  const SizedBox(height: 4),
                                  _doluNokta(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECECEC),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            offset: const Offset(4, 4),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "Bugün",
                              style: GoogleFonts.inter(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          if (bugunListesi.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                "Bugün için plan yok.",
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                            ),

                          ...bugunListesi.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildHatirlatmaSatiri(item),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHatirlatmaSatiri(HatirlatmaModel item) {
    return GestureDetector(
      onTap: () => _detayaGit(item),
      child: Container(
        color: Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.cuzdanMi)
              Container(
                width: 6,
                height: 38,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7A735),
                  borderRadius: BorderRadius.circular(100),
                ),
              )
            else
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 10),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
              ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.metin,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF222222),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 2),

                  if (item.cuzdanMi)
                    Row(
                      children: [
                        Text(
                          item.gelirMi ? "+" : "-",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF444444),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${item.miktar!.toStringAsFixed(2)} ₺",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFF7A735),
                          ),
                        ),
                      ],
                    )
                  else if (item.saat != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: Color(0xFF2C4F81),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.saat!,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C4F81),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _doluNokta() {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
    );
  }
}