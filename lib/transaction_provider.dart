import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BankBalanceProvider extends ChangeNotifier {
  final federalController = TextEditingController();
  final barodaController = TextEditingController();

  int? lastFederalAmount;
  int? lastBarodaAmount;

  final String collectionName = 'BANK BALANCE';
  final String documentName = 'BANK BALANCE';

  Future<void> loadLatestBalance() async {
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(documentName)
          .get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data()!;
        lastFederalAmount =
            int.tryParse(data['FEDERAL']?.toString() ?? '0') ?? 0;
        lastBarodaAmount = int.tryParse(data['BOB']?.toString() ?? '0') ?? 0;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ Error loading balances: $e');
    }
  }

  Future<void> saveSingleBalance(String bank, int amount) async {
    try {
      if (bank == 'federal') {
        lastFederalAmount = amount;
      } else {
        lastBarodaAmount = amount;
      }

      final updatedData = {
        'FEDERAL': lastFederalAmount.toString(),
        'BOB': lastBarodaAmount.toString(),
      };

      await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(documentName)
          .set(updatedData);

      if (bank == 'federal') {
        federalController.clear();
      } else {
        barodaController.clear();
      }

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error saving $bank balance: $e');
    }
  }

  @override
  void dispose() {
    federalController.dispose();
    barodaController.dispose();
    super.dispose();
  }
}

class TransactionProvider extends ChangeNotifier {
  final nameController = TextEditingController();
  final placeController = TextEditingController();
  final amountController = TextEditingController();
  final phoneController = TextEditingController();

  bool addedToBank = false;
  String? editingId;
  int limit = 25;

  int _totalCombinedAmount = 0;

  int get totalCombinedAmount => _totalCombinedAmount;

  /// Initial call (optional if you use stream)
  Future<void> loadTotalCombinedAmount() async {
    _totalCombinedAmount = await getTotalCombinedAmount();
    notifyListeners();
  }

  /// 🔄 Real-time total combined amount stream
  Stream<int> get totalCombinedAmountStream async* {
    final bankStream = FirebaseFirestore.instance
        .collection('BANK BALANCE')
        .doc('BANK BALANCE')
        .snapshots();

    await for (final bankDoc in bankStream) {
      final data = bankDoc.data() ?? {};
      final federal = int.tryParse(data['FEDERAL']?.toString() ?? '0') ?? 0;
      final baroda = int.tryParse(data['BOB']?.toString() ?? '0') ?? 0;

      // Fetch pending transactions
      final txnSnap = await FirebaseFirestore.instance
          .collection('transaction')
          .where('addedToBank', isEqualTo: 'no')
          .where('status', isEqualTo: 'active')
          .get();

      int pending = txnSnap.docs.fold(0, (sum, doc) {
        final amt = int.tryParse(doc['amount']?.toString() ?? '0') ?? 0;
        return sum + amt;
      });

      yield federal + baroda + pending;
    }
  }

  /// Stream for transactions
  Stream<QuerySnapshot> get transactionStream => FirebaseFirestore.instance
      .collection('transaction')
      .where('status', isEqualTo: 'active')
      .orderBy('time', descending: true)
      .limit(limit)
      .snapshots();

  void loadMore() {
    limit += limit;
    notifyListeners();
  }

  void toggleAddedToBank(bool? value) {
    addedToBank = value ?? false;
    notifyListeners();
  }

  Future<void> submitForm(GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;

    final name = nameController.text.trim();
    final place = placeController.text.trim();
    final amount = int.tryParse(amountController.text.trim()) ?? 0;
    final phoneNumber = phoneController.text.trim();
    final now = DateTime.now();
    final docId = now.millisecondsSinceEpoch.toString();

    final data = {
      'name': name,
      'place': place,
      'amount': amount,
      'phoneNumber': phoneNumber,
      'addedToBank': addedToBank ? 'yes' : 'no',
      'status': 'active',
      'time': Timestamp.fromDate(now),
    };

    final ref = FirebaseFirestore.instance.collection('transaction');

    try {
      if (editingId == null) {
        await ref.doc(docId).set(data);
      } else {
        data['lastEdited'] = Timestamp.fromDate(now);
        await ref.doc(editingId!).update(data);
        editingId = null;
      }

      clearForm();
      loadTotalCombinedAmount(); // Optional refresh
    } catch (e) {
      debugPrint("❌ Error saving transaction: $e");
    }
  }

  void editTransaction(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    editingId = doc.id;
    nameController.text = data['name'] ?? '';
    placeController.text = data['place'] ?? '';
    amountController.text = data['amount']?.toString() ?? '';
    phoneController.text = data['phoneNumber'] ?? '';
    addedToBank = (data['addedToBank'] == 'yes');
    notifyListeners();
  }

  void clearForm() {
    nameController.clear();
    placeController.clear();
    amountController.clear();
    phoneController.clear();
    addedToBank = false;
    editingId = null;
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await FirebaseFirestore.instance.collection('transaction').doc(id).update(
        {'status': 'deleted'},
      );
      loadTotalCombinedAmount(); // Optional refresh
    } catch (e) {
      debugPrint("❌ Error deleting transaction: $e");
    }
  }

  Future<void> checkCollectionData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('transaction')
          .get();
      final activeSnapshot = await FirebaseFirestore.instance
          .collection('transaction')
          .where('status', isEqualTo: 'active')
          .get();

      debugPrint("📊 Total documents: ${snapshot.docs.length}");
      debugPrint("📊 Active documents: ${activeSnapshot.docs.length}");
    } catch (e) {
      debugPrint("❌ Error checking collection: $e");
    }
  }

  /// Manual calculation (used in loadTotalCombinedAmount)
  Future<int> getTotalCombinedAmount() async {
    try {
      final bankDoc = await FirebaseFirestore.instance
          .collection('BANK BALANCE')
          .doc('BANK BALANCE')
          .get();

      int federal = 0;
      int baroda = 0;

      if (bankDoc.exists) {
        final data = bankDoc.data()!;
        federal = int.tryParse(data['FEDERAL']?.toString() ?? '0') ?? 0;
        baroda = int.tryParse(data['BOB']?.toString() ?? '0') ?? 0;
      }

      final txnSnapshot = await FirebaseFirestore.instance
          .collection('transaction')
          .where('addedToBank', isEqualTo: 'no')
          .where('status', isEqualTo: 'active')
          .get();

      int pendingTxnTotal = 0;
      for (var doc in txnSnapshot.docs) {
        final data = doc.data();
        final amount = int.tryParse(data['amount']?.toString() ?? '0') ?? 0;
        pendingTxnTotal += amount;
      }

      final total = federal + baroda + pendingTxnTotal;
      debugPrint(
        "✅ Total = Federal($federal) + Baroda($baroda) + Pending($pendingTxnTotal) = $total",
      );
      return total;
    } catch (e) {
      debugPrint("❌ Error calculating total combined amount: $e");
      return 0;
    }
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
