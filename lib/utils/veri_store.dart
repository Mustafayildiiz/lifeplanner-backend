import 'package:flutter/material.dart';

enum TekrarSikligi { yok, gun, hafta, ay, yil }
enum BitisTuru { sonsuz, sayi, tarih }

class TekrarModel {
  final TekrarSikligi siklik;
  final int aralik;
  final BitisTuru bitisTuru;
  final int? tekrarSayisi;
  final DateTime? bitisTarihi;

  TekrarModel({
    this.siklik = TekrarSikligi.yok,
    this.aralik = 1,
    this.bitisTuru = BitisTuru.sonsuz,
    this.tekrarSayisi,
    this.bitisTarihi,
  });

  factory TekrarModel.bos() => TekrarModel();

  factory TekrarModel.fromJson(Map<String, dynamic> json) {
    return TekrarModel(
      siklik: TekrarSikligi.values[json['siklik'] ?? 0],
      aralik: json['aralik'] ?? 1,
      bitisTuru: BitisTuru.values[json['bitisTuru'] ?? 0],
      tekrarSayisi: json['tekrarSayisi'],
      bitisTarihi: json['bitisTarihi'] != null ? DateTime.parse(json['bitisTarihi']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'siklik': siklik.index,
      'aralik': aralik,
      'bitisTuru': bitisTuru.index,
      'tekrarSayisi': tekrarSayisi,
      'bitisTarihi': bitisTarihi?.toIso8601String(),
    };
  }

  String aciklamaGetir() {
    if (siklik == TekrarSikligi.yok) return "Tekrarlama";
    return "Tekrarlı İşlem";
  }
}

class IslemModel {
  final String? id;
  final String isim;
  final double tutar;
  final bool gelirMi;
  final DateTime tarih;
  final String? aciklama;
  final TekrarModel tekrar;

  IslemModel({
    this.id,
    required this.isim,
    required this.tutar,
    required this.gelirMi,
    required this.tarih,
    this.aciklama,
    TekrarModel? tekrar,
  }) : tekrar = tekrar ?? TekrarModel.bos();

  factory IslemModel.fromJson(Map<String, dynamic> json) {
    return IslemModel(
      id: json['id'],
      isim: json['kategori'] ?? "Diğer",
      tutar: (json['miktar'] as num).toDouble(),
      gelirMi: (json['gelirGider'] == "GELIR"),
      tarih: DateTime.parse(json['tarih']),
      aciklama: json['aciklama'],
      tekrar: json['tekrar'] != null ? TekrarModel.fromJson(json['tekrar']) : TekrarModel.bos(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kategori': isim,
      'miktar': tutar,
      'gelirGider': gelirMi ? "GELIR" : "GIDER",
      'tarih': tarih.toIso8601String().split('T')[0],
      'aciklama': aciklama,
      'tekrar': tekrar.toJson(),
    };
  }
}

class HatirlatmaModel {
  final String? id;
  final String metin;
  final String? saat;
  final double? miktar;
  final bool cuzdanMi;
  final bool gelirMi;
  final TekrarModel tekrar;
  final String? aciklama;
  final DateTime? tarih;

  HatirlatmaModel({
    this.id,
    required this.metin,
    this.saat,
    this.miktar,
    this.cuzdanMi = false,
    this.gelirMi = false,
    TekrarModel? tekrar,
    this.aciklama,
    this.tarih,
  }) : tekrar = tekrar ?? TekrarModel();

  factory HatirlatmaModel.fromJson(Map<String, dynamic> json) {
    String? saatStr;
    DateTime? gelenTarih;

    if (json['tarihZaman'] != null) {
      try {
        DateTime dt = DateTime.parse(json['tarihZaman']);
        gelenTarih = dt;
        saatStr = "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
      } catch (e) {
        print("Tarih hatası: $e");
      }
    }

    return HatirlatmaModel(
      id: json['id'],
      metin: json['baslik'] ?? json['metin'] ?? "Plan",
      saat: saatStr ?? json['saat'],
      miktar: json['miktar'] != null ? (json['miktar'] as num).toDouble() : null,
      cuzdanMi: json['cuzdanMi'] ?? false,
      gelirMi: json['gelirMi'] ?? false,
      tekrar: json['tekrar'] != null ? TekrarModel.fromJson(json['tekrar']) : TekrarModel(),
      aciklama: json['aciklama'],
      tarih: gelenTarih,
    );
  }

  Map<String, dynamic> toJson() {
    DateTime gonderilecekTarih = tarih ?? DateTime.now();
    String tarihIso = gonderilecekTarih.toIso8601String().split('.')[0];

    return {
      'id': id,
      'baslik': metin,
      'metin': metin,
      'saat': saat,
      'miktar': miktar,
      'cuzdanMi': cuzdanMi,
      'gelirMi': gelirMi,
      'tekrar': tekrar.toJson(),
      'aciklama': aciklama,
      'tarihZaman': tarihIso,
    };
  }
}

class GunlukGrupModel {
  final DateTime tarih;
  final List<HatirlatmaModel> hatirlatmalar;

  GunlukGrupModel({required this.tarih, required this.hatirlatmalar});
}

class KullaniciProfil {
  String? id;
  String? email;
  String isim;
  String? sifre;
  DateTime? dogumTarihi;
  final String avatarYolu;

  // Listeler
  List<IslemModel> cuzdanIslemleri = [];
  List<HatirlatmaModel> bugununHatirlatmalari = [];
  List<GunlukGrupModel> gelecekHatirlatmalar = [];

  KullaniciProfil({
    this.id,
    this.email,
    required this.isim,
    this.sifre,
    required this.avatarYolu,
    this.dogumTarihi
  });

  factory KullaniciProfil.fromJson(Map<String, dynamic> json) {
    return KullaniciProfil(
      id: json['id'],
      isim: json['kullaniciAdi'] ?? json['isim'] ?? "İsimsiz",
      email: json['email'],
      sifre: json['sifre'],
      avatarYolu: json['profilResmiURL'] ?? "assets/logo.png",
      dogumTarihi: json['dogumTarihi'] != null ? DateTime.parse(json['dogumTarihi']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kullaniciAdi': isim,
      'email': email,
      'sifre': sifre,
      'profilResmiURL': avatarYolu,
      'dogumTarihi': dogumTarihi?.toIso8601String().split('T')[0],
    };
  }
}

class VeriStore {
  static List<KullaniciProfil> kullanicilar = [
    KullaniciProfil(
        isim: "Misafir",
        avatarYolu: "assets/logo.png",
        dogumTarihi: DateTime(2000, 1, 1)
    ),
  ];

  static KullaniciProfil? aktifKullanici;

  static void kullaniciSec(KullaniciProfil profil) {
    aktifKullanici = profil;
  }
}