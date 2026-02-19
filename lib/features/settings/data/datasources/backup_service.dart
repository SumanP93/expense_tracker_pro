import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../expense/domain/entities/transaction_entity.dart';
import '../../../expense/data/models/transaction_model.dart';
import 'package:share_plus/share_plus.dart';

class BackupService {
  Future<String> createBackup(List<TransactionEntity> transactions) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/backup_transactions.json');

    final List<Map<String, dynamic>> jsonList = transactions.map((t) => (t as TransactionModel).toJson()).toList();

    await file.writeAsString(jsonEncode(jsonList));
    return file.path;
  }

  Future<List<TransactionModel>> parseBackup(String filePath) async {
    final file = File(filePath);
    final jsonString = await file.readAsString();
    final List<dynamic> jsonList = jsonDecode(jsonString);

    return jsonList.map((json) => TransactionModel.fromJson(json)).toList();
  }

  Future<void> shareBackup(String filePath) async {
    await Share.shareXFiles([XFile(filePath)], text: 'Expense Tracker Backup');
  }
}
