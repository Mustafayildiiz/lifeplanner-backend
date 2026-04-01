import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/veri_store.dart';

class ApiServis {
  //final String baseUrl = "http://10.0.2.2:8080";
  final String baseUrl = "http://10.61.250.126:8080";

  Future<List<KullaniciProfil>> kullanicilariGetir() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/kullanicilar'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((item) => KullaniciProfil.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Bağlantı Hatası: $e");
      return [];
    }
  }
  Future<bool> kullaniciEkle(String isim, String email, String sifre, DateTime? dogumTarihi) async {
    try {
      print("Kayıt isteği gönderiliyor: $isim");

      Map<String, dynamic> veri = {
        "kullaniciAdi": isim,
        "email": email,
        "sifre": sifre,
        "rol": "USER",
        "profilResmiURL": "assets/logo.png",
        "aktif": true
      };

      if (dogumTarihi != null) {
        veri["dogumTarihi"] = dogumTarihi.toIso8601String().split('T')[0];
      }

      final response = await http.post(
        Uri.parse('$baseUrl/kullanicilar'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(veri),
      );

      print("Kayıt Cevabı: ${response.statusCode}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Kayıt Hatası (Catch Bloğu): $e");
      return false;
    }
  }

  Future<KullaniciProfil?> girisYap(String email, String girilenSifre) async {
    try {
      print(" Giriş İsteği Gönderiliyor: $email");
      final response = await http.post(
        Uri.parse('$baseUrl/kullanicilar/giris'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'sifre': girilenSifre}),
      );

      print("Giriş Cevap Kodu: ${response.statusCode}");
      print("Giriş Cevap İçeriği: ${response.body}");

      if (response.statusCode == 200) {
        return KullaniciProfil.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      } else {
        print("Giriş Başarısız Oldu!");
        return null;
      }
    } catch (e) {
      print("Giriş Hatası (Exception): $e");
      return null;
    }
  }

  Future<bool> kullaniciGuncelle(String id, {String? isim, String? sifre, DateTime? dogumTarihi}) async {
    try {
      Map<String, dynamic> guncelVeri = {};

      if (isim != null && isim.isNotEmpty) guncelVeri["kullaniciAdi"] = isim;
      if (sifre != null && sifre.isNotEmpty) guncelVeri["sifre"] = sifre;

      if (dogumTarihi != null) {
        guncelVeri["dogumTarihi"] = dogumTarihi.toIso8601String().split('T')[0];
      }

      final response = await http.put(
        Uri.parse('$baseUrl/kullanicilar/$id'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(guncelVeri),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Güncelleme Hatası: $e");
      return false;
    }
  }

  Future<bool> kullaniciSil(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/kullanicilar/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<IslemModel>> islemleriGetir(String kullaniciId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/finans/kullanici/$kullaniciId'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((item) => IslemModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) { return []; }
  }

  Future<bool> islemEkle(String kullaniciId, IslemModel islem) async {
    try {
      final response = await http.post(Uri.parse('$baseUrl/api/finans/ekle'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"kullaniciId": kullaniciId, ...islem.toJson()}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  Future<List<HatirlatmaModel>> hatirlatmalariGetir(String kullaniciId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/hatirlatmalar/kullanici/$kullaniciId'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((item) => HatirlatmaModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) { return []; }
  }

  Future<bool> hatirlatmaEkle(String kullaniciId, HatirlatmaModel hatirlatma) async {
    try {
      var gonderilecekVeri = {"kullaniciId": kullaniciId, ...hatirlatma.toJson()};
      final response = await http.post(Uri.parse('$baseUrl/api/hatirlatmalar/ekle'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(gonderilecekVeri),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  Future<bool> hatirlatmaSil(String hatirlatmaId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/api/hatirlatmalar/sil/$hatirlatmaId'));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> islemSil(String islemId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/api/finans/sil/$islemId'));
      return response.statusCode == 200;
    } catch (e) { return false; }
  }

  Future<bool> sifreSifirlamaKoduIste(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/kullanicilar/sifre-unuttum'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> sifreyiYenile(String email, String kod, String yeniSifre) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/kullanicilar/sifre-yenile'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "kod": kod, "yeniSifre": yeniSifre}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}