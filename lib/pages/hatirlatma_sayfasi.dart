import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'hatirlatma_detay_sayfasi.dart';
import 'cuzdan_detay_sayfasi.dart';
import '../utils/veri_store.dart';

class HatirlatmaSayfasi extends StatefulWidget {
  const HatirlatmaSayfasi({super.key});

  @override
  State<HatirlatmaSayfasi> createState() => _HatirlatmaSayfasiState();
}

class _HatirlatmaSayfasiState extends State<HatirlatmaSayfasi> {

  List<HatirlatmaModel> _getBugunListesi() {
    DateTime bugun = DateTime.now();
    List<HatirlatmaModel> liste = [];

    if (VeriStore.aktifKullanici != null) {

      for (var item in VeriStore.aktifKullanici!.bugununHatirlatmalari) {
        if (item.tarih != null) {
          bool ayniGun = false;

          if (item.tekrar.siklik == TekrarSikligi.yil) {
            ayniGun = item.tarih!.month == bugun.month && item.tarih!.day == bugun.day;
          }

          else {
            ayniGun = item.tarih!.year == bugun.year &&
                item.tarih!.month == bugun.month &&
                item.tarih!.day == bugun.day;
          }

          if (ayniGun) {
            liste.add(item);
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

  List<GunlukGrupModel> _getGelecekListesi() {
    DateTime simdi = DateTime.now();
    DateTime bugunSonu = DateTime(simdi.year, simdi.month, simdi.day, 23, 59, 59);

    Map<String, GunlukGrupModel> grupMap = {};

    if (VeriStore.aktifKullanici != null) {

      for (var item in VeriStore.aktifKullanici!.bugununHatirlatmalari) {
        if (item.tarih == null) continue;

        DateTime? gosterilecekTarih;

        if (item.tekrar.siklik == TekrarSikligi.yil) {
          DateTime buYilki = DateTime(simdi.year, item.tarih!.month, item.tarih!.day);

          if (buYilki.isAfter(bugunSonu)) {
            gosterilecekTarih = buYilki;
          } else {
            gosterilecekTarih = DateTime(simdi.year + 1, item.tarih!.month, item.tarih!.day);
          }
        }
        else {
          if (item.tarih!.isAfter(bugunSonu)) {
            gosterilecekTarih = item.tarih;
          }
        }

        if (gosterilecekTarih != null) {
          String key = "${gosterilecekTarih.year}-${gosterilecekTarih.month}-${gosterilecekTarih.day}";
          if (!grupMap.containsKey(key)) {
            grupMap[key] = GunlukGrupModel(tarih: gosterilecekTarih, hatirlatmalar: []);
          }
          grupMap[key]!.hatirlatmalar.add(item);
        }
      }

      var gelecekIslemler = VeriStore.aktifKullanici!.cuzdanIslemleri.where(
            (islem) => islem.tarih.isAfter(bugunSonu),
      );

      for (var islem in gelecekIslemler) {
        String key = "${islem.tarih.year}-${islem.tarih.month}-${islem.tarih.day}";
        if (!grupMap.containsKey(key)) {
          grupMap[key] = GunlukGrupModel(tarih: islem.tarih, hatirlatmalar: []);
        }
        grupMap[key]!.hatirlatmalar.add(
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

    List<GunlukGrupModel> sonucListesi = grupMap.values.toList();
    sonucListesi.sort((a, b) => a.tarih.compareTo(b.tarih));
    return sonucListesi;
  }

  Future<void> _yeniEkle() async {
    await Navigator.push(context, MaterialPageRoute(builder: (context) => const HatirlatmaDetaySayfasi()));
    setState(() {});
  }

  void _detayaGit(HatirlatmaModel item, DateTime tarih) async {
    if (VeriStore.aktifKullanici == null) return;

    if (item.cuzdanMi) {
      try {
        final originalIslem = item.id != null
            ? VeriStore.aktifKullanici!.cuzdanIslemleri.firstWhere((e) => e.id == item.id)
            : VeriStore.aktifKullanici!.cuzdanIslemleri.firstWhere((e) => e.isim == item.metin && e.tutar == item.miktar);
        await Navigator.push(context, MaterialPageRoute(builder: (context) => CuzdanDetaySayfasi(islem: originalIslem)));
      } catch (e) {
        debugPrint("İşlem bulunamadı");
      }
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => HatirlatmaDetaySayfasi(hatirlatma: item, gelenTarih: tarih)),
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    DateTime bugun = DateTime.now();
    List<String> aylar = ["", "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];
    List<String> gunler = ["", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"];

    final bugunListesi = _getBugunListesi();
    final gelecekListesi = _getGelecekListesi();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset('assets/logo.png', width: 92, height: 92),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "LifePlanner",
                        style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w600, color: Colors.black),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _yeniEkle,
                    child: Container(
                      width: 65, height: 65,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D9D9), shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), offset: const Offset(4, 4), blurRadius: 4)],
                      ),
                      child: const Center(child: Icon(Icons.add, size: 25, color: Color(0xFF222222))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              //TARİH
              Row(
                children: [
                  Container(width: 6, height: 128, decoration: BoxDecoration(color: const Color(0xFFF7A735), borderRadius: BorderRadius.circular(100))),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text("${bugun.day}", style: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xFF222222))),
                          const SizedBox(width: 10),
                          Text(aylar[bugun.month], style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.bold, color: const Color(0xFF222222))),
                        ],
                      ),
                      Text(gunler[bugun.weekday], style: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xFF222222))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // BUGÜN LİSTESİ
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFECECEC), borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      offset: const Offset(4, 4),
                      blurRadius: 4,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: Text("Bugün", style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w500)),
                    ),
                    const SizedBox(height: 15),
                    if (bugunListesi.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text("Plan yok", style: GoogleFonts.inter(fontSize: 18, color: Colors.grey)),
                      ),
                    ...bugunListesi.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: _buildHatirlatmaSatiri(context, item, DateTime.now()),
                    )).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // GELECEK LİSTESİ
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFECECEC), borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      offset: const Offset(4, 4),
                      blurRadius: 4,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                      ),
                      child: Text("Gelecek", style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w500, color: const Color(0xFF222222))),
                    ),
                    const SizedBox(height: 10),
                    if (gelecekListesi.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text("Gelecek planı yok.", style: GoogleFonts.inter(fontSize: 16, color: Colors.grey)),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Column(
                        children: gelecekListesi.map((gunGrubu) => _buildGunlukGrup(context, gunGrubu, aylar, gunler)).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // YARDIMCI WIDGETLAR
  Widget _buildGunlukGrup(BuildContext context, GunlukGrupModel gun, List<String> aylar, List<String> gunler) {
    String tarihStr = "${gun.tarih.day} ${aylar[gun.tarih.month]}";
    String gunIsmiStr = gunler[gun.tarih.weekday];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(width: 1, height: double.infinity, color: const Color(0xFF606060)),
                Container(margin: const EdgeInsets.only(top: 10), width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF606060), shape: BoxShape.circle)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 2.0),
                  child: RichText(
                    text: TextSpan(children: [
                      TextSpan(text: "$tarihStr ", style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF222222))),
                      TextSpan(text: gunIsmiStr, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w500, color: const Color(0xFF222222))),
                    ]),
                  ),
                ),
                ...gun.hatirlatmalar.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: _buildHatirlatmaSatiri(context, item, gun.tarih),
                )).toList(),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHatirlatmaSatiri(BuildContext context, HatirlatmaModel item, DateTime tarih) {
    return GestureDetector(
      onTap: () => _detayaGit(item, tarih),
      child: Container(
        color: Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.cuzdanMi)
              Container(width: 6, height: 38, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(color: const Color(0xFFF7A735), borderRadius: BorderRadius.circular(100)))
            else
              Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 10), decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.metin, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w500, color: const Color(0xFF222222)), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  if (item.cuzdanMi)
                    Row(children: [
                      Text(item.gelirMi ? "+" : "-", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black)),
                      const SizedBox(width: 5),
                      Text("${item.miktar!.toStringAsFixed(2)} ₺", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w500, color: const Color(0xFFF7A735))),
                    ])
                  else if (item.saat != null)
                    Row(children: [
                      const Icon(Icons.access_time, size: 16, color: Color(0xFF2C4F81)),
                      const SizedBox(width: 5),
                      Text(item.saat!, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w500, color: const Color(0xFF2C4F81))),
                    ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}