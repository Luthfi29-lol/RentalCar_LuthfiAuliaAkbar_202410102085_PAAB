import 'package:flutter/material.dart';
import 'dart:async';
import 'package:contoh_modul6/models/car_model.dart';
import 'package:contoh_modul6/services/car_service.dart';
import 'package:contoh_modul6/widgets/car_card.dart';
import 'package:contoh_modul6/widgets/loading_indicator.dart';
import 'package:contoh_modul6/screens/car/car_form_screen.dart';
import 'package:contoh_modul6/services/auth_service.dart';
import 'package:contoh_modul6/screens/auth/login_screen.dart';
import 'package:contoh_modul6/screens/booking/booking_list_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _role = 'user';
  String _token = ''; // Tambahkan variabel token
  int _currentIndex = 0; // Untuk navigasi bottom bar
  
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _fetchCars();
  }

  // Load role dan token sekaligus
  Future<void> _loadInitialData() async {
    final role = await AuthService.getRole();
    final token = await AuthService.getToken(); // Pastikan AuthService punya method ini
    if (mounted) {
      setState(() {
        _role = role ?? 'user';
        _token = token ?? '';
      });
    }
  }

  Future<void> _fetchCars([String? searchQuery]) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final result = await CarService.getCars(search: searchQuery);
      if (mounted) {
        setState(() {
          _cars = result['cars'] as List<CarModel>;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ... (Fungsi _deleteCar dan _logout tetap sama seperti kode Anda sebelumnya)
  Future<void> _deleteCar(CarModel car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mobil'),
        content: Text('Apakah Anda yakin ingin menghapus ${car.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await CarService.deleteCar(car.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mobil berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          _fetchCars();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // Widget untuk isi Katalog Mobil (dipisah agar rapi)
  Widget _buildCarCatalog() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Cari mobil',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                        _fetchCars();
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              setState(() {});
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(const Duration(milliseconds: 500), () {
                _fetchCars(value);
              });
            },
          ),
        ),
        Expanded(
          child: _isLoading
              ? const LoadingIndicator(message: 'Memuat data mobil...')
              : _errorMessage.isNotEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _errorMessage,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _fetchCars(_searchController.text),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : _cars.isEmpty
                      ? const Center(child: Text('Tidak ada data mobil'))
                      : RefreshIndicator(
                          onRefresh: () => _fetchCars(_searchController.text),
                          child: ListView.builder(
                            itemCount: _cars.length,
                            itemBuilder: (context, index) {
                              final car = _cars[index];
                              return CarCard(
                                car: car,
                                onEdit: _role == 'admin' ? () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CarFormScreen(car: car),
                                    ),
                                  );
                                  if (result == true) {
                                    _fetchCars(_searchController.text);
                                  }
                                } : null,
                                onDelete: _role == 'admin' ? () => _deleteCar(car) : null,
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // List halaman berdasarkan index bottom bar
    final List<Widget> pages = [
      _buildCarCatalog(),
      BookingListScreen(token: _token, role: _role),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 
            ? 'Car Rental ${_role.toUpperCase()}' 
            : 'Daftar Pesanan'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      // Body berubah sesuai index yang dipilih
      body: pages[_currentIndex],
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF1A1A2E),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Katalog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Pesanan',
          ),
        ],
      ),
      
      floatingActionButton: (_role == 'admin' && _currentIndex == 0) ? FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CarFormScreen(),
            ),
          );
          if (result == true) {
            _fetchCars(_searchController.text);
          }
        },
        backgroundColor: const Color(0xFF1A1A2E),
        child: const Icon(Icons.add, color: Colors.white),
      ) : null,
    );
  }
}