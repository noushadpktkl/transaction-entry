import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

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

  Future<bool> saveSingleBalance(String bank, int amount) async {
    try {
      if (bank == 'federal') {
        lastFederalAmount = amount;
      } else if (bank == 'baroda') {
        lastBarodaAmount = amount;
      } else {
        return false;
      }

      final updatedData = {
        'FEDERAL': lastFederalAmount?.toString() ?? '0',
        'BOB': lastBarodaAmount?.toString() ?? '0',
      };

      await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(documentName)
          .set(updatedData,SetOptions(merge: true));

      if (bank == 'federal') {
        federalController.clear();
      } else {
        barodaController.clear();
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('❌ Error saving $bank balance: $e');
      return false;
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
  bool fedToggle = false;
  bool isNoName = false;
  bool bobToggle = false;
  String? editingId;
  int limit = 25;

  String latestName = '';
  int latestAmount = 0;

  String _searchQuery = '';
  String? _selectedBankName;

  void updateLatestReceipt(String name, int amount) {
    latestName = name;
    latestAmount = amount;
    notifyListeners();
  }

  // void setSearchQuery(String val) {
  //   _searchQuery = val.toLowerCase();
  //   notifyListeners();
  // }

  void setSearchQuery(String val) {
    final newVal = val.toLowerCase();
    if (_searchQuery != newVal) {
      _searchQuery = newVal;
      notifyListeners();
    }
  }

  String get searchQuery => _searchQuery;

  void setAddedToBank(bool val) {
    addedToBank = val;
    notifyListeners();
  }

  void toggleFED(bool? value) {
    fedToggle = value ?? false;
    bobToggle = false;
    notifyListeners();
  }

  void toggleNoName(bool? value) {
    isNoName = value ?? false;
    notifyListeners();
  }

  void toggleBOB(bool? value) {
    bobToggle = value ?? false;
    fedToggle = false;
    notifyListeners();
  }

  void setBankName(String? name) {
    _selectedBankName = name;
    notifyListeners();
  }

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  get filteredTransactionStream {
    return FirebaseFirestore.instance
        .collection('transaction')
        .where('status', isEqualTo: 'active')
        .orderBy('time', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.where((doc) {
            final data = doc.data();
            final searchable =
                '${data['name'] ?? ''} ${data['phoneNumber'] ?? ''} ${data['amount'] ?? ''} ${data['place'] ?? ''}'
                    .toLowerCase();
            return searchable.contains(_searchQuery);
          }).toList();
        });
  }

  // ✅ FIXED: Now uses real-time streams for both bank balance and transactions
  // Stream<int> get totalCombinedAmountStream {
  //   // Create streams for bank balance and pending transactions
  //   final bankStream = FirebaseFirestore.instance
  //       .collection('BANK BALANCE')
  //       .doc('BANK BALANCE')
  //       .snapshots();
  //
  //   final transactionStream = FirebaseFirestore.instance
  //       .collection('transaction')
  //       .where('status', isEqualTo: 'active')
  //       .where('addedToBank', isEqualTo: 'no')
  //       .snapshots();
  //
  //   // Combine both streams to get real-time updates
  //   return Rx.combineLatest2<DocumentSnapshot, QuerySnapshot, int>(
  //     bankStream,
  //     transactionStream,
  //         (bankDoc, txnSnapshot) {
  //       // Calculate bank balances
  //       final bankData = bankDoc.data() as Map<String, dynamic>? ?? {};
  //       final federal = int.tryParse(bankData['FEDERAL']?.toString() ?? '0') ?? 0;
  //       final baroda = int.tryParse(bankData['BOB']?.toString() ?? '0') ?? 0;
  //
  //       // Calculate pending transactions
  //       int pending = txnSnapshot.docs.fold(0, (sum, doc) {
  //         final data = doc.data() as Map<String, dynamic>;
  //         final amount = int.tryParse(data['amount']?.toString() ?? '0') ?? 0;
  //         return sum + amount;
  //       });
  //
  //       return federal + baroda + pending;
  //     },
  //   );
  // }
  // Stream<int> get totalCombinedAmountStream async* {
  //   final bankStream = FirebaseFirestore.instance
  //       .collection('BANK BALANCE')
  //       .doc('BANK BALANCE')
  //       .snapshots();
  //
  //   await for (final bankDoc in bankStream) {
  //     final bankData = bankDoc.data() ?? {};
  //     final federal = int.tryParse(bankData['FEDERAL']?.toString() ?? '0') ?? 0;
  //     final baroda = int.tryParse(bankData['BOB']?.toString() ?? '0') ?? 0;
  //
  //     final txnSnap = await FirebaseFirestore.instance
  //         .collection('transaction')
  //         .where('status', isEqualTo: 'active')
  //         .where('addedToBank', isEqualTo: 'no')
  //         .get();
  //
  //     int pending = txnSnap.docs.fold(0, (sum, doc) {
  //       final data = doc.data();
  //       final amount = int.tryParse(data['amount']?.toString() ?? '0') ?? 0;
  //       return  sum + amount ;
  //     });
  //
  //     yield federal + baroda + pending;
  //   }
  // }

  Stream<int> get totalCombinedAmountStream {
    final bankStream = FirebaseFirestore.instance
        .collection('BANK BALANCE')
        .doc('BANK BALANCE')
        .snapshots();

    return bankStream.map((bankDoc) {
      final bankData = bankDoc.data() ?? {};

      final federal = int.tryParse(bankData['FEDERAL']?.toString() ?? '0') ?? 0;
      final baroda = int.tryParse(bankData['BOB']?.toString() ?? '0') ?? 0;
      final total = int.tryParse(bankData['TOTAL']?.toString() ?? '0') ?? 0;

      return federal + baroda + total;
    });
  }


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

  Future<bool> submitForm(GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return false;

    final name = nameController.text.trim();
    final place = placeController.text.trim();
    final amount = int.tryParse(amountController.text.trim()) ?? 0;
    final phoneNumber = phoneController.text.trim();
    final now = DateTime.now();
    final docId = now.millisecondsSinceEpoch.toString();
    bool isAddedToBank = fedToggle || bobToggle;
    String bankName = fedToggle ? "FEDERAL BANK" : "BANK OF BARODA";

    final data = {
      'name': name,
      'noName': isNoName ? 'yes' : 'no',
      'place': place,
      'amount': amount,
      'phoneNumber': phoneNumber,
      'addedToBank': isAddedToBank ? 'yes' : 'no',
      'bankName': isAddedToBank ? bankName : "",
      'status': 'active',
      'time': Timestamp.fromDate(now),
    };

    final ref = FirebaseFirestore.instance.collection('transaction');
    final totalRef = FirebaseFirestore.instance.collection('BANK BALANCE');

    try {
      if (editingId == null) {
        await ref.doc(docId).set(data);
        if(!isAddedToBank) {
          await totalRef.doc('BANK BALANCE')
            .set({"TOTAL":FieldValue.increment(amount)},SetOptions(merge: true));
        }
      } else {
        int addableAmount = amount - previousAmount;

        data['lastEdited'] = Timestamp.fromDate(now);
        await ref.doc(editingId!).update(data);
        if(!isAddedPreviously){
          if(!isAddedToBank) {
            await totalRef.doc('BANK BALANCE')
                .set({"TOTAL":FieldValue.increment(addableAmount)},SetOptions(merge: true));
          }else{
            await totalRef.doc('BANK BALANCE')
                .set({"TOTAL":FieldValue.increment(-previousAmount)},SetOptions(merge: true));
          }
        }else{
          if(!isAddedToBank) {
            await totalRef.doc('BANK BALANCE')
                .set({"TOTAL":FieldValue.increment(amount)},SetOptions(merge: true));
          }
        }
        editingId = null;
      }

      // updateLatestReceipt(name, amount);
      clearForm();
      return true;
    } catch (e) {
      debugPrint("❌ Error saving transaction: $e");
      return false;
    }
  }

  int previousAmount = 0;
  bool isAddedPreviously = false;

  void editTransaction(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    bool isAddedToBank = (data['addedToBank'] == 'yes');
    isAddedPreviously = isAddedToBank;
    String bankName = data['bankName'] ;
    String noNameStatus = data['noName'] ?? '';
    if (isAddedToBank) {
      fedToggle = bankName == "FEDERAL BANK";
      bobToggle = bankName == "BANK OF BARODA";
    } else {
      bobToggle = false;
      fedToggle = false;
    }
    editingId = doc.id;
    isNoName = noNameStatus == 'yes';
    nameController.text = data['name'] ?? '';
    placeController.text = data['place'] ?? '';
    amountController.text = data['amount']?.toString() ?? '';
    phoneController.text = data['phoneNumber'] ?? '';
    previousAmount = int.tryParse(amountController.text) ?? 0;

    // addedToBank = (data['addedToBank'] == 'yes');
    // _selectedBankName = data['bankName'];
    notifyListeners();
  }

  void clearForm() {
    nameController.clear();
    placeController.clear();
    amountController.clear();
    phoneController.clear();
    addedToBank = false;
    bobToggle = false;
    fedToggle = false;
    isNoName = false;
    isAddedPreviously = false;
    previousAmount = 0;
    _selectedBankName = null;
    editingId = null;
    notifyListeners();
  }



  Future<bool> deleteTransaction(String id, int amount, bool isBankPayment) async {
    try {
      final ref = FirebaseFirestore.instance.collection('transaction');
      final totalRef = FirebaseFirestore.instance.collection('BANK BALANCE');
      await ref.doc(id).update(
        {'status': 'deleted'},
      );
      if(!isBankPayment) {
        await totalRef.doc('BANK BALANCE')
          .set({"TOTAL":FieldValue.increment(-amount)},SetOptions(merge: true));
      }
      return true;
    } catch (e) {
      debugPrint("❌ Error deleting transaction: $e");
      return false;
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

  @override
  void dispose() {
    nameController.dispose();
    placeController.dispose();
    amountController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
