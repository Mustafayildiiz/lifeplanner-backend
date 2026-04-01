import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/veri_store.dart';
import 'tekrarla_sayfasi.dart';
import '../services/api_servis.dart';

class HatirlatmaDetaySayfasi extends StatefulWidget {
  final HatirlatmaModel? hatirlatma;
  final DateTime? gelenTarih;

  const HatirlatmaDetaySayfasi({
    super.key,
    this.hatirlatma,
    this.gelenTarih,
  });

  @override
  State<HatirlatmaDetaySayfasi> createState() => _HatirlatmaDetaySayfasiState();
}

class _HatirlatmaDetaySayfasiState extends State<HatirlatmaDetaySayfasi> {
  bool get _duzenlemeModu => widget.hatirlatma != null;

  late TextEditingController _baslikController;
  late TextEditingController _aciklamaController;

  DateTime? _secilenTarihObj;
  TimeOfDay? _secilenSaatObj;

  String _secilenTarihMetni = "Tarih Seçin";
  String _secilenSaatMetni = "Saat Seçin";

  TekrarModel _tekrarAyari = TekrarModel();

  final ApiServis _apiServis = ApiServis();
  bool _yukleniyor = false;

  @override
  void initState() {
    super.initState();
    _baslikController = TextEditingController(text: widget.hatirlatma?.metin ?? "");
    _aciklamaController = TextEditingController(text: widget.hatirlatma?.aciklama ?? "");


    if (_duzenlemeModu) {
      _secilenTarihObj = widget.hatirlatma?.tarih ?? widget.gelenTarih ?? DateTime.now();
      if (widget.hatirlatma!.saat != null) {
        _secilenSaatMetni = widget.hatirlatma!.saat!;
        try {
          final parts = widget.hatirlatma!.saat!.split(":");
          _secilenSaatObj = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        } catch (_) {}
      }
      _tekrarAyari = widget.hatirlatma!.tekrar;
    } else {
      _secilenTarihObj = widget.gelenTarih ?? DateTime.now();
    }
    _tarihMetniniGuncelle();
  }

  void _tarihMetniniGuncelle() {
    if (_secilenTarihObj == null) return;
    List<String> aylar = ["", "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];
    List<String> gunler = ["", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"];
    setState(() {
      _secilenTarihMetni = "${_secilenTarihObj!.day} ${aylar[_secilenTarihObj!.month]} ${gunler[_secilenTarihObj!.weekday]}";
    });
  }

  String _kalanZamaniHesapla() {
    if (_secilenTarihObj == null) return "";
    final simdi = DateTime.now();
    final bugunSifirlanmis = DateTime(simdi.year, simdi.month, simdi.day);
    final hedefSifirlanmis = DateTime(_secilenTarihObj!.year, _secilenTarihObj!.month, _secilenTarihObj!.day);
    final fark = hedefSifirlanmis.difference(bugunSifirlanmis).inDays;

    if (fark < 0) return "Süresi Geçti";
    if (fark == 0) return "Bugün";
    if (fark == 1) return "Yarın";
    return "$fark Gün Kaldı";
  }

  void _kaydet() async {
    if (_baslikController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen bir başlık giriniz.")));
      return;
    }

    setState(() => _yukleniyor = true);

    DateTime? tamTarih;
    if (_secilenTarihObj != null) {
      tamTarih = DateTime(
        _secilenTarihObj!.year,
        _secilenTarihObj!.month,
        _secilenTarihObj!.day,
        _secilenSaatObj?.hour ?? 0,
        _secilenSaatObj?.minute ?? 0,
      );
    }

    final yeniHatirlatma = HatirlatmaModel(
      id: widget.hatirlatma?.id,
      metin: _baslikController.text,
      aciklama: _aciklamaController.text,
      saat: _secilenSaatObj != null ? _secilenSaatMetni : null,
      tekrar: _tekrarAyari,
      cuzdanMi: false,
      tarih: tamTarih,
    );

    bool basarili = false;
    if (VeriStore.aktifKullanici?.id != null) {
      basarili = await _apiServis.hatirlatmaEkle(VeriStore.aktifKullanici!.id!, yeniHatirlatma);
    }

    if (mounted) {
      setState(() => _yukleniyor = false);
      if (basarili) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hatırlatma Kaydedildi!")));
        Navigator.pop(context, true); // Geri dönerken 'true' gönder (sayfa yenilensin diye)
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kaydedilemedi!")));
      }
    }
  }

  void _sil() async {
    if (widget.hatirlatma?.id == null) return;

    bool? eminMi = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Silinsin mi?"),
        content: const Text("Bu hatırlatma kalıcı olarak silinecek."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Vazgeç")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("SİL", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (eminMi != true) return;

    setState(() => _yukleniyor = true);
    bool sonuc = await _apiServis.hatirlatmaSil(widget.hatirlatma!.id!);

    if (mounted) {
      setState(() => _yukleniyor = false);
      if (sonuc) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Silindi")));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ilinemedi!")));
      }
    }
  }

  Future<void> _tarihSec(BuildContext context) async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: _secilenTarihObj ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(primaryColor: const Color(0xFF2C4F81), colorScheme: const ColorScheme.light(primary: Color(0xFF2C4F81))),
        child: child!,
      ),
    );
    if (secilen != null) {
      setState(() {
        _secilenTarihObj = secilen;
        _tarihMetniniGuncelle();
      });
    }
  }

  Future<void> _saatSec(BuildContext context) async {
    final TimeOfDay? secilen = await showTimePicker(
      context: context,
      initialTime: _secilenSaatObj ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF2C4F81))),
        child: child!,
      ),
    );
    if (secilen != null) {
      setState(() {
        _secilenSaatObj = secilen;
        _secilenSaatMetni = "${secilen.hour.toString().padLeft(2,'0')}:${secilen.minute.toString().padLeft(2,'0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    String kalanZaman = _kalanZamaniHesapla();
    Widget? geriKalanSureEtiketi;
    if (_secilenTarihObj != null) {
      Color etiketRengi = const Color(0xFF2C4F81);
      if (kalanZaman == "Süresi Geçti") etiketRengi = Colors.redAccent;
      if (kalanZaman == "Bugün") etiketRengi = const Color(0xFFF7A735);

      geriKalanSureEtiketi = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: etiketRengi, borderRadius: BorderRadius.circular(8)),
        child: Text(kalanZaman, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          SizedBox(width: size.width, height: size.height, child: Image.asset('assets/arka_plan.png', fit: BoxFit.cover)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 24)),
                      const SizedBox(width: 10),
                      Text(_duzenlemeModu ? "Detaylar" : "Yeni Hatırlatma", style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w600, color: Colors.black)),
                      const Spacer(),
                      if (geriKalanSureEtiketi != null) geriKalanSureEtiketi,
                    ]),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _baslikController,
                      style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: "Hatırlatma Başlığı",
                        hintStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.black54),
                        border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.black.withOpacity(0.2), width: 2)),
                        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(children: [
                      _buildSecimKutusu(ikon: Icons.calendar_month, metin: _secilenTarihMetni, onTap: () => _tarihSec(context)),
                      const SizedBox(width: 10),
                      _buildSecimKutusu(ikon: Icons.access_time, metin: _secilenSaatMetni, onTap: () => _saatSec(context)),
                    ]),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () async {
                        final sonuc = await Navigator.push(context, MaterialPageRoute(builder: (context) => TekrarlaSayfasi(mevcutAyar: _tekrarAyari)));
                        if (sonuc != null) setState(() => _tekrarAyari = sonuc);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                        decoration: BoxDecoration(color: const Color(0xFFD9D9D9), borderRadius: BorderRadius.circular(10)),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [
                            const Icon(Icons.repeat, color: Colors.black54, size: 20),
                            const SizedBox(width: 10),
                            Text(_tekrarAyari.aciklamaGetir(), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black)),
                          ]),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Padding(padding: EdgeInsets.only(top: 12.0), child: Icon(Icons.sticky_note_2_outlined, color: Color(0xFFF7A735), size: 28)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _aciklamaController,
                          maxLines: 4,
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            hintText: "Açıklama ekle...",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 40),
                    Row(
                      children: [
                        if (_duzenlemeModu)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 30),
                            onPressed: _sil,
                          ),
                        const Spacer(),
                        SizedBox(
                          width: 150,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _yukleniyor ? null : _kaydet,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2C4F81),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _yukleniyor
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text("Kaydet", style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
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

  Widget _buildSecimKutusu({required IconData ikon, required String metin, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(color: const Color(0xFFD9D9D9), borderRadius: BorderRadius.circular(10)),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ikon, size: 20, color: Colors.black54),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    metin,
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ]
          ),
        ),
      ),
    );
  }
}