import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/veri_store.dart';
import '../services/api_servis.dart';
import 'giris_sayfasi.dart';
import 'kayit_ol_sayfasi.dart';

class ProfilSecimSayfasi extends StatefulWidget {
  const ProfilSecimSayfasi({super.key});

  @override
  State<ProfilSecimSayfasi> createState() => _ProfilSecimSayfasiState();
}

class _ProfilSecimSayfasiState extends State<ProfilSecimSayfasi> {
  final ApiServis _apiServis = ApiServis();
  bool _yukleniyor = true;
  List<KullaniciProfil> _kullanicilar = [];

  @override
  void initState() {
    super.initState();
    _kullanicilariYukle();
  }

  Future<void> _kullanicilariYukle() async {
    var gelenListe = await _apiServis.kullanicilariGetir();
    if (mounted) {
      setState(() {
        _kullanicilar = gelenListe;
        _yukleniyor = false;
      });
    }
  }

  void _profilSec(KullaniciProfil secilenProfil) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GirisSayfasi(secilenProfil: secilenProfil),
      ),
    );
  }

  Future<void> _yeniProfilEkleSayfasinaGit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const KayitOlSayfasi()),
    );
    _kullanicilariYukle();
  }

  void _profilDuzenleDialog(KullaniciProfil profil) {
    TextEditingController isimController = TextEditingController(
      text: profil.isim,
    );
    TextEditingController eskiSifreController = TextEditingController();
    TextEditingController yeniSifreController = TextEditingController();
    DateTime? secilenTarih = profil.dogumTarihi;

    String? durumMesaji;
    bool islemYapiliyor = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                "${profil.isim} Düzenle",
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (durumMesaji != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: durumMesaji!.contains("başarılı")
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          durumMesaji!,
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    TextField(
                      controller: isimController,
                      enabled: !islemYapiliyor,
                      decoration: const InputDecoration(
                        labelText: "Profil İsmi",
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),

                    const Divider(),
                    Text(
                      "Şifre Değiştir",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: eskiSifreController,
                      enabled: !islemYapiliyor,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Eski Şifre",
                        prefixIcon: Icon(Icons.lock_open),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: yeniSifreController,
                      enabled: !islemYapiliyor,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Yeni Şifre",
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),

                    GestureDetector(
                      onTap: islemYapiliyor
                          ? null
                          : () async {
                              DateTime? tarih = await showDatePicker(
                                context: context,
                                initialDate: secilenTarih ?? DateTime(2000),
                                firstDate: DateTime(1950),
                                lastDate: DateTime.now(),
                              );
                              if (tarih != null)
                                setDialogState(() => secilenTarih = tarih);
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                secilenTarih == null
                                    ? "Doğum Tarihi Seç"
                                    : "${secilenTarih!.day}.${secilenTarih!.month}.${secilenTarih!.year}",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: islemYapiliyor
                            ? null
                            : () async {
                                bool? eminMi = await showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("DİKKAT"),
                                    content: const Text(
                                      "Bu profili silmek üzeresiniz.\n\nTüm HATIRLATMALAR ve CÜZDAN verileri kalıcı olarak silinecektir.\n\nOnaylıyor musunuz?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text("Vazgeç"),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text(
                                          "EVET, SİL",
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );

                                if (eminMi == true && profil.id != null) {
                                  setDialogState(() {
                                    islemYapiliyor = true;
                                    durumMesaji = "Veriler temizleniyor...";
                                  });

                                  try {
                                    var hatirlatmalar = await _apiServis
                                        .hatirlatmalariGetir(profil.id!);
                                    for (var h in hatirlatmalar) {
                                      if (h.id != null)
                                        await _apiServis.hatirlatmaSil(h.id!);
                                    }

                                    var islemler = await _apiServis
                                        .islemleriGetir(profil.id!);
                                    for (var islem in islemler) {
                                      if (islem.id != null)
                                        await _apiServis.islemSil(islem.id!);
                                    }

                                    setDialogState(
                                      () => durumMesaji =
                                          "Kullanıcı siliniyor...",
                                    );

                                    bool basarili = await _apiServis
                                        .kullaniciSil(profil.id!);

                                    if (mounted) {
                                      if (basarili) {
                                        Navigator.pop(
                                          context,
                                        );
                                        _kullanicilariYukle();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Profil ve tüm veriler silindi.",
                                            ),
                                          ),
                                        );
                                      } else {
                                        setDialogState(() {
                                          islemYapiliyor = false;
                                          durumMesaji =
                                              "Hata: Sunucu yine de izin vermedi.";
                                        });
                                      }
                                    }
                                  } catch (e) {
                                    setDialogState(() {
                                      islemYapiliyor = false;
                                      durumMesaji = "Hata oluştu: $e";
                                    });
                                  }
                                }
                              },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text(
                          "Profili ve Verileri Sil",
                          style: TextStyle(color: Colors.red),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: islemYapiliyor
                      ? null
                      : () => Navigator.pop(context),
                  child: const Text("İptal"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C4F81),
                  ),
                  onPressed: islemYapiliyor
                      ? null
                      : () async {

                          if (isimController.text.isEmpty) {
                            setDialogState(
                              () => durumMesaji = "İsim boş olamaz!",
                            );
                            return;
                          }

                          String? gonderilecekSifre;
                          if (yeniSifreController.text.isNotEmpty) {
                            if (eskiSifreController.text != profil.sifre) {
                              setDialogState(
                                () => durumMesaji = "Eski şifre yanlış!",
                              );
                              return;
                            }
                            gonderilecekSifre = yeniSifreController.text;
                          }

                          if (profil.id != null) {
                            setDialogState(() {
                              islemYapiliyor = true;
                              durumMesaji = "Güncelleniyor...";
                            });

                            await _apiServis.kullaniciGuncelle(
                              profil.id!,
                              isim: isimController.text,
                              sifre: gonderilecekSifre,
                              dogumTarihi: secilenTarih,
                            );

                            if (mounted) {
                              Navigator.pop(context);
                              _kullanicilariYukle();
                            }
                          }
                        },
                  child: islemYapiliyor
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Kaydet",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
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
            child: Column(
              children: [
                const SizedBox(height: 40),
                Image.asset('assets/logo.png', width: 100, height: 100),
                const SizedBox(height: 10),
                Text(
                  "LifePlanner",
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2C4F81),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  "Profil Seçin",
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: _yukleniyor
                      ? const Center(child: CircularProgressIndicator())
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          itemCount: _kullanicilar.length + 1,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                                childAspectRatio: 0.85,
                              ),
                          itemBuilder: (context, index) {
                            if (index == _kullanicilar.length)
                              return _buildEkleButonu();
                            return _buildProfilKutusu(_kullanicilar[index]);
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilKutusu(KullaniciProfil profil) {
    return GestureDetector(
      onTap: () => _profilSec(profil),
      onLongPress: () => _profilDuzenleDialog(profil),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.person, size: 60, color: Color(0xFF333333)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            profil.isim,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildEkleButonu() {
    return GestureDetector(
      onTap: _yeniProfilEkleSayfasinaGit,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.add, size: 60, color: Color(0xFF333333)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Yeni Profil",
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
