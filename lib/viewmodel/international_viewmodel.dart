import 'package:flutter/material.dart';
import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/data/response/api_response.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/repository/home_repository.dart';
import 'package:depd_mvvm_2025/repository/international_repository.dart';

class InternationalViewModel with ChangeNotifier {
  // Kita butuh HomeRepository untuk data Asal (Provinsi/Kota Indonesia)
  final _homeRepo = HomeRepository();
  // Kita butuh InternationalRepository untuk data Tujuan (Negara) dan Hitung Ongkir
  final _interRepo = InternationalRepository();

  // ==========================
  // 1. SECTION ORIGIN (ASAL)
  // ==========================

  // State daftar provinsi (Sama persis dengan HomeViewModel)
  ApiResponse<List<Province>> provinceList = ApiResponse.notStarted();
  
  void setProvinceList(ApiResponse<List<Province>> response) {
    provinceList = response;
    notifyListeners();
  }

  Future getProvinceList() async {
    if (provinceList.status == Status.completed) return;
    setProvinceList(ApiResponse.loading());
    _homeRepo
        .fetchProvinceList()
        .then((value) => setProvinceList(ApiResponse.completed(value)))
        .onError((error, _) => setProvinceList(ApiResponse.error(error.toString())));
  }

  // Cache kota untuk efisiensi
  final Map<int, List<City>> _cityCache = {};

  // State daftar kota asal
  ApiResponse<List<City>> cityOriginList = ApiResponse.notStarted();

  void setCityOriginList(ApiResponse<List<City>> response) {
    cityOriginList = response;
    notifyListeners();
  }

  Future getCityOriginList(int provId) async {
    if (_cityCache.containsKey(provId)) {
      setCityOriginList(ApiResponse.completed(_cityCache[provId]!));
      return;
    }
    setCityOriginList(ApiResponse.loading());
    _homeRepo
        .fetchCityList(provId)
        .then((value) {
          _cityCache[provId] = value;
          setCityOriginList(ApiResponse.completed(value));
        })
        .onError((error, _) {
          setCityOriginList(ApiResponse.error(error.toString()));
        });
  }

  // ===============================
  // 2. SECTION DESTINATION (TUJUAN)
  // ===============================

  // State daftar negara (Hasil Search)
  ApiResponse<List<Country>> countryList = ApiResponse.notStarted();

  void setCountryList(ApiResponse<List<Country>> response) {
    countryList = response;
    notifyListeners();
  }

  // Mencari negara berdasarkan query string
  Future searchCountry(String query) async {
    // Reset list jika query kosong
    if (query.isEmpty) {
      setCountryList(ApiResponse.notStarted());
      return;
    }

    setCountryList(ApiResponse.loading());
    _interRepo
        .fetchInternationalDestination(query)
        .then((value) {
          setCountryList(ApiResponse.completed(value));
        })
        .onError((error, _) {
          setCountryList(ApiResponse.error(error.toString()));
        });
  }
  
  // Membersihkan hasil search (opsional, dipanggil saat user clear text field)
  void clearCountrySearch() {
    setCountryList(ApiResponse.notStarted());
  }

  // ==========================
  // 3. SECTION COST (ONGKIR)
  // ==========================

  // State hasil ongkir internasional
  ApiResponse<List<InternationalCost>> costList = ApiResponse.notStarted();

  void setCostList(ApiResponse<List<InternationalCost>> response) {
    costList = response;
    notifyListeners();
  }

  // Flag loading overlay
  bool isLoading = false;
  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // Hitung biaya pengiriman internasional
  Future checkInternationalCost(
    String origin,      // ID Kota Asal
    String destination, // ID Negara Tujuan
    int weight,         // Berat (gram)
    String courier,     // Kurir (default: "jne" atau "pos")
  ) async {
    setLoading(true);
    setCostList(ApiResponse.loading());
    
    _interRepo
        .checkInternationalCost(origin, destination, weight, courier)
        .then((value) {
          setCostList(ApiResponse.completed(value));
          setLoading(false);
        })
        .onError((error, _) {
          setCostList(ApiResponse.error(error.toString()));
          setLoading(false);
        });
  }
}