import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/veri_store.dart';

class TekrarlaSayfasi extends StatefulWidget {
  final TekrarModel mevcutAyar;

  const TekrarlaSayfasi({
    super.key,
    required this.mevcutAyar,
  });

  @override
  State<TekrarlaSayfasi> createState() => _TekrarlaSayfasiState();
}

class _TekrarlaSayfasiState extends State<TekrarlaSayfasi> {

  late TekrarSikligi _siklik;
  late BitisTuru _bitisTuru;
  final TextEditingController _aralikController = TextEditingController();
  final TextEditingController _tekrarSayisiController = TextEditingController();

  DateTime? _bitisTarihi;

  @override
  void initState() {
    super.initState();
    _siklik = widget.mevcutAyar.siklik;
    _bitisTuru = widget.mevcutAyar.bitisTuru;
    _aralikController.text = widget.mevcutAyar.aralik.toString();
    _tekrarSayisiController.text = widget.mevcutAyar.tekrarSayisi?.toString() ?? "10";
    _bitisTarihi = widget.mevcutAyar.bitisTarihi;
  }

  void _kaydetVeCik() {
    int aralik = int.tryParse(_aralikController.text) ?? 1;
    int? tekrarSayisi = _bitisTuru == BitisTuru.sayi ? (int.tryParse(_tekrarSayisiController.text) ?? 10) : null;
    DateTime? bitisTarihi = _bitisTuru == BitisTuru.tarih ? _bitisTarihi : null;

    final yeniAyar = TekrarModel(
      siklik: _siklik,
      aralik: aralik,
      bitisTuru: _bitisTuru,
      tekrarSayisi: tekrarSayisi,
      bitisTarihi: bitisTarihi,
    );

    Navigator.pop(context, yeniAyar);
  }

  Future<void> _tarihSec() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _bitisTarihi ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2040),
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

    if (picked != null) {
      setState(() {
        _bitisTarihi = picked;
        _bitisTuru = BitisTuru.tarih;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: _kaydetVeCik,
        ),
        title: Text(
          "Tekrarla",
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [


            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _ozelRadyo(TekrarSikligi.yok, "Tekrarlama"),
                  const Divider(height: 1), // İnce çizgi

                  _ozelRadyoGirisli(TekrarSikligi.gun, "günde bir"),
                  const Divider(height: 1),

                  _ozelRadyoGirisli(TekrarSikligi.hafta, "haftada bir"),
                  const Divider(height: 1),

                  _ozelRadyoGirisli(TekrarSikligi.ay, "ayda bir", onEk: "Her"),
                  const Divider(height: 1),

                  _ozelRadyoGirisli(TekrarSikligi.yil, "yılda bir", onEk: "Her"),
                ],
              ),
            ),

            const SizedBox(height: 30),

            if (_siklik != TekrarSikligi.yok) ...[
              Text(
                "Süre",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [

                    _ozelSureRadyo(BitisTuru.sonsuz, "Her zaman"),
                    const Divider(height: 1),

                    _ozelSureRadyoSayili(BitisTuru.sayi, "Toplam", "kez"),
                    const Divider(height: 1),

                    _ozelSureRadyoTarihli(BitisTuru.tarih, "Belirli zamana kadar"),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _ozelRadyo(TekrarSikligi deger, String metin) {
    return RadioListTile<TekrarSikligi>(
      title: Text(metin, style: GoogleFonts.inter(fontSize: 16)),
      value: deger,
      groupValue: _siklik,
      activeColor: const Color(0xFF2C4F81),
      onChanged: (val) => setState(() => _siklik = val!),
    );
  }

  Widget _ozelRadyoGirisli(TekrarSikligi deger, String sonEk, {String? onEk}) {
    bool secili = _siklik == deger;
    return InkWell(
      onTap: () => setState(() => _siklik = deger),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Radio<TekrarSikligi>(
              value: deger,
              groupValue: _siklik,
              activeColor: const Color(0xFF2C4F81),
              onChanged: (val) => setState(() => _siklik = val!),
            ),
            if (onEk != null) ...[
              Text("$onEk ", style: GoogleFonts.inter(fontSize: 16)),
              const SizedBox(width: 5)
            ],

            SizedBox(
              width: 50,
              child: TextField(
                controller: _aralikController,
                enabled: secili,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: secili ? Colors.black : Colors.grey,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF2C4F81), width: 2)),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Text(sonEk, style: GoogleFonts.inter(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _ozelSureRadyo(BitisTuru deger, String metin) {
    return RadioListTile<BitisTuru>(
      title: Text(metin, style: GoogleFonts.inter(fontSize: 16)),
      value: deger,
      groupValue: _bitisTuru,
      activeColor: const Color(0xFF2C4F81),
      onChanged: (val) => setState(() => _bitisTuru = val!),
    );
  }

  Widget _ozelSureRadyoSayili(BitisTuru deger, String onEk, String sonEk) {
    bool secili = _bitisTuru == deger;
    return InkWell(
      onTap: () => setState(() => _bitisTuru = deger),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Radio<BitisTuru>(
              value: deger,
              groupValue: _bitisTuru,
              activeColor: const Color(0xFF2C4F81),
              onChanged: (val) => setState(() => _bitisTuru = val!),
            ),
            Text("$onEk ", style: GoogleFonts.inter(fontSize: 16)),
            SizedBox(
              width: 50,
              child: TextField(
                controller: _tekrarSayisiController,
                enabled: secili,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF2C4F81), width: 2)),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(sonEk, style: GoogleFonts.inter(fontSize: 16)),
          ],
        ),
      ),
    );
  }
  Widget _ozelSureRadyoTarihli(BitisTuru deger, String metin) {
    bool secili = _bitisTuru == deger;
    return InkWell(
      onTap: () => setState(() => _bitisTuru = deger),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Radio<BitisTuru>(
              value: deger,
              groupValue: _bitisTuru,
              activeColor: const Color(0xFF2C4F81),
              onChanged: (val) => setState(() => _bitisTuru = val!),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(metin, style: GoogleFonts.inter(fontSize: 16)),
                  if (secili && _bitisTarihi != null)
                    GestureDetector(
                      onTap: _tarihSec,
                      child: Text(
                        "${_bitisTarihi!.day}.${_bitisTarihi!.month}.${_bitisTarihi!.year}",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: const Color(0xFF2C4F81),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (secili)
              IconButton(icon: const Icon(Icons.calendar_month, color: Color(0xFF2C4F81)), onPressed: _tarihSec)
          ],
        ),
      ),
    );
  }
}