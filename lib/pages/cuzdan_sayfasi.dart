import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_servis.dart';
import 'cuzdan_detay_sayfasi.dart';
import '../utils/veri_store.dart';
import '../services/api_servis.dart';

class CuzdanSayfasi extends StatefulWidget {
  const CuzdanSayfasi({super.key});

  @override
  State<CuzdanSayfasi> createState() => _CuzdanSayfasiState();
}

class _CuzdanSayfasiState extends State<CuzdanSayfasi> {

  final ApiServis _apiServis = ApiServis();

  @override
  void initState() {
    super.initState();
    _verileriYenile();
  }

  Future<void> _verileriYenile() async {
    if (VeriStore.aktifKullanici?.id == null) return;

    var guncelIslemler = await _apiServis.islemleriGetir(VeriStore.aktifKullanici!.id!);

    if (mounted) {
      setState(() {
        VeriStore.aktifKullanici!.cuzdanIslemleri = guncelIslemler;
      });
    }
  }

  Future<void> _yeniEkle() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CuzdanDetaySayfasi(),
      ),
    );

    if (result == true) {
      await _verileriYenile();
    }
  }

  Future<void> _duzenle(IslemModel item) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CuzdanDetaySayfasi(islem: item),
      ),
    );

    if (result == true || result == "sil") {
      await _verileriYenile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    List<IslemModel> kullaniciIslemleri = VeriStore.aktifKullanici?.cuzdanIslemleri ?? [];

    double toplamGelir = 0;
    double toplamGider = 0;
    for (var islem in kullaniciIslemleri) {
      if (islem.gelirMi) {
        toplamGelir += islem.tutar;
      } else {
        toplamGider += islem.tutar;
      }
    }
    double genelBakiye = toplamGelir - toplamGider;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          SizedBox(
            width: size.width,
            height: size.height,
            child: Image.asset(
              'assets/arka_plan.png',
              fit: BoxFit.cover,
            ),
          ),

          SafeArea(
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      GestureDetector(
                        onTap: _yeniEkle,
                        child: Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                offset: const Offset(4, 4),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.add,
                              size: 25,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Aylık Kalan Miktar",
                    style: GoogleFonts.inter(
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF222222),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    height: 160,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECECEC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white,
                        width: 3,
                      ),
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Ana Bakiye
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                genelBakiye >= 0 ? "+" : "-",
                                style: GoogleFonts.inter(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF222222),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                genelBakiye.abs().toStringAsFixed(2),
                                style: GoogleFonts.inter(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF2C4F81),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "₺",
                                style: GoogleFonts.inter(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF222222),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_drop_up,
                                    color: Color(0xFF2C8143),
                                    size: 44,
                                  ),
                                  Text(
                                    "${toplamGelir.toStringAsFixed(2)} ₺",
                                    style: GoogleFonts.inter(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2C8143),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 20),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    color: Color(0xFF812C2C),
                                    size: 44,
                                  ),
                                  Text(
                                    "${toplamGider.toStringAsFixed(2)} ₺",
                                    style: GoogleFonts.inter(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF812C2C),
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

                  const SizedBox(height: 30),

                  _buildIslemListesi(
                    context: context,
                    baslik: "Gelirler",
                    isaretRenk: const Color(0xFF2C4F81),
                    islemler: kullaniciIslemleri.where((e) => e.gelirMi).toList(),
                  ),

                  const SizedBox(height: 30),

                  _buildIslemListesi(
                    context: context,
                    baslik: "Giderler",
                    isaretRenk: const Color(0xFFF7A735),
                    islemler: kullaniciIslemleri.where((e) => !e.gelirMi).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildIslemListesi({
    required BuildContext context,
    required String baslik,
    required Color isaretRenk,
    required List<IslemModel> islemler,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(10),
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
        children: [
          Container(
            height: 50,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFECECEC),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                Container(
                  width: 6,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isaretRenk,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  baslik,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15.0,
              vertical: 10.0,
            ),
            child: islemler.isEmpty
                ? const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text("Henüz işlem yok"),
            )
                : Column(
              children: islemler.map((item) {
                return GestureDetector(
                  onTap: () {
                    _duzenle(item);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 15.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.isim,
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF222222),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),

                              const SizedBox(height: 2),

                              Row(
                                children: [
                                  Text(
                                    item.tutar.toStringAsFixed(2),
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: item.gelirMi
                                          ? const Color(0xFF2C8143)
                                          : const Color(0xFF812C2C),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    "₺",
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: item.gelirMi
                                          ? const Color(0xFF2C8143)
                                          : const Color(0xFF812C2C),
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
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}