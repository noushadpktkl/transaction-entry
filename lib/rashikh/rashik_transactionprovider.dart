// import 'dart:async';
// import 'dart:io' show File;
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart' as pp;
// import 'package:csv/csv.dart';
// import 'package:universal_html/html.dart' as html;
//
// class RashikBankBalanceProvider extends ChangeNotifier {
//   final bankController = TextEditingController();
//
//   static const String _collection = 'BANK BALANCE';
//   static const String _document = 'BANK BALANCE';
//
//   int? lastBankAmount;
//
//   Future<void> loadLatestBalance() async {
//     try {
//       final snap = await FirebaseFirestore.instance
//           .collection(_collection)
//           .doc(_document)
//           .get();
//
//       final data = snap.data() ?? {};
//       // Accept int OR numeric string and store as int
//       final parsed = int.tryParse('${data['BANK'] ?? 0}') ?? 0;
//       lastBankAmount = parsed;
//       notifyListeners();
//     } catch (e) {
//       debugPrint('❌ loadLatestBalance: $e');
//     }
//   }
//
//   Future<bool> saveSingleBalance(int amount) async {
//     try {
//       lastBankAmount = amount;
//       await FirebaseFirestore.instance
//           .collection(_collection)
//           .doc(_document)
//           .set({'BANK': amount}, SetOptions(merge: true));
//       bankController.clear();
//       notifyListeners();
//       return true;
//     } catch (e) {
//       debugPrint('❌ saveSingleBalance: $e');
//       return false;
//     }
//   }
//
//   @override
//   void dispose() {
//     bankController.dispose();
//     super.dispose();
//   }
// }
//
// class RashikTransactionProvider extends ChangeNotifier {
//   // Controllers
//   final nameController = TextEditingController();
//   final placeController = TextEditingController();
//   final amountController = TextEditingController();
//   final phoneController = TextEditingController();
//
//   // Edit handling
//   String? editingId;
//   int limit = 25;
//
//   // Search
//   String _searchQuery = '';
//   void setSearchQuery(String v) {
//     final nv = v.toLowerCase();
//     if (_searchQuery != nv) {
//       _searchQuery = nv;
//       notifyListeners();
//     }
//   }
//
//   String get searchQuery => _searchQuery;
//
//   // COLLECTION: transaction
//   CollectionReference<Map<String, dynamic>> get _txCol =>
//       FirebaseFirestore.instance.collection('transaction');
//
//   /// Raw stream (active only, ordered by time, limited)
//   Stream<QuerySnapshot<Map<String, dynamic>>> get transactionStream => _txCol
//       .where('status', isEqualTo: 'active')
//       .orderBy('time', descending: true)
//       .limit(limit)
//       .snapshots();
//
//   /// Client-side filtered by search query (name, phoneNumber, amount, place)
//   Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
//       get filteredTransactionStream => transactionStream.map((snap) {
//             return snap.docs.where((d) {
//               final m = d.data();
//               final searchable =
//                   '${m['name'] ?? ''} ${m['phoneNumber'] ?? ''} ${m['amount'] ?? ''} ${m['place'] ?? ''}'
//                       .toLowerCase();
//               return searchable.contains(_searchQuery);
//             }).toList();
//           });
//
//   /// Live sum of all ACTIVE transactions (no stored TOTAL field)
//   Stream<int> get totalTransactionsAmountStream => FirebaseFirestore.instance
//           .collection('transaction')
//           .where('status', isEqualTo: 'active')
//           .snapshots()
//           .map((snap) {
//         var sum = 0;
//         for (final d in snap.docs) {
//           final v = d.data()['amount'];
//           sum += (v is int) ? v : int.tryParse(v?.toString() ?? '0') ?? 0;
//         }
//         return sum;
//       });
//
//   void loadMore() {
//     limit += limit;
//     notifyListeners();
//   }
//
//   Future<bool> submitForm(GlobalKey<FormState> formKey) async {
//     if (!formKey.currentState!.validate()) return false;
//
//     final name = nameController.text.trim();
//     final place = placeController.text.trim();
//     final phone = phoneController.text.trim();
//     final amount = int.tryParse(amountController.text.trim()) ?? 0;
//
//     final now = DateTime.now();
//     final id = now.millisecondsSinceEpoch.toString();
//
//     final data = <String, dynamic>{
//       'name': name,
//       'place': place,
//       'phoneNumber': phone,
//       'amount': amount,
//       'status': 'active',
//       'time': Timestamp.fromDate(now),
//     };
//
//     try {
//       if (editingId == null) {
//         await _txCol.doc(id).set(data);
//       } else {
//         data['lastEdited'] = Timestamp.fromDate(now);
//         await _txCol.doc(editingId!).update(data);
//         editingId = null;
//       }
//       clearForm();
//       return true;
//     } catch (e) {
//       debugPrint('❌ submitForm: $e');
//       return false;
//     }
//   }
//
//   void editTransaction(DocumentSnapshot<Map<String, dynamic>> doc) {
//     final m = doc.data() ?? {};
//     editingId = doc.id;
//     nameController.text = m['name'] ?? '';
//     placeController.text = m['place'] ?? '';
//     amountController.text = '${m['amount'] ?? ''}';
//     phoneController.text = m['phoneNumber'] ?? '';
//     notifyListeners();
//   }
//
//   Future<bool> deleteTransaction(String id) async {
//     try {
//       await _txCol.doc(id).update({'status': 'deleted'});
//       return true;
//     } catch (e) {
//       debugPrint('❌ deleteTransaction: $e');
//       return false;
//     }
//   }
//
//   void clearForm() {
//     nameController.clear();
//     placeController.clear();
//     amountController.clear();
//     phoneController.clear();
//     editingId = null;
//     notifyListeners();
//   }
//
//   /// Export all active transactions to CSV and trigger download / save.
//   Future<void> exportToCsv(BuildContext context) async {
//     try {
//       final snap = await _txCol
//           .where('status', isEqualTo: 'active')
//           .orderBy('time', descending: true)
//           .get();
//
//       final rows = <List<dynamic>>[
//         ['Name', 'Place', 'Phone', 'Amount', 'Time', 'Last Edited?']
//       ];
//
//       int? total = 0;
//       for (final d in snap.docs) {
//         final m = d.data() as Map<String, dynamic>;
//         final amount = (m['amount'] is int)
//             ? m['amount'] as int
//             : int.tryParse('${m['amount']}') ?? 0;
//
//         total = amount;
//
//         rows.add([
//           m['name'] ?? '',
//           m['place'] ?? '',
//           m['phoneNumber'] ?? '',
//           amount,
//           (m['time'] as Timestamp?)?.toDate().toIso8601String() ?? '',
//           (m['lastEdited'] as Timestamp?)?.toDate().toIso8601String() ?? '',
//         ]);
//       }
//
//       rows.add([]);
//       rows.add(['Total (transactions only)', total]);
//
//       final csv = const ListToCsvConverter().convert(rows);
//       final fileName =
//           'transactions_${DateTime.now().toIso8601String().replaceAll(':', '-')}.csv';
//
//       if (kIsWeb) {
//         final bytes = html.Blob([csv], 'text/csv');
//         final url = html.Url.createObjectUrlFromBlob(bytes);
//         final anchor = html.AnchorElement(href: url)
//           ..setAttribute('download', fileName)
//           ..click();
//         html.Url.revokeObjectUrl(url);
//       } else {
//         final dir = await pp.getTemporaryDirectory();
//         final path = '${dir.path}/$fileName';
//         final f = File(path);
//         await f.writeAsString(csv);
//         // ignore: use_build_context_synchronously
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('CSV saved: $path')),
//         );
//       }
//     } catch (e) {
//       debugPrint('❌ exportToCsv: $e');
//       // ignore: use_build_context_synchronously
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Export failed: $e')),
//       );
//     }
//   }
//
//   @override
//   void dispose() {
//     nameController.dispose();
//     placeController.dispose();
//     amountController.dispose();
//     phoneController.dispose();
//     super.dispose();
//   }
// }


import 'dart:async';
import 'dart:io' show File;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart' as pp;
import 'package:csv/csv.dart';
import 'package:universal_html/html.dart' as html;

class RashikBankBalanceProvider extends ChangeNotifier {
  final bankController = TextEditingController();
  final cashController = TextEditingController();

  static const String _collection = 'BALANCE';
  static const String _document = 'BALANCE';

  int? lastBankAmount;
  int? lastCashAmount;

  Future<void> loadLatestBalance() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection(_collection)
          .doc(_document)
          .get();

      final data = snap.data() ?? {};
      // Parse bank balance
      final bankParsed = int.tryParse('${data['BANK'] ?? 0}') ?? 0;
      lastBankAmount = bankParsed;

      // Parse cash balance
      final cashParsed = int.tryParse('${data['CASH'] ?? 0}') ?? 0;
      lastCashAmount = cashParsed;

      notifyListeners();
    } catch (e) {
      debugPrint('❌ loadLatestBalance: $e');
    }
  }

  Future<bool> saveBankBalance(int amount) async {
    try {
      lastBankAmount = amount;
      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(_document)
          .set({'BANK': amount}, SetOptions(merge: true));
      bankController.clear();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ saveBankBalance: $e');
      return false;
    }
  }

  Future<bool> saveCashBalance(int amount) async {
    try {
      lastCashAmount = amount;
      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(_document)
          .set({'CASH': amount}, SetOptions(merge: true));
      cashController.clear();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ saveCashBalance: $e');
      return false;
    }
  }

  // Calculate total balance (bank + cash)
  int get totalBalance => (lastBankAmount ?? 0) + (lastCashAmount ?? 0);

  @override
  void dispose() {
    bankController.dispose();
    cashController.dispose();
    super.dispose();
  }
}

class RashikTransactionProvider extends ChangeNotifier {
  // Controllers
  final nameController = TextEditingController();
  final placeController = TextEditingController();
  final amountController = TextEditingController();
  final phoneController = TextEditingController();

  // Transaction type
  String selectedType = 'GPay'; // Default to GPay
  final List<String> transactionTypes = ['GPay', 'Cash'];

  void setTransactionType(String type) {
    if (selectedType != type) {
      selectedType = type;
      notifyListeners();
    }
  }

  // Edit handling
  String? editingId;
  int limit = 25;

  // Search
  String _searchQuery = '';
  void setSearchQuery(String v) {
    final nv = v.toLowerCase();
    if (_searchQuery != nv) {
      _searchQuery = nv;
      notifyListeners();
    }
  }

  String get searchQuery => _searchQuery;

  // COLLECTION: transaction
  CollectionReference<Map<String, dynamic>> get _txCol =>
      FirebaseFirestore.instance.collection('transaction');

  /// Raw stream (active only, ordered by time, limited)
  Stream<QuerySnapshot<Map<String, dynamic>>> get transactionStream => _txCol
      .where('status', isEqualTo: 'active')
      .orderBy('time', descending: true)
      .limit(limit)
      .snapshots();

  /// Client-side filtered by search query (name, phoneNumber, amount, place, type)
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  get filteredTransactionStream => transactionStream.map((snap) {
    return snap.docs.where((d) {
      final m = d.data();
      final searchable =
      '${m['name'] ?? ''} ${m['phoneNumber'] ?? ''} ${m['amount'] ?? ''} ${m['place'] ?? ''} ${m['type'] ?? ''}'
          .toLowerCase();
      return searchable.contains(_searchQuery);
    }).toList();
  });

  void loadMore() {
    limit += limit;
    notifyListeners();
  }

  Future<bool> submitForm(GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return false;

    final name = nameController.text.trim();
    final place = placeController.text.trim();
    final phone = phoneController.text.trim();
    final amount = int.tryParse(amountController.text.trim()) ?? 0;

    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();

    final data = <String, dynamic>{
      'name': name,
      'place': place,
      'phoneNumber': phone,
      'amount': amount,
      'type': selectedType, // Add transaction type
      'status': 'active',
      'time': Timestamp.fromDate(now),
    };

    try {
      if (editingId == null) {
        await _txCol.doc(id).set(data);
      } else {
        data['lastEdited'] = Timestamp.fromDate(now);
        await _txCol.doc(editingId!).update(data);
        editingId = null;
      }
      clearForm();
      return true;
    } catch (e) {
      debugPrint('❌ submitForm: $e');
      return false;
    }
  }

  void editTransaction(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    editingId = doc.id;
    nameController.text = m['name'] ?? '';
    placeController.text = m['place'] ?? '';
    amountController.text = '${m['amount'] ?? ''}';
    phoneController.text = m['phoneNumber'] ?? '';
    selectedType = m['type'] ?? 'GPay'; // Load transaction type
    notifyListeners();
  }

  Future<bool> deleteTransaction(String id) async {
    try {
      await _txCol.doc(id).update({'status': 'deleted'});
      return true;
    } catch (e) {
      debugPrint('❌ deleteTransaction: $e');
      return false;
    }
  }

  void clearForm() {
    nameController.clear();
    placeController.clear();
    amountController.clear();
    phoneController.clear();
    // selectedType = 'GPay'; // Reset to default
    editingId = null;
    notifyListeners();
  }

  /// Export all active transactions to CSV and trigger download / save.
  Future<void> exportToCsv(BuildContext context) async {
    try {
      final snap = await _txCol
          .where('status', isEqualTo: 'active')
          .orderBy('time', descending: true)
          .get();

      final rows = <List<dynamic>>[
        ['Name', 'Place', 'Phone', 'Amount', 'Type', 'Time', 'Last Edited']
      ];

      for (final d in snap.docs) {
        final m = d.data();
        final amount = (m['amount'] is int)
            ? m['amount'] as int
            : int.tryParse('${m['amount']}') ?? 0;

        final timeDate = (m['time'] as Timestamp?)?.toDate();
        final editedDate = (m['lastEdited'] as Timestamp?)?.toDate();

        rows.add([
          m['name'] ?? '',
          m['place'] ?? '',
          m['phoneNumber'] ?? '',
          amount,
          m['type'] ?? 'GPay', // Include transaction type
          timeDate != null ? _formatDateTimeForExcel(timeDate) : '',
          editedDate != null ? _formatDateTimeForExcel(editedDate) : '',
        ]);
      }

      final csv = const ListToCsvConverter().convert(rows);
      final fileName =
          'transactions_${DateTime.now().toIso8601String().replaceAll(':', '-')}.csv';

      if (kIsWeb) {
        final bytes = html.Blob([csv], 'text/csv');
        final url = html.Url.createObjectUrlFromBlob(bytes);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final dir = await pp.getTemporaryDirectory();
        final path = '${dir.path}/$fileName';
        final f = File(path);
        await f.writeAsString(csv);
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV saved: $path')),
        );
      }
    } catch (e) {
      debugPrint('❌ exportToCsv: $e');
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  // Helper method for formatting DateTime in Excel export
  static String _formatDateTimeForExcel(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return "'${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period";
  }

  @override
  void dispose() {
    nameController.dispose();
    placeController.dispose();
    amountController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}