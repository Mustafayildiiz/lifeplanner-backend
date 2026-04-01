import 'package:flutter/material.dart';
import 'dart:ui';
import 'ana_sayfa.dart';
import 'cuzdan_sayfasi.dart';
import 'hatirlatma_sayfasi.dart';

class NavigasyonSayfasi extends StatefulWidget {
  final String kullaniciIsmi;

  const NavigasyonSayfasi({
    super.key,
    required this.kullaniciIsmi,
  });

  @override
  State<NavigasyonSayfasi> createState() => _NavigasyonSayfasiState();
}

class _NavigasyonSayfasiState extends State<NavigasyonSayfasi> {
  int _secilenIndex = 1;

  void _onItemTapped(int index) {
    setState(() {
      _secilenIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {

    List<Widget> sayfalar = [
      // Index 0: Cüzdan Sayfası
      const CuzdanSayfasi(),

      // Index 1: Ana Sayfa
      AnaSayfa(
        kullaniciIsmi: widget.kullaniciIsmi,
        onCuzdanaGecis: () {
          setState(() {
            _secilenIndex = 0;
          });
        },
      ),

      // Index 2: Hatırlatma Sayfası
      const HatirlatmaSayfasi(),
    ];

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,

      body: Stack(
        children: [
          // 1. GLOBAL ARKA PLAN (En altta)
          Positioned.fill(
            child: Image.asset(
              'assets/arka_plan.png',
              fit: BoxFit.cover,
            ),
          ),

          // 2. SEÇİLEN SAYFA (Ortada)
          Positioned.fill(
            child: sayfalar[_secilenIndex],
          ),

          // 3. ÖZEL NAVİGASYON BARI (En üstte)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: NavigasyonBar(),
            ),
          ),
        ],
      ),
    );
  }


  Widget NavigasyonBar() {
    const double barGenislik = 340;
    const double barYukseklik = 80;
    const double daireBoyut = 71;

    // İkonların hizalanma konumları (-1 sol, 0 orta, 1 sağ)
    const double solKonum = -0.67;
    const double sagKonum = 0.67;

    return SizedBox(
      width: barGenislik,
      height: barYukseklik,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(
                width: barGenislik,
                height: barYukseklik,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: const Color(0xFF5C5C5C).withOpacity(0.7),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          // B. HAREKETLİ BEYAZ DAİRE (Animasyonlu)
          AnimatedAlign(
            duration: const Duration(milliseconds: 300), // Hareket hızı
            curve: Curves.easeOutBack, // Elastik hareket efekti
            alignment: Alignment(
              _secilenIndex == 0
                  ? solKonum // Cüzdan
                  : _secilenIndex == 1
                  ? 0.0 // Ana Sayfa
                  : sagKonum, // Hatırlatma
              0,
            ),
            child: Container(
              width: daireBoyut,
              height: daireBoyut,
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),

          Align(
            alignment: const Alignment(solKonum, 0),
            child: _buildIconBtn(
              0,
              Icons.account_balance_wallet_rounded,
              Icons.account_balance_wallet_outlined,
            ),
          ),

          Align(
            alignment: const Alignment(0.0, 0),
            child: _buildIconBtn(
              1,
              Icons.home_rounded,
              Icons.home_outlined,
            ),
          ),

          Align(
            alignment: const Alignment(sagKonum, 0),
            child: _buildIconBtn(
              2,
              Icons.notifications_rounded,
              Icons.notifications_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBtn(int index, IconData doluIkon, IconData bosIkon) {
    bool seciliMi = _secilenIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        width: 71,
        height: 71,
        color: Colors.transparent,
        child: Icon(
          seciliMi ? doluIkon : bosIkon,
          size: 28,
          color: seciliMi ? Colors.black : const Color(0xFF1E1E1E),
        ),
      ),
    );
  }
}