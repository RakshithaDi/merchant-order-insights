class MerchantOrder {
  MerchantOrder({
    required this.id,
    required this.waybill,
    required this.status,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.destinationCity,
    required this.destinationAddress,
    required this.destinationWarehouse,
    required this.cod,
    required this.weightKg,
    required this.deliveryCharge,
    required this.createdAt,
    required this.merchantName,
    required this.merchantCode,
    required this.pickupAddress,
    required this.originCity,
    required this.originWarehouse,
    required this.pickupLat,
    required this.pickupLng,
    required this.currentLat,
    required this.currentLng,
    required this.destinationLat,
    required this.destinationLng,
  });

  final String id;
  final String waybill;
  final String status;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String destinationCity;
  final String destinationAddress;
  final String destinationWarehouse;
  final double cod;
  final double weightKg;
  final double deliveryCharge;
  final String createdAt;
  final String merchantName;
  final String merchantCode;
  final String pickupAddress;
  final String originCity;
  final String originWarehouse;
  final double pickupLat;
  final double pickupLng;
  final double currentLat;
  final double currentLng;
  final double destinationLat;
  final double destinationLng;

  factory MerchantOrder.fromJson(Map<String, dynamic> json) {
    return MerchantOrder(
      id: json['id'].toString(),
      waybill: json['waybill'].toString(),
      status: json['status'].toString(),
      customerName: json['customerName'].toString(),
      customerEmail: json['customerEmail'].toString(),
      customerPhone: json['customerPhone'].toString(),
      destinationCity: json['destinationCity'].toString(),
      destinationAddress: json['destinationAddress'].toString(),
      destinationWarehouse: json['destinationWarehouse'].toString(),
      cod: (json['cod'] as num).toDouble(),
      weightKg: (json['weightKg'] as num).toDouble(),
      deliveryCharge: (json['deliveryCharge'] as num).toDouble(),
      createdAt: json['createdAt'].toString(),
      merchantName: json['merchantName'].toString(),
      merchantCode: json['merchantCode'].toString(),
      pickupAddress: json['pickupAddress'].toString(),
      originCity: json['originCity'].toString(),
      originWarehouse: json['originWarehouse'].toString(),
      pickupLat: (json['pickupLat'] as num).toDouble(),
      pickupLng: (json['pickupLng'] as num).toDouble(),
      currentLat: (json['currentLat'] as num).toDouble(),
      currentLng: (json['currentLng'] as num).toDouble(),
      destinationLat: (json['destinationLat'] as num).toDouble(),
      destinationLng: (json['destinationLng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'waybill': waybill,
        'status': status,
        'customerName': customerName,
        'customerEmail': customerEmail,
        'customerPhone': customerPhone,
        'destinationCity': destinationCity,
        'destinationAddress': destinationAddress,
        'destinationWarehouse': destinationWarehouse,
        'cod': cod,
        'weightKg': weightKg,
        'deliveryCharge': deliveryCharge,
        'createdAt': createdAt,
        'merchantName': merchantName,
        'merchantCode': merchantCode,
        'pickupAddress': pickupAddress,
        'originCity': originCity,
        'originWarehouse': originWarehouse,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'currentLat': currentLat,
        'currentLng': currentLng,
        'destinationLat': destinationLat,
        'destinationLng': destinationLng,
      };
}

class OrderRemark {
  OrderRemark({
    required this.remarkedBy,
    required this.remark,
    required this.tags,
    required this.remarkDate,
    required this.readBy,
  });

  final String remarkedBy;
  final String remark;
  final String tags;
  final String remarkDate;
  final int readBy;

  factory OrderRemark.fromJson(Map<String, dynamic> json) {
    return OrderRemark(
      remarkedBy: json['remarkedBy'].toString(),
      remark: json['remark'].toString(),
      tags: json['tags']?.toString() ?? 'No Specified Tags',
      remarkDate: json['remarkDate'].toString(),
      readBy: (json['readBy'] as num?)?.toInt() ?? 0,
    );
  }
}

class HistoryEvent {
  HistoryEvent({
    required this.title,
    required this.detail,
    required this.actor,
    required this.role,
  });

  final String title;
  final String detail;
  final String actor;
  final String role;

  factory HistoryEvent.fromJson(Map<String, dynamic> json) {
    return HistoryEvent(
      title: json['title'].toString(),
      detail: json['detail']?.toString() ?? '',
      actor: json['actor']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}

class TrackingSnapshot {
  TrackingSnapshot({
    required this.orderId,
    required this.status,
    required this.pickupLat,
    required this.pickupLng,
    required this.currentLat,
    required this.currentLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.route,
  });

  final String orderId;
  final String status;
  final double pickupLat;
  final double pickupLng;
  final double currentLat;
  final double currentLng;
  final double destinationLat;
  final double destinationLng;
  final List<List<double>> route;

  factory TrackingSnapshot.fromJson(Map<String, dynamic> json) {
    final route = (json['route'] as List<dynamic>? ?? [])
        .map((point) => (point as List<dynamic>).map((n) => (n as num).toDouble()).toList())
        .toList();
    return TrackingSnapshot(
      orderId: json['orderId'].toString(),
      status: json['status'].toString(),
      pickupLat: (json['pickupLat'] as num).toDouble(),
      pickupLng: (json['pickupLng'] as num).toDouble(),
      currentLat: (json['currentLat'] as num).toDouble(),
      currentLng: (json['currentLng'] as num).toDouble(),
      destinationLat: (json['destinationLat'] as num).toDouble(),
      destinationLng: (json['destinationLng'] as num).toDouble(),
      route: route,
    );
  }
}

class OrderStatus {
  static const all = 'all';
  static const draft = 'draft';
  static const confirmed = 'confirmed';
  static const cancelled = 'cancelled';
  static const delivered = 'delivered';
  static const partiallyDelivered = 'partially_delivered';
  static const rescheduled = 'rescheduled';
  static const failedToDeliver = 'failed_to_deliver';
  static const pickupRiderAssigned = 'pickup_rider_assigned';
  static const pickedUp = 'picked_up';

  static const labels = {
    all: 'All Orders',
    draft: 'Draft',
    confirmed: 'Confirmed',
    cancelled: 'Cancelled',
    delivered: 'Delivered',
    partiallyDelivered: 'Partially Delivered',
    rescheduled: 'Rescheduled',
    failedToDeliver: 'Failed To Deliver',
    pickupRiderAssigned: 'Pickup Rider Assigned',
    pickedUp: 'Picked Up',
  };

  static String label(String status) => labels[status] ?? status;

  static List<MerchantOrder> filter(List<MerchantOrder> orders, String? status) {
    if (status == null || status == all || status.isEmpty) return orders;
    return orders.where((order) => order.status == status).toList();
  }
}
