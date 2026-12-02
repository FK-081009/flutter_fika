import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Warung Jihu Ratna',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const WelcomePage(),
    );
  }
}

// ==========================================
// MODEL DATA
// ==========================================
class Product {
  final String name;
  final int price;
  final String category;
  final String imageUrl;
  final bool isCustomPrice;
  final List<String>? variants;
  final bool isCilok;

  Product({
    required this.name,
    required this.price,
    required this.category,
    required this.imageUrl,
    this.isCustomPrice = false,
    this.variants,
    this.isCilok = false,
  });
}

class CartItem {
  final Product product;
  final String selectedVariant;
  int quantity;
  int customPrice;

  CartItem({
    required this.product,
    this.selectedVariant = '',
    this.quantity = 1,
    int? customPrice,
  }) : customPrice = customPrice ?? product.price;

  int get totalPrice => customPrice * quantity;

  String get displayName =>
      selectedVariant.isNotEmpty ? '${product.name} ($selectedVariant)' : product.name;
}

class Review {
  final String name;
  final double rating;
  final String comment;
  final String? imagePath;
  final DateTime date;

  Review({
    required this.name,
    required this.rating,
    required this.comment,
    this.imagePath,
    required this.date,
  });
}

// ==========================================
// 1. HALAMAN AWAL (WELCOME PAGE)
// ==========================================
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepOrange.shade400,
              Colors.deepOrange.shade800,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    )
                  ],
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 80,
                  color: Colors.deepOrange,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'WARUNG JIHU RATNA',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Sistem Kasir & Pemesanan Digital',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.white.withValues(alpha: 0.95),
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.deepOrange),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Jl. Ponpes Mambaul Ulum, Dusun Mega, Sukodadi, Paiton',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 20),
                        Row(
                          children: [
                            Icon(Icons.access_time, color: Colors.deepOrange),
                            SizedBox(width: 8),
                            Text(
                              'Senin – Minggu (09.00 - 20.00 WIB)',
                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                        Divider(height: 20),
                        Row(
                          children: [
                            Icon(Icons.phone, color: Colors.deepOrange),
                            SizedBox(width: 8),
                            Text(
                              '+62 823-3178-9769',
                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const KasirPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepOrange.shade800,
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Mulai Transaksi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. HALAMAN UTAMA KASIR & ULASAN
// ==========================================
class KasirPage extends StatefulWidget {
  const KasirPage({super.key});

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  int _selectedTab = 0;
  String _namaKasir = "Ratna";

  // Koordinat lokasi toko (Warung Jihu Ratna Paiton)
  final double tokoLat = -7.712345;
  final double tokoLng = 113.512345;

  final List<Product> _products = [
    Product(
      name: 'Jihu',
      price: 5000,
      category: 'Makanan',
      imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQHORYNxjSuECM5rJKGU3fQ5E0ZKDdx2GJbReP_fI9yNQ&s=10',
      isCustomPrice: true,
    ),
    Product(
      name: 'Tahu Walek',
      price: 5000,
      category: 'Makanan',
      imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQgg_Wsqcxfe9C-Q5boQYwOod6uqAWsZc89ylPT8kNZDg&s=10',
      isCustomPrice: true,
    ),
    Product(
      name: 'Pentol Cilok',
      price: 5000,
      category: 'Makanan',
      imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRZSpyr19lbJGxfGTq14iAJS5xnDxHYhAErNAfQGq9nGQ&s=10',
      isCustomPrice: true,
      isCilok: true,
    ),
    Product(
      name: 'Mie Ayam',
      price: 10000,
      category: 'Makanan',
      imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTQheH8d9E8Vb_UBhVm4AZfvuyEj1yxOSYMXDW-vf5QVA&s=10',
    ),
    Product(
      name: 'Mie Gelas',
      price: 3000,
      category: 'Makanan',
      imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT5BNUxTI71kdWJELzzwcGV5POU5np8cppyhZ4BcApYpA&s=10',
      variants: ['Ayam Bawang', 'Soto', 'Baso Sapi', 'Sosis', 'Kari Ayam'],
    ),
    Product(
      name: 'Pop Ice',
      price: 4000,
      category: 'Minuman',
      imageUrl: 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=400&q=80',
      variants: ['Cokelat', 'Strawberry', 'Taro', 'Vanilla Blue', 'Alpukat', 'Mango', 'Durian', 'Permen Karet'],
    ),
    Product(
      name: 'Jasjus',
      price: 2000,
      category: 'Minuman',
      imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTZwpNP8ImVHjGAJhpIuiS7P9grkL89ONvDa7jRy7tkxg&s=10',
      variants: ['Jeruk', 'Sirsak', 'Melati', 'Anggur', 'Jambu', 'Mangga', 'Jeruk Peras'],
    ),
    Product(
      name: 'Teh Jumbo',
      price: 3000,
      category: 'Minuman',
      imageUrl: 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=400&q=80',
    ),
    Product(
      name: 'Capcin',
      price: 5000,
      category: 'Minuman',
      imageUrl: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?auto=format&fit=crop&w=400&q=80',
    ),
  ];

  final List<CartItem> _cart = [];
  String _selectedCategory = 'Semua';

  final List<Review> _reviews = [
    Review(
      name: 'Budi Santoso',
      rating: 5,
      comment: 'Jihu-nya krispi dan pedasnya pas! Nagih banget.',
      date: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Review(
      name: 'Siti Rahma',
      rating: 4.5,
      comment: 'Es Pop Ice-nya segar, pelayanan cepat.',
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  void _showChangeKasirDialog() {
    final TextEditingController kasirController = TextEditingController(text: _namaKasir);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ganti Nama Kasir'),
          content: TextField(
            controller: kasirController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama Kasir Bertugas',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (kasirController.text.trim().isNotEmpty) {
                  setState(() {
                    _namaKasir = kasirController.text.trim();
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Kasir diganti menjadi: $_namaKasir'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _onProductTap(Product product) {
    if (product.isCilok) {
      _showCilokOptionDialog(product);
    } else if (product.variants != null && product.variants!.isNotEmpty) {
      _showVariantDialog(product);
    } else if (product.isCustomPrice) {
      _showCustomPriceDialog(product);
    } else {
      _addToCart(product, product.price, '');
    }
  }

  void _showCilokOptionDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Jenis Pentol Cilok'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.circle, color: Colors.deepOrange),
                title: const Text('Cilok Gajeh Saja'),
                onTap: () {
                  Navigator.pop(context);
                  _showCustomPriceDialog(product, variant: 'Gajeh');
                },
              ),
              ListTile(
                leading: const Icon(Icons.check_box_outline_blank, color: Colors.deepOrange),
                title: const Text('Cilok Tahu Saja'),
                onTap: () {
                  Navigator.pop(context);
                  _showCustomPriceDialog(product, variant: 'Tahu');
                },
              ),
              ListTile(
                leading: const Icon(Icons.shuffle, color: Colors.deepOrange),
                title: const Text('Campur (Gajeh & Tahu)'),
                onTap: () {
                  Navigator.pop(context);
                  _showCilokMixDialog(product);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  void _showCilokMixDialog(Product product) {
    final TextEditingController gajehController = TextEditingController(text: '2500');
    final TextEditingController tahuController = TextEditingController(text: '2500');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Porsi Cilok Campur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: gajehController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Cilok Gajeh (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tahuController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Cilok Tahu (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Min. Total Rp 2.000 | Kelipatan Rp 500',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                int gajeh = int.tryParse(gajehController.text) ?? 0;
                int tahu = int.tryParse(tahuController.text) ?? 0;
                int total = gajeh + tahu;

                if (total < 2000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Minimal total pembelian adalah Rp 2.000!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else if (total > 100000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Maksimal total pembelian adalah Rp 100.000!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else if (gajeh % 500 != 0 || tahu % 500 != 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nominal harus kelipatan Rp 500!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else {
                  Navigator.pop(context);

                  String formatK(int nominal) {
                    if (nominal % 1000 == 0) {
                      return '${nominal ~/ 1000}rb';
                    } else {
                      double rb = nominal / 1000;
                      return '${rb.toStringAsFixed(1).replaceAll('.', ',')}rb';
                    }
                  }

                  _addToCart(
                    product,
                    total,
                    'Campur: Gajeh ${formatK(gajeh)} + Tahu ${formatK(tahu)}',
                  );
                }
              },
              child: const Text('Tambah ke Keranjang'),
            ),
          ],
        );
      },
    );
  }

  void _showVariantDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Pilih Rasa ${product.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: product.variants!.map((variant) {
                return ListTile(
                  title: Text(variant),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pop(context);
                    if (product.isCustomPrice) {
                      _showCustomPriceDialog(product, variant: variant);
                    } else {
                      _addToCart(product, product.price, variant);
                    }
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  void _showCustomPriceDialog(Product product, {String variant = ''}) {
    final TextEditingController priceController =
        TextEditingController(text: product.price.toString());
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            variant.isEmpty
                ? 'Beli ${product.name} Berapa?'
                : 'Beli ${product.name} ($variant) Berapa?',
          ),
          content: TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nominal Pembelian (Rp)',
              prefixText: 'Rp ',
              helperText: 'Min. Rp 2.000 | Maks. Rp 100.000 | Kelipatan Rp 500',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                int inputPrice = int.tryParse(priceController.text) ?? 0;

                if (inputPrice < 2000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Minimal pembelian adalah Rp 2.000!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else if (inputPrice > 100000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Maksimal pembelian adalah Rp 100.000!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else if (inputPrice % 500 != 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nominal harus kelipatan Rp 500 (misal: 2500, 3000, 5000)!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else {
                  Navigator.pop(context);
                  _addToCart(product, inputPrice, variant);
                }
              },
              child: const Text('Tambah ke Keranjang'),
            ),
          ],
        );
      },
    );
  }

  void _addToCart(Product product, int itemPrice, String variant) {
    setState(() {
      final index = _cart.indexWhere((item) =>
          item.product.name == product.name &&
          item.selectedVariant == variant &&
          item.customPrice == itemPrice);

      if (index >= 0) {
        _cart[index].quantity++;
      } else {
        _cart.add(CartItem(
          product: product,
          selectedVariant: variant,
          customPrice: itemPrice,
        ));
      }
    });

    final isMobile = MediaQuery.of(context).size.width < 600;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} berhasil ditambahkan!'),
        duration: const Duration(seconds: 2),
        action: (isMobile && _selectedTab == 0)
            ? SnackBarAction(
                label: 'Lihat Keranjang',
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  setState(() {
                    _selectedTab = 1;
                  });
                },
              )
            : null,
      ),
    );
  }

  void _removeFromCart(CartItem cartItem) {
    setState(() {
      final index = _cart.indexOf(cartItem);
      if (index >= 0) {
        if (_cart[index].quantity > 1) {
          _cart[index].quantity--;
        } else {
          _cart.removeAt(index);
        }
      }
    });
  }

  int get _subtotalPrice {
    return _cart.fold(0, (sum, item) => sum + item.totalPrice);
  }

  int get _totalItemCount {
    return _cart.fold(0, (sum, item) => sum + item.quantity);
  }

  // ==========================================
  // PEMBAYARAN & PILIHAN JENIS PESANAN
  // ==========================================
  void _showCheckoutDialog() {
    String selectedOrderType = 'Makan di Tempat';
    String selectedPaymentMethod = 'Cash';
    final TextEditingController bayarController = TextEditingController();
    final TextEditingController alamatController = TextEditingController();
    final TextEditingController jarakController = TextEditingController();
    
    // Tarif Ongkir per KM (Rp 2.000 / km)
    const int tarifOngkirPerKm = 2000;
    int ongkir = 0;
    bool isLoadingGps = false;

    XFile? paymentProof;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            int totalBayar = _subtotalPrice + ongkir;

            // Function internal untuk mengambil GPS lokasi + Reverse Geocoding Alamat
            Future<void> hitungJarakDanAlamatGps() async {
              setDialogState(() => isLoadingGps = true);

              bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
              if (!serviceEnabled) {
                setDialogState(() => isLoadingGps = false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Layanan GPS/Lokasi tidak aktif!'), backgroundColor: Colors.red),
                  );
                }
                return;
              }

              LocationPermission permission = await Geolocator.checkPermission();
              if (permission == LocationPermission.denied) {
                permission = await Geolocator.requestPermission();
                if (permission == LocationPermission.denied) {
                  setDialogState(() => isLoadingGps = false);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Izin akses lokasi ditolak!'), backgroundColor: Colors.red),
                    );
                  }
                  return;
                }
              }

              if (permission == LocationPermission.deniedForever) {
                setDialogState(() => isLoadingGps = false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Izin lokasi ditolak permanen. Aktifkan di pengaturan.'), backgroundColor: Colors.red),
                  );
                }
                return;
              }

              try {
                // 1. Ambil Koordinat GPS
                Position position = await Geolocator.getCurrentPosition(
                  locationSettings: const LocationSettings(
                  accuracy: LocationAccuracy.high,
                   ),
                );

                // 2. Hitung Jarak & Ongkir
                double distanceInMeters = Geolocator.distanceBetween(
                  tokoLat,
                  tokoLng,
                  position.latitude,
                  position.longitude,
                );

                double distanceInKm = distanceInMeters / 1000;
                int kmRounded = distanceInKm.ceil();
                if (kmRounded < 1) kmRounded = 1;

                // 3. Reverse Geocoding: Dapatkan Alamat Teks dari GPS[cite: 6]
                String alamatOtomatis = '';
                try {
                  List<Placemark> placemarks = await placemarkFromCoordinates(
                    position.latitude,
                    position.longitude,
                  );

                  if (placemarks.isNotEmpty) {
                    Placemark place = placemarks.first;
                    List<String> addressParts = [];
                    if (place.street != null && place.street!.isNotEmpty) addressParts.add(place.street!);
                    if (place.subLocality != null && place.subLocality!.isNotEmpty) addressParts.add(place.subLocality!);
                    if (place.locality != null && place.locality!.isNotEmpty) addressParts.add(place.locality!);
                    if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) addressParts.add(place.subAdministrativeArea!);
                    
                    alamatOtomatis = addressParts.join(', ');
                  }
                } catch (_) {
                  // Apabila Geocoding gagal, lokasi koordinat tetap dapat diisi
                }

                setDialogState(() {
                  isLoadingGps = false;
                  jarakController.text = '$kmRounded';
                  ongkir = kmRounded * tarifOngkirPerKm;
                  if (alamatOtomatis.isNotEmpty) {
                    alamatController.text = alamatOtomatis;
                  }
                });

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lokasi & alamat berhasil dideteksi otomatis!'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                setDialogState(() => isLoadingGps = false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gagal mendapatkan lokasi GPS!'), backgroundColor: Colors.red),
                  );
                }
              }
            }

            return AlertDialog(
              title: const Text('Detail Pemesanan & Pembayaran'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- 1. JENIS PESANAN ---
                    const Text('Jenis Pesanan:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedOrderType,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Makan di Tempat',
                          child: Row(children: [Icon(Icons.restaurant, size: 18), SizedBox(width: 8), Text('Makan di Tempat')]),
                        ),
                        DropdownMenuItem(
                          value: 'Bawa Pulang',
                          child: Row(children: [Icon(Icons.takeout_dining, size: 18), SizedBox(width: 8), Text('Bawa Pulang (Takeaway)')]),
                        ),
                        DropdownMenuItem(
                          value: 'Order dari Rumah',
                          child: Row(children: [Icon(Icons.home, size: 18), SizedBox(width: 8), Text('Order dari Rumah (Delivery)')]),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          selectedOrderType = value!;
                          if (selectedOrderType != 'Order dari Rumah') {
                            ongkir = 0;
                            alamatController.clear();
                            jarakController.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // FORM KHUSUS ORDER DARI RUMAH
                    if (selectedOrderType == 'Order dari Rumah') ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.deepOrange.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: alamatController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Alamat Rumah',
                                hintText: 'Klik tombol GPS di bawah atau ketik manual...',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: jarakController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: 'Jarak ke Rumah (KM)',
                                suffixText: 'KM',
                                border: const OutlineInputBorder(),
                                isDense: true,
                                suffixIcon: isLoadingGps
                                    ? const Padding(
                                        padding: EdgeInsets.all(10.0),
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : IconButton(
                                        icon: const Icon(Icons.my_location, color: Colors.deepOrange),
                                        tooltip: 'Deteksi Alamat & Jarak Otomatis via GPS',
                                        onPressed: hitungJarakDanAlamatGps,
                                      ),
                              ),
                              onChanged: (val) {
                                setDialogState(() {
                                  int jarak = int.tryParse(val) ?? 0;
                                  ongkir = jarak * tarifOngkirPerKm;
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tarif Ongkir: Rp ${_formatRupiah(tarifOngkirPerKm)} / KM',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            if (ongkir > 0)
                              Text(
                                'Biaya Tambahan (Ongkir): Rp ${_formatRupiah(ongkir)}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    const Divider(),
                    const SizedBox(height: 8),

                    // --- 2. TOTAL HARGA ---
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal Menu:'),
                            Text('Rp ${_formatRupiah(_subtotalPrice)}'),
                          ],
                        ),
                        if (ongkir > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Ongkos Kirim:'),
                              Text('Rp ${_formatRupiah(ongkir)}', style: const TextStyle(color: Colors.deepOrange)),
                            ],
                          ),
                        ],
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Tagihan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(
                              'Rp ${_formatRupiah(totalBayar)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.deepOrange),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // --- 3. METODE PEMBAYARAN ---
                    const Text('Metode Pembayaran:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Cash', label: Text('Cash'), icon: Icon(Icons.money)),
                        ButtonSegment(value: 'QRIS', label: Text('QRIS'), icon: Icon(Icons.qr_code_2)),
                        ButtonSegment(value: 'Transfer', label: Text('Transfer'), icon: Icon(Icons.account_balance)),
                      ],
                      selected: {selectedPaymentMethod},
                      onSelectionChanged: (Set<String> newSelection) {
                        setDialogState(() {
                          selectedPaymentMethod = newSelection.first;
                          paymentProof = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    if (selectedPaymentMethod == 'Cash') ...[
                      TextField(
                        controller: bayarController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Nominal Bayar (Rp)',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ] else if (selectedPaymentMethod == 'QRIS') ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            Image.network(
                              'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=WARUNG_JIHU_RATNA_$totalBayar',
                              width: 160,
                              height: 160,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.qr_code, size: 120, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Scan QRIS di atas untuk membayar',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const Text(
                              'Dapat menggunakan GoPay, OVO, Dana, ShopeePay, atau m-Banking',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ] else if (selectedPaymentMethod == 'Transfer') ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pilih Rekening Tujuan:',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const Divider(),
                            _buildBankDetail('BCA', '123-456-7890', 'a.n. Ratna'),
                            const SizedBox(height: 8),
                            _buildBankDetail('BRI', '0987-01-012345-53-0', 'a.n. Ratna'),
                            const SizedBox(height: 8),
                            _buildBankDetail('Mandiri', '142-00-1234567-8', 'a.n. Ratna'),
                          ],
                        ),
                      ),
                    ],

                    // BUKTI BAYAR UNTUK QRIS & TRANSFER
                    if (selectedPaymentMethod == 'QRIS' || selectedPaymentMethod == 'Transfer') ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text(
                        'Bukti Pembayaran (Wajib):',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              final ImagePicker picker = ImagePicker();
                              final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                              if (image != null) {
                                setDialogState(() {
                                  paymentProof = image;
                                });
                              }
                            },
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Unggah Bukti'),
                          ),
                          const SizedBox(width: 8),
                          if (paymentProof != null)
                            const Expanded(
                              child: Text(
                                'Bukti Ter-unggah!',
                                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                      if (paymentProof != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb
                              ? Image.network(paymentProof!.path, height: 120, fit: BoxFit.cover)
                              : Image.file(File(paymentProof!.path), height: 120, fit: BoxFit.cover),
                        ),
                      ]
                    ]
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (selectedOrderType == 'Order dari Rumah') {
                      if (alamatController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Harap isi alamat lengkap atau gunakan GPS!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      if (jarakController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Harap isi estimasi jarak rumah!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                    }

                    if (selectedPaymentMethod == 'Cash') {
                      int bayar = int.tryParse(bayarController.text) ?? 0;
                      if (bayar < totalBayar) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Uang pembayaran kurang!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      int kembalian = bayar - totalBayar;
                      Navigator.pop(context);
                      _showReceiptDialog(
                        bayar: bayar,
                        kembalian: kembalian,
                        paymentMethod: selectedPaymentMethod,
                        orderType: selectedOrderType,
                        alamat: alamatController.text.trim(),
                        ongkir: ongkir,
                        totalBayar: totalBayar,
                      );
                    } else {
                      if (paymentProof == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Harap sertakan/unggah bukti pembayaran terlebih dahulu!'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(context);
                      _showReceiptDialog(
                        bayar: totalBayar,
                        kembalian: 0,
                        paymentMethod: selectedPaymentMethod,
                        orderType: selectedOrderType,
                        alamat: alamatController.text.trim(),
                        ongkir: ongkir,
                        totalBayar: totalBayar,
                      );
                    }
                  },
                  child: Text(
                    selectedPaymentMethod == 'Cash'
                        ? 'Proses Pembayaran'
                        : 'Konfirmasi Pembayaran Lunas',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBankDetail(String bank, String norek, String atasNama) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$bank - $norek', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            Text(atasNama, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 18),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: norek));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Nomor Rekening $bank berhasil disalin!'), duration: const Duration(seconds: 1)),
            );
          },
        )
      ],
    );
  }

  String _formatRupiah(int number) {
    return number.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  // ==========================================
  // GENERATE PDF STRUK
  // ==========================================
  Future<Uint8List> _generatePdfReceipt({
    required int bayar,
    required int kembalian,
    required String paymentMethod,
    required String orderType,
    required String alamat,
    required int ongkir,
    required int totalBayar,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();

    final logoImage = await networkImage(
      'https://cdn-icons-png.flaticon.com/512/869/869636.png',
    );

    final dateStr =
        "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
    final timeStr =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB";
    final receiptNo =
        "TRX-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}";

    const roll58Format = PdfPageFormat(
      58 * PdfPageFormat.mm,
      double.infinity,
      marginAll: 3 * PdfPageFormat.mm,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: roll58Format,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Image(
                  logoImage,
                  width: 35,
                  height: 35,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'WARUNG JIHU RATNA',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              pw.SizedBox(height: 1),
              pw.Center(
                child: pw.Text(
                  'JL. PONPES MAMBAUL ULUM, DUSUN MEGA',
                  style: const pw.TextStyle(fontSize: 5.5),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'SUKODADI, PAITON, PROBOLINGGO',
                  style: const pw.TextStyle(fontSize: 5.5),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'TELP: 0823-3178-9769',
                  style: const pw.TextStyle(fontSize: 5.5),
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                '================================================',
                style: const pw.TextStyle(fontSize: 5),
              ),
              pw.Row(
                children: [
                  pw.SizedBox(
                      width: 32,
                      child: pw.Text('No. Trans', style: const pw.TextStyle(fontSize: 5.5))),
                  pw.Text(': $receiptNo', style: const pw.TextStyle(fontSize: 5.5)),
                ],
              ),
              pw.Row(
                children: [
                  pw.SizedBox(
                      width: 32,
                      child: pw.Text('Tgl / Jam', style: const pw.TextStyle(fontSize: 5.5))),
                  pw.Text(': $dateStr $timeStr', style: const pw.TextStyle(fontSize: 5.5)),
                ],
              ),
              pw.Row(
                children: [
                  pw.SizedBox(
                      width: 32,
                      child: pw.Text('Kasir', style: const pw.TextStyle(fontSize: 5.5))),
                  pw.Text(': $_namaKasir', style: const pw.TextStyle(fontSize: 5.5)),
                ],
              ),
              pw.Row(
                children: [
                  pw.SizedBox(
                      width: 32,
                      child: pw.Text('Pesanan', style: const pw.TextStyle(fontSize: 5.5))),
                  pw.Text(': $orderType', style: pw.TextStyle(fontSize: 5.5, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.Row(
                children: [
                  pw.SizedBox(
                      width: 32,
                      child: pw.Text('Metode', style: const pw.TextStyle(fontSize: 5.5))),
                  pw.Text(': $paymentMethod', style: const pw.TextStyle(fontSize: 5.5)),
                ],
              ),
              if (alamat.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text('Alamat Kirim:', style: const pw.TextStyle(fontSize: 5.5, fontWeight: pw.FontWeight.bold)),
                pw.Text(alamat, style: const pw.TextStyle(fontSize: 5)),
              ],
              pw.Text(
                '------------------------------------------------',
                style: const pw.TextStyle(fontSize: 5),
              ),
              ..._cart.map((item) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      item.displayName.toUpperCase(),
                      style: const pw.TextStyle(fontSize: 6.5),
                    ),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          '  ${item.quantity} PCS  x  ${_formatRupiah(item.customPrice)}',
                          style: const pw.TextStyle(fontSize: 6),
                        ),
                        pw.Text(
                          _formatRupiah(item.totalPrice),
                          style: const pw.TextStyle(fontSize: 6),
                        ),
                      ],
                    ),
                  ],
                );
              }),
              pw.Text(
                '------------------------------------------------',
                style: const pw.TextStyle(fontSize: 5),
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('SUBTOTAL :', style: const pw.TextStyle(fontSize: 6)),
                  pw.Text(_formatRupiah(_subtotalPrice), style: const pw.TextStyle(fontSize: 6)),
                ],
              ),
              if (ongkir > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('ONGKIR :', style: const pw.TextStyle(fontSize: 6)),
                    pw.Text(_formatRupiah(ongkir), style: const pw.TextStyle(fontSize: 6)),
                  ],
                ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL ITEM : $_totalItemCount', style: const pw.TextStyle(fontSize: 6)),
                  pw.Text('TOTAL : ${_formatRupiah(totalBayar)}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7)),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('BAYAR ($paymentMethod) :', style: const pw.TextStyle(fontSize: 6)),
                  pw.Text(_formatRupiah(bayar), style: const pw.TextStyle(fontSize: 6)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('KEMBALI :', style: const pw.TextStyle(fontSize: 6)),
                  pw.Text(_formatRupiah(kembalian), style: const pw.TextStyle(fontSize: 6)),
                ],
              ),
              pw.Text(
                '================================================',
                style: const pw.TextStyle(fontSize: 5),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'TERIMA KASIH',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6.5),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  void _showPdfPreview({
    required int bayar,
    required int kembalian,
    required String paymentMethod,
    required String orderType,
    required String alamat,
    required int ongkir,
    required int totalBayar,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Cetak / Simpan Struk'),
          ),
          body: PdfPreview(
            dpi: 300,
            build: (format) => _generatePdfReceipt(
              bayar: bayar,
              kembalian: kembalian,
              paymentMethod: paymentMethod,
              orderType: orderType,
              alamat: alamat,
              ongkir: ongkir,
              totalBayar: totalBayar,
            ),
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: false,
            canChangePageFormat: false,
          ),
        ),
      ),
    );
  }

  void _showReceiptDialog({
    required int bayar,
    required int kembalian,
    required String paymentMethod,
    required String orderType,
    required String alamat,
    required int ongkir,
    required int totalBayar,
  }) {
    final now = DateTime.now();
    final dateStr =
        "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
    final timeStr =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB";
    final receiptNo =
        "TRX-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          content: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Image.network(
                      'https://cdn-icons-png.flaticon.com/512/869/869636.png',
                      width: 50,
                      height: 50,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.storefront_rounded,
                        size: 45,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Center(
                    child: Text(
                      'WARUNG JIHU RATNA',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const Center(
                    child: Text(
                      'JL. PONPES MAMBAUL ULUM, DUSUN MEGA\nSUKODADI, PAITON, PROBOLINGGO\nTELP: 0823-3178-9769',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ),
                  const Text(
                    '==========================================',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                  Text('No. Trans : $receiptNo', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                  Text('Tgl / Jam  : $dateStr $timeStr', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                  Text('Kasir      : $_namaKasir', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                  Text('Pesanan    : $orderType', style: const TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.bold)),
                  Text('Metode     : $paymentMethod', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                  if (alamat.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text('Alamat     : $alamat', style: const TextStyle(fontFamily: 'monospace', fontSize: 10)),
                  ],
                  const Text(
                    '------------------------------------------',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                  ..._cart.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.displayName.toUpperCase(),
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '  ${item.quantity} PCS  x  ${_formatRupiah(item.customPrice)}',
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                                ),
                                Text(
                                  _formatRupiah(item.totalPrice),
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )),
                  const Text(
                    '------------------------------------------',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('SUBTOTAL :', style: TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      Text(_formatRupiah(_subtotalPrice), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                    ],
                  ),
                  if (ongkir > 0)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ONGKIR :', style: TextStyle(fontFamily: 'monospace', fontSize: 11)),
                        Text(_formatRupiah(ongkir), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      ],
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TOTAL ITEM : $_totalItemCount', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      Text('TOTAL : ${_formatRupiah(totalBayar)}',
                          style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('BAYAR ($paymentMethod) :', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      Text(_formatRupiah(bayar), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('KEMBALI :', style: TextStyle(fontFamily: 'monospace', fontSize: 11)),
                      Text(_formatRupiah(kembalian), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                    ],
                  ),
                  const Text(
                    '==========================================',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'TERIMA KASIH',
                      style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () => _showPdfPreview(
                bayar: bayar,
                kembalian: kembalian,
                paymentMethod: paymentMethod,
                orderType: orderType,
                alamat: alamat,
                ongkir: ongkir,
                totalBayar: totalBayar,
              ),
              icon: const Icon(Icons.print),
              label: const Text('Cetak / Simpan Struk'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                setState(() {
                  _cart.clear();
                  _selectedTab = 0;
                });
                Navigator.pop(context);
              },
              child: const Text('Selesai'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // FITUR ULASAN & RATING PENGUNJUNG
  // ==========================================
  void _showAddReviewDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController commentController = TextEditingController();
    double currentRating = 5;
    XFile? pickedImage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setReviewState) {
            return AlertDialog(
              title: const Text('Beri Ulasan & Rating'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Anda',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Rating / Bintang:'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < currentRating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 30,
                          ),
                          onPressed: () {
                            setReviewState(() {
                              currentRating = index + 1.0;
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Komentar Pengunjung',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final ImagePicker picker = ImagePicker();
                            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                            if (image != null) {
                              setReviewState(() {
                                pickedImage = image;
                              });
                            }
                          },
                          icon: const Icon(Icons.add_a_photo),
                          label: const Text('Upload Foto'),
                        ),
                        const SizedBox(width: 8),
                        if (pickedImage != null)
                          const Expanded(
                            child: Text(
                              'Foto Terpilih!',
                              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                    if (pickedImage != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? Image.network(pickedImage!.path, height: 100, fit: BoxFit.cover)
                            : Image.file(File(pickedImage!.path), height: 100, fit: BoxFit.cover),
                      ),
                    ]
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (nameController.text.trim().isEmpty || commentController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Nama dan Komentar wajib diisi!'), backgroundColor: Colors.red),
                      );
                      return;
                    }

                    setState(() {
                      _reviews.insert(
                        0,
                        Review(
                          name: nameController.text.trim(),
                          rating: currentRating,
                          comment: commentController.text.trim(),
                          imagePath: pickedImage?.path,
                          date: DateTime.now(),
                        ),
                      );
                    });

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Terima kasih atas ulasan Anda!'), backgroundColor: Colors.green),
                    );
                  },
                  child: const Text('Kirim Ulasan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildReviewSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ulasan Pengunjung',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _showAddReviewDialog,
                icon: const Icon(Icons.rate_review),
                label: const Text('Tulis Ulasan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _reviews.isEmpty
              ? const Center(child: Text('Belum ada ulasan dari pengunjung.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _reviews.length,
                  itemBuilder: (context, index) {
                    final review = _reviews[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  review.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 18),
                                    const SizedBox(width: 4),
                                    Text(
                                      review.rating.toString(),
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                )
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${review.date.day}/${review.date.month}/${review.date.year}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            Text(review.comment, style: const TextStyle(fontSize: 14)),
                            if (review.imagePath != null) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: kIsWeb
                                    ? Image.network(review.imagePath!, height: 120, fit: BoxFit.cover)
                                    : Image.file(File(review.imagePath!), height: 120, fit: BoxFit.cover),
                              ),
                            ]
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildProductGrid() {
    final filteredProducts = _selectedCategory == 'Semua'
        ? _products
        : _products.where((p) => p.category == _selectedCategory).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Semua', 'Makanan', 'Minuman'].map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8.0),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 160,
              childAspectRatio: 0.72,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final product = filteredProducts[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 3,
                child: InkWell(
                  onTap: () => _onProductTap(product),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.fastfood, size: 50),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              product.isCustomPrice
                                  ? 'Req. Harga'
                                  : 'Rp ${_formatRupiah(product.price)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: product.isCustomPrice
                                    ? Colors.deepOrange
                                    : Colors.green[700],
                                fontWeight: product.isCustomPrice
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCartSection() {
    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              'Keranjang Belanja',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _cart.isEmpty
                ? const Center(child: Text('Keranjang masih kosong'))
                : ListView.builder(
                    itemCount: _cart.length,
                    itemBuilder: (context, index) {
                      final item = _cart[index];
                      return ListTile(
                        title: Text(item.displayName),
                        subtitle: Text(
                            'Rp ${_formatRupiah(item.customPrice)} x ${item.quantity}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _removeFromCart(item),
                            ),
                            Text('${item.quantity}'),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => _addToCart(
                                  item.product,
                                  item.customPrice,
                                  item.selectedVariant),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal:',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Rp ${_formatRupiah(_subtotalPrice)}',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrange)),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _cart.isEmpty ? null : _showCheckoutDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Proses Pesanan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir Warung Jihu Ratna'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          TextButton.icon(
            onPressed: _showChangeKasirDialog,
            icon: const Icon(Icons.person_pin_rounded, color: Colors.deepOrange),
            label: Text(
              _namaKasir,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isMobile
          ? IndexedStack(
              index: _selectedTab,
              children: [
                _buildProductGrid(),
                _buildCartSection(),
                _buildReviewSection(),
              ],
            )
          : Row(
              children: [
                Expanded(flex: 3, child: _buildProductGrid()),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 2,
                  child: _selectedTab == 2 ? _buildReviewSection() : _buildCartSection(),
                ),
              ],
            ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: _selectedTab,
              onTap: (index) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                setState(() {
                  _selectedTab = index;
                });
              },
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.storefront),
                  label: 'Menu Utama',
                ),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: _totalItemCount > 0,
                    label: Text('$_totalItemCount'),
                    child: const Icon(Icons.shopping_cart),
                  ),
                  label: 'Keranjang',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.star_rate_rounded),
                  label: 'Ulasan',
                ),
              ],
            )
          : null,
    );
  }
}