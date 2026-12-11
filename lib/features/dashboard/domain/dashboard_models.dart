class OrderStatistics {
  OrderStatistics({required this.ordersCount, required this.totalDeliveryCharge});

  final num ordersCount;
  final num totalDeliveryCharge;

  factory OrderStatistics.fromJson(Map<String, dynamic> json) {
    return OrderStatistics(
      ordersCount: json['ordersCount'] as num,
      totalDeliveryCharge: json['totalDeliveryCharge'] as num,
    );
  }
}

class FinanceStatistics {
  FinanceStatistics({
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoiceValue,
    required this.approvedInvoice,
  });

  final num invoiceValue;
  final num pendingInvoice;
  final num paidInvoiceValue;
  final num approvedInvoice;

  factory FinanceStatistics.fromJson(Map<String, dynamic> json) {
    return FinanceStatistics(
      invoiceValue: json['invoiceValue'] as num,
      pendingInvoice: json['pendingInvoice'] as num,
      paidInvoiceValue: json['paidInvoiceValue'] as num,
      approvedInvoice: json['approvedInvoice'] as num,
    );
  }
}

class StatusStat {
  StatusStat({
    required this.status,
    required this.label,
    required this.orderCount,
    required this.deliveryCharge,
    required this.ratio,
  });

  final String status;
  final String label;
  final int orderCount;
  final double deliveryCharge;
  final int ratio;

  factory StatusStat.fromJson(Map<String, dynamic> json) {
    return StatusStat(
      status: json['status'].toString(),
      label: json['label'].toString(),
      orderCount: (json['orderCount'] as num).toInt(),
      deliveryCharge: (json['deliveryCharge'] as num).toDouble(),
      ratio: (json['ratio'] as num).toInt(),
    );
  }
}

class StatusBucket {
  StatusBucket({
    required this.status,
    required this.label,
    required this.count,
    required this.amount,
  });

  final String status;
  final String label;
  final int count;
  final double amount;

  factory StatusBucket.fromJson(Map<String, dynamic> json) {
    return StatusBucket(
      status: json['status'].toString(),
      label: json['label'].toString(),
      count: (json['count'] as num).toInt(),
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

String formatCompact(num value) {
  if (value.abs() >= 1000) {
    final compact = value / 1000;
    final text = compact >= 100 ? compact.toStringAsFixed(0) : compact.toStringAsFixed(1);
    return '${text}k';
  }
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(1);
}
