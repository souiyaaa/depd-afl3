part of 'pages.dart';

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  late InternationalViewModel interViewModel;

  // Controller Inputs
  final weightController = TextEditingController();
  final countrySearchController = TextEditingController();

  // Data Selection
  // Pilihan kurir internasional biasanya terbatas/spesifik (misal: pos, tiki, jne, dll)
  final List<String> courierOptions = ["pos", "tiki", "jne", "lion", "ray"]; 
  String selectedCourier = "pos";

  // Origin Variables (Sama seperti Home)
  int? selectedProvinceOriginId;
  int? selectedCityOriginId;

  // Destination Variables (Khusus International)
  String? selectedCountryId;
  String? selectedCountryName;

  @override
  void initState() {
    super.initState();
    interViewModel = Provider.of<InternationalViewModel>(context, listen: false);
    // Load Provinsi saat awal buka halaman
    if (interViewModel.provinceList.status == Status.notStarted) {
      interViewModel.getProvinceList();
    }
  }

  @override
  void dispose() {
    weightController.dispose();
    countrySearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("International Shipping"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==============================
                // 1. CARD INPUT FORM
                // ==============================
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Section: Kurir & Berat ---
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedCourier,
                                decoration: const InputDecoration(labelText: 'Kurir'),
                                items: courierOptions.map((c) {
                                  return DropdownMenuItem(
                                    value: c,
                                    child: Text(c.toUpperCase()),
                                  );
                                }).toList(),
                                onChanged: (v) => setState(() => selectedCourier = v!),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextField(
                                controller: weightController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Berat (gr)'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // --- Section: ORIGIN (Sama seperti Home) ---
                        const Text("Asal Pengiriman (Indonesia)", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        // Dropdown Provinsi
                        Consumer<InternationalViewModel>(
                          builder: (context, vm, _) {
                            if (vm.provinceList.status == Status.loading) {
                              return const LinearProgressIndicator();
                            }
                            final provinces = vm.provinceList.data ?? [];
                            return DropdownButtonFormField<int>(
                              isExpanded: true,
                              value: selectedProvinceOriginId,
                              hint: const Text("Pilih Provinsi"),
                              items: provinces.map((p) {
                                return DropdownMenuItem(value: p.id, child: Text(p.name ?? ""));
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedProvinceOriginId = val;
                                  selectedCityOriginId = null; // Reset kota
                                });
                                if (val != null) vm.getCityOriginList(val);
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // Dropdown Kota
                        Consumer<InternationalViewModel>(
                          builder: (context, vm, _) {
                            if (vm.cityOriginList.status == Status.loading) {
                              return const LinearProgressIndicator();
                            }
                            final cities = vm.cityOriginList.data ?? [];
                            // Validasi jika kota yang dipilih sebelumnya tidak ada di list baru
                            final validValue = cities.any((c) => c.id == selectedCityOriginId) 
                                ? selectedCityOriginId 
                                : null;

                            return DropdownButtonFormField<int>(
                              isExpanded: true,
                              value: validValue,
                              hint: const Text("Pilih Kota"),
                              items: cities.map((c) {
                                return DropdownMenuItem(value: c.id, child: Text(c.name ?? ""));
                              }).toList(),
                              onChanged: (val) {
                                setState(() => selectedCityOriginId = val);
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // --- Section: DESTINATION (Negara) ---
                        const Text("Tujuan (Negara)", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: countrySearchController,
                                decoration: InputDecoration(
                                  hintText: "Cari negara (inggris), cth: Malaysia",
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.search),
                                    onPressed: () {
                                      // Trigger search di ViewModel
                                      if (countrySearchController.text.isNotEmpty) {
                                        interViewModel.searchCountry(countrySearchController.text);
                                        // Reset pilihan saat search baru
                                        setState(() {
                                          selectedCountryId = null;
                                          selectedCountryName = null;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                onSubmitted: (value) {
                                  if (value.isNotEmpty) {
                                    interViewModel.searchCountry(value);
                                    setState(() {
                                          selectedCountryId = null;
                                          selectedCountryName = null;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),

                        // List Hasil Search Negara
                        Consumer<InternationalViewModel>(
                          builder: (context, vm, _) {
                            if (vm.countryList.status == Status.loading) {
                              return const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            
                            // Jika sudah memilih negara, tampilkan info negara yang dipilih
                            if (selectedCountryId != null) {
                              return Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.all(12),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle, color: Colors.green),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Tujuan: $selectedCountryName",
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Jika belum memilih, tampilkan list hasil search
                            if (vm.countryList.status == Status.completed) {
                              final countries = vm.countryList.data ?? [];
                              if (countries.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text("Negara tidak ditemukan."),
                                );
                              }
                              return Container(
                                height: 150, // Batasi tinggi list
                                margin: const EdgeInsets.only(top: 8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: ListView.builder(
                                  itemCount: countries.length,
                                  itemBuilder: (context, index) {
                                    final country = countries[index];
                                    return ListTile(
                                      title: Text(country.country_name ?? "-"),
                                      onTap: () {
                                        // Simpan ID Negara dan tutup list
                                        setState(() {
                                          selectedCountryId = country.country_id;
                                          selectedCountryName = country.country_name;
                                          // Update text field agar rapi
                                          countrySearchController.text = country.country_name ?? "";
                                        });
                                        // Bersihkan hasil search di VM agar list hilang (opsional)
                                        vm.clearCountrySearch(); 
                                      },
                                    );
                                  },
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),

                        const SizedBox(height: 24),
                        
                        // --- Button Hitung ---
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[800],
                              padding: const EdgeInsets.all(16),
                            ),
                            onPressed: () {
                              // Validasi Input
                              if (selectedCityOriginId == null || 
                                  selectedCountryId == null || 
                                  weightController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Mohon lengkapi semua data")),
                                );
                                return;
                              }

                              // Panggil API Hitung
                              interViewModel.checkInternationalCost(
                                selectedCityOriginId.toString(),
                                selectedCountryId!,
                                int.parse(weightController.text),
                                selectedCourier,
                              );
                            },
                            child: const Text("Hitung Ongkir Internasional", style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ==============================
                // 2. RESULT LIST
                // ==============================
                Consumer<InternationalViewModel>(
                  builder: (context, vm, _) {
                    if (vm.costList.status == Status.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (vm.costList.status == Status.error) {
                      return Center(child: Text(vm.costList.message ?? "Error", style: const TextStyle(color: Colors.red)));
                    }
                    if (vm.costList.status == Status.completed) {
                      final costs = vm.costList.data ?? [];
                      if (costs.isEmpty) return const Center(child: Text("Tidak ada layanan tersedia."));
                      
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: costs.length,
                        itemBuilder: (context, index) {
                          // Pastikan import widget/card_international_cost.dart
                          return CardInternationalCost(costs[index]); 
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                )
              ],
            ),
          ),

          // Loading Overlay (Full Screen)
          Consumer<InternationalViewModel>(
            builder: (context, vm, _) {
              if (vm.isLoading) {
                return Container(
                  color: Colors.black45,
                  child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}