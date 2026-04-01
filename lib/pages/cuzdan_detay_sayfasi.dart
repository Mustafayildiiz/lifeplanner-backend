import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/veri_store.dart';
import 'tekrarla_sayfasi.dart';
import '../services/api_servis.dart';

class CuzdanDetaySayfasi extends StatefulWidget {
  final IslemModel? islem;

  const CuzdanDetaySayfasi({super.key, this.islem});

  @override
  State<CuzdanDetaySayfasi> createState() => _CuzdanDetaySayfasiState();
}

class _CuzdanDetaySayfasiState extends State<CuzdanDetaySayfasi> {
  bool get _duzenlemeModu => widget.islem != null;

  late TextEditingController _isimController;
  late TextEditingController _tutarController;
  late TextEditingController _aciklamaController;

  bool _gelirMi = false;
  DateTime _islemTarihi = DateTime.now();
  TekrarModel _tekrarAyari = TekrarModel();

  final ApiServis _apiServis = ApiServis();
  bool _yukleniyor = false;

  @override
  void initState() {
    super.initState();
    _isimController = TextEditingController(text: widget.islem?.isim ?? "");
    _tutarController = TextEditingController(text: widget.islem?.tutar.toString() ?? "");
    _aciklamaController = TextEditingController(text: widget.islem?.aciklama ?? "");

    if (_duzenlemeModu) {
      _gelirMi = widget.islem!.gelirMi;
      _islemTarihi = widget.islem!.tarih;
      _tekrarAyari = widget.islem!.tekrar;
    }
  }

  @override
  void dispose() {
    _isimController.dispose();
    _tutarController.dispose();
    _aciklamaController.dispose();
    super.dispose();
  }

  void _kaydet() async {
    if (_isimController.text.isEmpty || _tutarController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen isim ve tutar giriniz")),
      );
      return;
    }

    setState(() => _yukleniyor = true);

    double tutar = double.tryParse(_tutarController.text.replaceAll(",", ".")) ?? 0.0;

    final yeniIslem = IslemModel(
      isim: _isimController.text,
      tutar: tutar,
      gelirMi: _gelirMi,
      tarih: _islemTarihi,
      tekrar: _tekrarAyari,
      aciklama: _aciklamaController.text,
    );

    bool basariliMi = false;

    if (VeriStore.aktifKullanici?.id != null) {
      try {
        if (_duzenlemeModu && widget.islem?.id != null) {
          await _apiServis.islemSil(widget.islem!.id!);
        }
        basariliMi = await _apiServis.islemEkle(VeriStore.aktifKullanici!.id!, yeniIslem);

      } catch (e) {
        print("Hata: $e");
        basariliMi = false;
      }
    }

    if (mounted) {
      setState(() => _yukleniyor = false);

      if (basariliMi) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("İşlem Kaydedildi!")),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bir hata oluştu!")),
        );
      }
    }
  }


  void _sil() async {
    if (widget.islem?.id == null) return;

    bool? eminMi = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Silinsin mi?"),
        content: const Text("Bu işlem geri alınamaz."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("İptal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("SİL", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (eminMi != true) return;

    setState(() => _yukleniyor = true);
    bool sonuc = await _apiServis.islemSil(widget.islem!.id!);

    if (mounted) {
      setState(() => _yukleniyor = false);
      if (sonuc) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("İşlem Silindi")),
        );
        Navigator.pop(context, "sil");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Silinemedi!")),
        );
      }
    }
  }

  Future<void> _tarihSec(BuildContext context) async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: _islemTarihi,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          primaryColor: const Color(0xFF2C4F81),
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF2C4F81),
          ),
        ),
        child: child!,
      ),
    );

    if (secilen != null) {
      setState(() {
        _islemTarihi = secilen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.black,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Detaylar",
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _isimController,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: "İşlem Adı",
                        hintStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black.withOpacity(0.2),
                            width: 2,
                          ),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => _tarihSec(context),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 15,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Tarih: ${_islemTarihi.day}.${_islemTarihi.month}.${_islemTarihi.year}",
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const Icon(
                              Icons.calendar_month,
                              size: 20,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C6C6C),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _gelirMi = true),
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: _gelirMi ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: _gelirMi
                                      ? [
                                    const BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                    ),
                                  ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Gelir",
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: _gelirMi ? Colors.black : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _gelirMi = false),
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: !_gelirMi ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: !_gelirMi
                                      ? [
                                    const BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                    ),
                                  ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Gider",
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: !_gelirMi ? Colors.black : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),

                    TextField(
                      controller: _tutarController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: GoogleFonts.inter(
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                      decoration: InputDecoration(
                        suffixText: "₺",
                        suffixStyle: GoogleFonts.inter(
                          fontSize: 36,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        border: const UnderlineInputBorder(),
                        hintText: "0.00",
                        hintStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: () async {
                        final sonuc = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TekrarlaSayfasi(mevcutAyar: _tekrarAyari),
                          ),
                        );
                        if (sonuc != null) setState(() => _tekrarAyari = sonuc);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.repeat,
                                  color: Colors.black54,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _tekrarAyari.aciklamaGetir(),
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 12.0),
                          child: Icon(
                            Icons.sticky_note_2_outlined,
                            color: Color(0xFFF7A735),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _aciklamaController,
                            maxLines: null,
                            minLines: 5,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF222222),
                            ),
                            decoration: InputDecoration(
                              hintText: "Açıklama ekle...",
                              hintStyle: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                color: Colors.black54,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _yukleniyor ? null : _kaydet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C4F81),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _yukleniyor
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                          "Kaydet",
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    if (_duzenlemeModu) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: _yukleniyor
                            ? const SizedBox()
                            : TextButton(
                          onPressed: _sil,
                          child: Text(
                            "Bu İşlemi Sil",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                      )
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}