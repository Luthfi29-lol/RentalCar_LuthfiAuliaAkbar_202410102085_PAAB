import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import 'payment_screen.dart';
import 'payment_detail_screen.dart'; // Tambahkan import ini

class BookingDetailScreen extends StatefulWidget {
  final String bookingId;
  final String token;
  final String role;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
    required this.token,
    required this.role,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Future<BookingModel> futureBooking;

  @override
  void initState() {
    super.initState();
    _loadBookingDetail();
  }

  void _loadBookingDetail() {
    setState(() {
      futureBooking = BookingService().fetchBookingDetail(
        widget.token,
        widget.bookingId,
      );
    });
  }

  void _handleConfirm() async {
    bool success = await BookingService().confirmBooking(
      widget.token,
      widget.bookingId,
    );

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan berhasil dikonfirmasi')),
        );
        _loadBookingDetail(); // Refresh data tanpa pop agar user tetap di halaman ini
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengonfirmasi pesanan')),
        );
      }
    }
  }

  void _showCancelDialog(BookingModel booking) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Pesanan?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Apakah Anda yakin ingin membatalkan pesanan ini?'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: "Masukkan alasan pembatalan",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (reasonController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alasan harus diisi')),
                );
                return;
              }

              bool success = await BookingService().cancelBooking(
                widget.token,
                widget.bookingId,
                reasonController.text,
              );

              if (success) {
                if (mounted) {
                  Navigator.pop(context); // Tutup dialog
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pemesanan berhasil dibatalkan')),
                  );
                  Navigator.pop(context, true); 
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gagal membatalkan pesanan')),
                  );
                }
              }
            },
            child: const Text('Konfirmasi Batal', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _handleComplete() async {
    bool success = await BookingService().completeBooking(
      widget.token,
      widget.bookingId,
    );

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pemesanan berhasil diselesaikan')),
        );
        _loadBookingDetail();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyelesaikan pesanan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<BookingModel>(
        future: futureBooking,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Data tidak ditemukan'));
          }

          final booking = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(
                  title: 'Informasi Sewa',
                  items: [
                    _buildDetailItem('Kode Booking', booking.bookingCode ?? '-'),
                    _buildDetailItem('Status', booking.status?.toUpperCase() ?? '-'),
                    _buildDetailItem('Status Bayar', booking.paymentStatus?.toUpperCase() ?? '-'),
                  ],
                ),
                
                // TOMBOL DETAIL PEMBAYARAN
                if (booking.paymentStatus == 'paid' || booking.paymentStatus == 'pending')
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentDetailScreen(
                              paymentId: booking.paymentId ?? '', 
                              token: widget.token,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('LIHAT DETAIL PEMBAYARAN'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 45)),
                    ),
                  ),

                const SizedBox(height: 16),
                _buildInfoCard(
                  title: 'Lokasi & Waktu',
                  items: [
                    _buildDetailItem('Tanggal Mulai', booking.startDate ?? '-'),
                    _buildDetailItem('Tanggal Selesai', booking.endDate ?? '-'),
                    _buildDetailItem('Lokasi Jemput', booking.pickupLocation ?? '-'),
                    _buildDetailItem('Lokasi Kembali', booking.returnLocation ?? '-'),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInfoCard(
                  title: 'Ringkasan Biaya',
                  items: [
                    _buildDetailItem('Total Harga', 'Rp ${booking.totalPrice}', isBold: true),
                  ],
                ),
                const SizedBox(height: 24),

                // LOGIKA TOMBOL ACTION
                if (widget.role == 'admin' && booking.status?.toLowerCase() == 'pending')
                  _buildActionButton('KONFIRMASI PESANAN', Colors.green, Icons.check_circle, _handleConfirm),

                if (widget.role == 'admin' && booking.status?.toLowerCase() == 'confirmed')
                  _buildActionButton('SELESAIKAN PESANAN', Colors.blueAccent, Icons.done_all, _handleComplete),

                if (booking.paymentStatus == 'unpaid' && booking.status != 'cancelled')
                  _buildActionButton('BAYAR SEKARANG', Colors.orange, Icons.payment, () async {
                    final refresh = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentScreen(
                          bookingId: widget.bookingId,
                          token: widget.token,
                          totalPrice: booking.totalPrice ?? 0,
                        ),
                      ),
                    );
                    if (refresh == true) _loadBookingDetail();
                  }),

                if (booking.status?.toLowerCase() == 'pending')
                  const SizedBox(height: 10),
                if (booking.status?.toLowerCase() == 'pending')
                  _buildActionButton('BATALKAN PESANAN', Colors.red, Icons.cancel, () => _showCancelDialog(booking)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, IconData icon, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: onPressed,
          icon: Icon(icon, color: Colors.white),
          label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> items}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}