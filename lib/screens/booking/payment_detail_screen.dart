import 'package:flutter/material.dart';
import '../../models/payment_model.dart';
import '../../services/booking_service.dart';

class PaymentDetailScreen extends StatefulWidget {
  final String paymentId;
  final String token;

  const PaymentDetailScreen({super.key, required this.paymentId, required this.token});

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  late Future<PaymentDetailModel> futurePayment;

  @override
  void initState() {
    super.initState();
    futurePayment = BookingService().fetchPaymentDetail(widget.token, widget.paymentId);
  }

  // Fungsi helper untuk menangani substring tanggal secara aman
  String _formatDateSafely(String? date) {
    if (date == null || date.isEmpty || date == '-') return '-';
    if (date.length >= 10) {
      return date.substring(0, 10);
    }
    return date; // Kembalikan apa adanya jika kurang dari 10 karakter
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Pembayaran'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<PaymentDetailModel>(
        future: futurePayment,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Data tidak ditemukan'));
          }

          final payment = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                          const SizedBox(height: 8),
                          Text(
                            'Rp ${payment.amount ?? 0}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            payment.status?.toUpperCase() ?? '-',
                            style: TextStyle(
                              color: payment.status?.toLowerCase() == 'success' || payment.status?.toLowerCase() == 'pending' 
                                  ? Colors.green 
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 32),
                    _buildInfoRow('Kode Pembayaran', payment.paymentCode ?? '-'),
                    _buildInfoRow('Metode', payment.method ?? '-'),
                    _buildInfoRow('Bank', payment.bankName ?? '-'),
                    _buildInfoRow('No. Rekening', payment.accountNumber ?? '-'),
                    _buildInfoRow('ID Transaksi', payment.transactionId ?? '-'),
                    // Menggunakan fungsi format tanggal yang aman
                    _buildInfoRow('Tanggal Bayar', _formatDateSafely(payment.paidAt)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          // Flexible ditambahkan agar jika teks terlalu panjang tidak overflow
          Flexible(
            child: Text(
              value, 
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}