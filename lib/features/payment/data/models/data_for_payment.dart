import 'dart:convert';

DataForPayment dataForPaymentFromJson(String str) =>
    DataForPayment.fromJson(json.decode(str));

String dataForPaymentToJson(DataForPayment data) => json.encode(data.toJson());

class DataForPayment {
  String? busNumber;
  String? source;
  String? destination;
  String? bookingStatus;
  List<String>? seat;
  DateTime? bookedAt;
  double? totalPrice;
  double? pricePerSeat;
  int? totalSeat;
  String? pidx;
  String? paymentUrl;
  int? bookingId;

  DataForPayment({
    this.busNumber,
    this.source,
    this.destination,
    this.bookingStatus,
    this.seat,
    this.bookedAt,
    this.totalPrice,
    this.pricePerSeat,
    this.totalSeat,
    this.pidx,
    this.paymentUrl,
    this.bookingId,
  });

  factory DataForPayment.fromJson(Map<String, dynamic> json) {
    // Parse seats correctly — was hardcoded to ["a"] which is a critical bug
    List<String> parsedSeats = [];
    if (json['seat'] != null) {
      parsedSeats = List<String>.from(json['seat'].map((x) => x.toString()));
    }

    // total_price may be int or double
    double? totalPrice = (json['total_price'] as num?)?.toDouble();
    int? totalSeat = json['total_seat'] as int?;

    // price_per_seat comes back as a String "1500.00" from Django DecimalField
    double? pricePerSeat;
    final rawPps = json['price_per_seat'];
    if (rawPps != null) {
      if (rawPps is num) {
        pricePerSeat = rawPps.toDouble();
      } else if (rawPps is String) {
        pricePerSeat = double.tryParse(rawPps);
      }
    }
    // Fallback: derive from total
    if (pricePerSeat == null && totalPrice != null && totalSeat != null && totalSeat > 0) {
      pricePerSeat = totalPrice / totalSeat;
    }

    return DataForPayment(
      busNumber: json['bus_number'],
      source: json['source'],
      destination: json['destination'],
      bookingStatus: json['booking_status'],
      seat: parsedSeats,
      bookedAt: json['booked_at'] == null
          ? null
          : DateTime.parse(json['booked_at']),
      totalPrice: totalPrice,
      pricePerSeat: pricePerSeat,
      totalSeat: totalSeat,
      pidx: json['pidx'],
      paymentUrl: json['payment_url'],
      bookingId: json['booking_id'],
    );
  }

  Map<String, dynamic> toJson() => {
        'bus_number': busNumber,
        'source': source,
        'destination': destination,
        'booking_status': bookingStatus,
        'seat': seat ?? [],
        'booked_at': bookedAt?.toIso8601String(),
        'total_price': totalPrice,
        'price_per_seat': pricePerSeat,
        'total_seat': totalSeat,
        'pidx': pidx,
        'payment_url': paymentUrl,
        'booking_id': bookingId,
      };
}
