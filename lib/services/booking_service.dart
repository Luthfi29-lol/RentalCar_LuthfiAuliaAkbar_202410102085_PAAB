import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking_model.dart';
import '../models/payment_model.dart';
import 'dart:developer' as dev;

class BookingService {
  final String baseUrl = "https://car-rental-api-silk.vercel.app/api";

  Future<PaymentDetailModel> fetchPaymentDetail(String token, String paymentId) async {
  final response = await http.get(
    Uri.parse('$baseUrl/payments/$paymentId'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> body = json.decode(response.body);
    
    // Berdasarkan Debug Console kamu: 
    // Data ada di body['data']['payments'], dan itu adalah List []
    if (body['data'] != null && 
        body['data']['payments'] != null && 
        (body['data']['payments'] as List).isNotEmpty) {
      
      // Ambil elemen pertama dari list tersebut
      final paymentList = body['data']['payments'] as List;
      return PaymentDetailModel.fromJson(paymentList[0]);
      
    } else {
      throw Exception('Data pembayaran tidak ditemukan di dalam List API');
    }
  } else {
    throw Exception('Gagal memuat detail pembayaran. Status: ${response.statusCode}');
  }
}

  Future<bool> createPayment(String token, PaymentRequest paymentData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/payments'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(paymentData.toJson()),
    );

    // Status 201 berarti pembayaran berhasil dibuat (menunggu verifikasi)
    return response.statusCode == 201;
  }

  // Fungsi untuk Admin menyelesaikan pesanan
  Future<bool> completeBooking(String token, String id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/$id/complete'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    return response.statusCode == 200;
  }

  // Fungsi untuk Admin mengonfirmasi pesanan
  Future<bool> confirmBooking(String token, String id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/$id/confirm'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    return response.statusCode == 200;
  }

  Future<bool> cancelBooking(String token, String id, String reason) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/$id/cancel'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'reason': reason}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      // Bisa tambahkan log error di sini jika perlu
      return false;
    }
  }

  Future<BookingModel> fetchBookingDetail(String token, String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bookings/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(response.body);
      // Sesuai gambar API: data -> booking
      return BookingModel.fromJson(body['data']['booking']);
    } else {
      throw Exception('Gagal memuat detail pesanan');
    }
  }

  Future<bool> createBooking({
    required String token,
    required String carId,
    required String startDate,
    required String endDate,
    required String pickupLocation,
    required String returnLocation,
    String? notes,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        "car": carId,
        "startDate": startDate,
        "endDate": endDate,
        "pickupLocation": pickupLocation,
        "returnLocation": returnLocation,
        "notes": notes ?? "",
      }),
    );

    if (response.statusCode == 201) {
      return true; // Berhasil dibuat
    } else {
      // Kamu bisa print response.body untuk melihat pesan error dari server jika gagal
      print("Error Create Booking: ${response.body}");
      return false;
    }
  }

  Future<List<BookingModel>> fetchBookings(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bookings'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(response.body);
      // API kamu membungkus list di: data -> bookings
      List<dynamic> data = body['data']['bookings'];
      return data.map((item) => BookingModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat daftar pesanan');
    }
  }
}
