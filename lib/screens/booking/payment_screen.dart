import 'package:flutter/material.dart';
import '../../models/payment_model.dart';
import '../../services/booking_service.dart';

class PaymentScreen extends StatefulWidget {
  final String bookingId;
  final String token;
  final int totalPrice;

  const PaymentScreen({super.key, required this.bookingId, required this.token, required this.totalPrice});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedBank = 'BCA';
  final _accNumberController = TextEditingController();
  final _accNameController = TextEditingController();

  void _submitPayment() async {
    if (_formKey.currentState!.validate()) {
      final payment = PaymentRequest(
        bookingId: widget.bookingId,
        bankName: _selectedBank,
        accountNumber: _accNumberController.text,
        accountName: _accNameController.text,
      );

      bool success = await BookingService().createPayment(widget.token, payment);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran berhasil dikirim, menunggu verifikasi admin.')),
        );
        Navigator.pop(context, true); // Kembali ke detail/list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim pembayaran. Pesanan mungkin sudah dibayar atau dibatalkan.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Total Tagihan: Rp ${widget.totalPrice}', 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            DropdownButtonFormField<String>(
              value: _selectedBank,
              items: ['BCA', 'Mandiri', 'BNI'].map((bank) => 
                DropdownMenuItem(value: bank, child: Text(bank))).toList(),
              onChanged: (val) => setState(() => _selectedBank = val!),
              decoration: const InputDecoration(labelText: 'Pilih Bank'),
            ),
            TextFormField(
              controller: _accNumberController,
              decoration: const InputDecoration(labelText: 'Nomor Rekening Anda'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
            ),
            TextFormField(
              controller: _accNameController,
              decoration: const InputDecoration(labelText: 'Nama Pemilik Rekening'),
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitPayment,
              child: const Text('Kirim Bukti Pembayaran'),
            )
          ],
        ),
      ),
    );
  }
}