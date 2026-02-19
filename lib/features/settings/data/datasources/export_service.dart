import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../../../expense/domain/entities/transaction_entity.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class ExportService {
  Future<String> generateCsv(List<TransactionEntity> transactions) async {
    final List<List<dynamic>> rows = [];

    // Add Header
    rows.add(['Date', 'Type', 'Category', 'Amount', 'Note', 'Account']);

    // Add Data
    for (var transaction in transactions) {
      rows.add([
        DateFormat('yyyy-MM-dd').format(transaction.date),
        transaction.type,
        transaction.category,
        transaction.amount,
        transaction.note ?? '',
        transaction.accountId ?? '',
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/transactions_export.csv');
    await file.writeAsString(csv);

    return file.path;
  }

  Future<void> shareCsv(String filePath) async {
    await Share.shareXFiles([XFile(filePath)], text: 'Expense Tracker CSV Export');
  }
}
