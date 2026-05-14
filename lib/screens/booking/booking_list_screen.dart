import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
// Import halaman detail yang baru dibuat
import 'booking_detail_screen.dart';

class BookingListScreen extends StatefulWidget {
  final String token; 
  final String role;  

  const BookingListScreen({super.key, required this.token, required this.role});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  late Future<List<BookingModel>> futureBookings;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // Fungsi untuk memicu muat ulang data
  void _refreshData() {
    setState(() {
      futureBookings = BookingService().fetchBookings(widget.token);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.role == 'admin' ? 'Semua Pesanan (Admin)' : 'Pesanan Saya'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshData(),
        child: FutureBuilder<List<BookingModel>>(
          future: futureBookings,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    'Error: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Belum ada data pemesanan.'));
            }

            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final booking = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    // UPDATE: Penyesuaian Navigator untuk Refresh Data (Nomor 3)
                    onTap: () async {
                      final shouldRefresh = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookingDetailScreen(
                            bookingId: booking.id ?? '', 
                            token: widget.token,
                            role: widget.role,
                          ),
                        ),
                      );

                      // Jika kembali membawa nilai true, segarkan list
                      if (shouldRefresh == true) {
                        _refreshData();
                      }
                    },
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF1A1A2E),
                      child: Icon(Icons.receipt_long, color: Colors.white),
                    ),
                    title: Text(
                      '${booking.bookingCode ?? "No Code"}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Tanggal: ${booking.startDate} s/d ${booking.endDate}'),
                        Text(
                          'Total: Rp ${booking.totalPrice}',
                          style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w600),
                        ),
                        Text('Pembayaran: ${booking.paymentStatus?.toUpperCase()}'),
                      ],
                    ),
                    trailing: _buildStatusBadge(booking.status ?? 'pending'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'success':
      case 'active':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'cancelled':
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}