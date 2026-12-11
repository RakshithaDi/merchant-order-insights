import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/order_models.dart';

/// Builds an .xlsx workbook for the currently visible orders.
class ExcelExporter {
  List<int> buildBytes(List<MerchantOrder> orders) {
    final workbook = Excel.createExcel();
    final sheet = workbook['Orders'];
    workbook.delete('Sheet1');
    sheet.appendRow([
      TextCellValue('Waybill'),
      TextCellValue('Status'),
      TextCellValue('Customer'),
      TextCellValue('Phone'),
      TextCellValue('Destination'),
      TextCellValue('COD'),
      TextCellValue('Weight (kg)'),
      TextCellValue('Delivery Charge'),
      TextCellValue('Created'),
    ]);
    for (final order in orders) {
      sheet.appendRow([
        TextCellValue(order.waybill),
        TextCellValue(OrderStatus.label(order.status)),
        TextCellValue(order.customerName),
        TextCellValue(order.customerPhone),
        TextCellValue(order.destinationCity),
        DoubleCellValue(order.cod),
        DoubleCellValue(order.weightKg),
        DoubleCellValue(order.deliveryCharge),
        TextCellValue(order.createdAt),
      ]);
    }
    return workbook.encode() ?? <int>[];
  }

  Future<File> writeFile(List<MerchantOrder> orders, {String? status}) async {
    final bytes = buildBytes(orders);
    final directory = await getTemporaryDirectory();
    final suffix = status == null || status == OrderStatus.all ? 'all' : status;
    final file = File('${directory.path}/orders_$suffix.xlsx');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
