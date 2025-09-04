class Servis {
  final int id;
  final int userId;
  final String vehicleType;
  final String complaint;
  final String status;
  final String createdAt;
  final String updatedAt;

  Servis({
    required this.id,
    required this.userId,
    required this.vehicleType,
    required this.complaint,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Servis.fromJson(Map<String, dynamic> json) {
    return Servis(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      vehicleType: json['vehicle_type'] ?? '',
      complaint: json['complaint'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class ServisResponse {
  final String message;
  final List<Servis> data;

  ServisResponse({required this.message, required this.data});

  factory ServisResponse.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List;
    List<Servis> servisList = list.map((i) => Servis.fromJson(i)).toList();

    return ServisResponse(message: json['message'] ?? '', data: servisList);
  }
}

class BookingResponse {
  final String message;
  final BookingData data;

  BookingResponse({required this.message, required this.data});

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      message: json['message'] ?? '',
      data: BookingData.fromJson(json['data'] ?? {}),
    );
  }
}

class BookingData {
  final String bookingDate;
  final String vehicleType;
  final String description;
  final int userId;
  final String updatedAt;
  final String createdAt;
  final int id;

  BookingData({
    required this.bookingDate,
    required this.vehicleType,
    required this.description,
    required this.userId,
    required this.updatedAt,
    required this.createdAt,
    required this.id,
  });

  factory BookingData.fromJson(Map<String, dynamic> json) {
    return BookingData(
      bookingDate: json['booking_date'] ?? '',
      vehicleType: json['vehicle_type'] ?? '',
      description: json['description'] ?? '',
      userId: json['user_id'] ?? 0,
      updatedAt: json['updated_at'] ?? '',
      createdAt: json['created_at'] ?? '',
      id: json['id'] ?? 0,
    );
  }
}
