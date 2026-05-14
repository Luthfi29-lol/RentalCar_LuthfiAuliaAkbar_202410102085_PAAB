import 'package:flutter/material.dart';
import '../../models/car_model.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;
  const BookingFormScreen({super.key, required this.car});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _pickupController = TextEditingController();
  final _returnController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  Future<void> _submitBooking() async {
    if (_startDate == null || _endDate == null || _pickupController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi semua data yang wajib')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final token = await AuthService.getToken();
    
    final success = await BookingService().createBooking(
      token: token ?? '',
      carId: widget.car.id.toString(),
      startDate: _startDate!.toIso8601String().split('T')[0],
      endDate: _endDate!.toIso8601String().split('T')[0],
      pickupLocation: _pickupController.text,
      returnLocation: _returnController.text,
      notes: _notesController.text,
    );

    setState(() => _isSubmitting = false);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan Berhasil!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true); // Kembali ke katalog dan beri sinyal sukses
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuat pesanan. Cek ketersediaan mobil.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sewa ${widget.car.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Info Mobil Singkat
              ListTile(
                title: Text(widget.car.name ?? ''),
                subtitle: Text('Harga: Rp ${widget.car.pricePerDay}/hari'),
                leading: const Icon(Icons.directions_car),
              ),
              const Divider(),
              // Pilih Tanggal
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2027));
                        if (picked != null) setState(() => _startDate = picked);
                      },
                      child: Text(_startDate == null ? "Mulai" : _startDate.toString().split(' ')[0]),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 1)), firstDate: DateTime.now(), lastDate: DateTime(2027));
                        if (picked != null) setState(() => _endDate = picked);
                      },
                      child: Text(_endDate == null ? "Selesai" : _endDate.toString().split(' ')[0]),
                    ),
                  ),
                ],
              ),
              TextField(controller: _pickupController, decoration: const InputDecoration(labelText: 'Lokasi Pengambilan')),
              TextField(controller: _returnController, decoration: const InputDecoration(labelText: 'Lokasi Pengembalian')),
              TextField(controller: _notesController, decoration: const InputDecoration(labelText: 'Catatan (Opsional)')),
              const SizedBox(height: 30),
              _isSubmitting 
                ? const CircularProgressIndicator() 
                : ElevatedButton(
                    onPressed: _submitBooking, 
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Konfirmasi Pemesanan')
                  ),
            ],
          ),
        ),
      ),
    );
  }
}