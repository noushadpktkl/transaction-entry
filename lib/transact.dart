import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:media_scanner/media_scanner.dart';
import 'package:file_saver/file_saver.dart';
import 'package:provider/provider.dart';
import 'package:shiju_charity_app/recipt_page.dart';
import 'package:shiju_charity_app/transaction_provider.dart';
import 'package:universal_html/html.dart' as html;

class TransactionScreen2 extends StatelessWidget {
  TransactionScreen2({super.key});

  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _formatDateTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return "${dateTime.day}/${dateTime.month}/${dateTime.year} $hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final bankProvider = Provider.of<BankBalanceProvider>(context);

    bankProvider.loadLatestBalance();

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            final layout = [
              _buildFormSection(context, transactionProvider, bankProvider),
              _buildTransactionHistorySection(context, transactionProvider),
            ];

            return isWide
                ? Row(
                    children: [
                      Expanded(flex: 4, child: layout[0]),
                      Expanded(flex: 6, child: layout[1]),
                    ],
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: layout,
                    ),
                  );
          },
        ),
      ),
    );
  }

  Widget _buildFormSection(
    BuildContext context,
    TransactionProvider provider,
    BankBalanceProvider bankProvider,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  "Upload Excel",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Spacer(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadExcel(context),
                    icon: const Icon(Icons.download),
                    label: const Text("Download Excel"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// TRANSACTION FORM
            const Text(
              "Add Transactions",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: provider.nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Enter name' : null,
                  ),
                  CheckboxListTile(
                    value: provider.isNoName,
                    onChanged: provider.toggleNoName,
                    title: const Text("അനുഭാവി"),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: provider.placeController,
                    decoration: const InputDecoration(
                      labelText: 'Place (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: provider.phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Phone Number (Optional)',
                      border: OutlineInputBorder(),
                      prefixText: '+91 ',
                      hintText: '10-digit mobile number',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: provider.amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty || int.tryParse(val) == null
                        ? 'Enter valid amount'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  const Text("Add to Bank"),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: CheckboxListTile(
                          value: provider.fedToggle,
                          onChanged: provider.toggleFED,
                          title: const Text("FEDERAL BANK"),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: CheckboxListTile(
                          value: provider.bobToggle,
                          onChanged: provider.toggleBOB,
                          title: const Text("BANK OF BARODA"),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => provider.submitForm(_formKey),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        provider.editingId == null
                            ? 'Add Transaction'
                            : 'Update Transaction',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(
              color: Colors.grey,
              thickness: 2,
              indent: 5,
              endIndent: 5,
            ),
            const SizedBox(height: 15),

            /// BANK BALANCE FORM
            Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Update Bank Balances",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (bankProvider.lastFederalAmount != null ||
                        bankProvider.lastBarodaAmount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (bankProvider.lastFederalAmount != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Federal Bank",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "₹${bankProvider.lastFederalAmount}",
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            if (bankProvider.lastBarodaAmount != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    "Bank of Baroda",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "₹${bankProvider.lastBarodaAmount}",
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),

                    /// Federal Bank Update
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: bankProvider.federalController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Federal Bank",
                              prefixText: "₹ ",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.save),
                            label: const Text("Save"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              final value = bankProvider.federalController.text
                                  .trim();
                              if (value.isNotEmpty) {
                                final amount = int.tryParse(value);
                                if (amount != null) {
                                  bankProvider.saveSingleBalance(
                                    'federal',
                                    amount,
                                  );
                                  bankProvider.federalController.clear();
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// Baroda Bank Update
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: bankProvider.barodaController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Bank of Baroda",
                              prefixText: "₹ ",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.save),
                            label: const Text("Save"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              final value = bankProvider.barodaController.text
                                  .trim();
                              if (value.isNotEmpty) {
                                final amount = int.tryParse(value);
                                if (amount != null) {
                                  bankProvider.saveSingleBalance(
                                    'baroda',
                                    amount,
                                  );
                                  bankProvider.barodaController.clear();
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildTransactionHistorySection(
       BuildContext context,
       TransactionProvider provider,
       ) {
     final isWide = MediaQuery.of(context).size.width > 700;

     Widget listViewWidget = StreamBuilder<QuerySnapshot>(
       stream: provider.transactionStream,
       builder: (context, snapshot) {
         if (snapshot.hasError) {
           return const Text("Error loading transactions");
         }
         if (!snapshot.hasData) {
           return const Center(child: CircularProgressIndicator());
         }

         final allDocs = snapshot.data!.docs;
         final filteredDocs = allDocs.where((doc) {
           final data = doc.data() as Map<String, dynamic>;
           final query = provider.searchQuery.trim().toLowerCase();

           if (query.isEmpty) return true;

           final name = data['name']?.toString().toLowerCase() ?? '';
           final phone = data['phone']?.toString().toLowerCase() ?? '';
           final amount = data['amount']?.toString().toLowerCase() ?? '';
           final place = data['place']?.toString().toLowerCase() ?? '';


           return name.contains(query) ||
               phone.contains(query) ||
               amount.contains(query) ||
               place.contains(query);
         }).toList();

         if (filteredDocs.isEmpty) {
           return const Center(child: Text("No transactions found."));
         }

         return ListView.builder(
           itemCount: filteredDocs.length,
           shrinkWrap: true, // allow in unbounded height
           physics: isWide
               ? const AlwaysScrollableScrollPhysics()
               : const NeverScrollableScrollPhysics(),
           itemBuilder: (context, index) {
             final doc = filteredDocs[index];
             final data = doc.data() as Map<String, dynamic>;

             final Timestamp? timeTimestamp = data['time'];
             final Timestamp? lastEditedTimestamp = data['lastEdited'];
             final DateTime? timeDate = timeTimestamp?.toDate();
             final DateTime? lastEditedDate = lastEditedTimestamp?.toDate();
             String noNameStatus = data['noName']?.toString().toLowerCase() ?? '';
             String donorName = noNameStatus == 'yes'?'അനുഭാവി':data['name'];
             bool isBankPayment = data['addedToBank'] == 'yes';
             final amount =
                 int.tryParse(data['amount']?.toString() ?? '0') ?? 0;
             return Card(
               margin: const EdgeInsets.only(bottom: 8),
               child: ListTile(
                 title: Text(
                   "$donorName - ₹${data['amount']}",
                   style: const TextStyle(fontWeight: FontWeight.bold),
                 ),
                 subtitle: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     if ((data['place'] ?? '').toString().isNotEmpty)
                       Text("Place: ${data['place']}"),
                     if (timeDate != null)
                       Text("Time: ${_formatDateTime(timeDate)}"),
                     if (lastEditedDate != null)
                       Text(
                         "Edited: ${_formatDateTime(lastEditedDate)}",
                         style: const TextStyle(color: Colors.orange),
                       ),
                     if (isBankPayment)
                       Text(
                         "Bank Payment",
                         style: const TextStyle(color: Colors.orange),
                       ),
                   ],
                 ),
                 trailing: Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     IconButton(
                       icon: const Icon(Icons.receipt_long, color: Colors.green),
                       onPressed: () {


                         Navigator.of(context).push(
                           MaterialPageRoute(
                             builder: (_) => ReceiptOverlay(
                               name: donorName,
                               amount: amount,
                             ),
                           ),
                         );
                       },
                     ),
                     IconButton(
                       icon: const Icon(Icons.edit, color: Colors.blue),
                       onPressed: () => provider.editTransaction(doc),
                     ),
                     IconButton(
                       icon: const Icon(Icons.delete, color: Colors.red),
                       onPressed: () => _confirmDelete(context, doc.id,amount, isBankPayment, provider),
                     ),
                   ],
                 ),
               ),
             );
           },
         );
       },
     );

     return Padding(
       padding: const EdgeInsets.all(12.0),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               const Text(
                 'Transaction History',
                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
               ),
               StreamBuilder<int>(
                 stream: provider.totalCombinedAmountStream,
                 builder: (context, snapshot) {
                   if (!snapshot.hasData) {
                     return const SizedBox();
                   }
                   return AnimatedSwitcher(
                     duration: const Duration(milliseconds: 500),
                     transitionBuilder: (child, animation) {
                       return FadeTransition(opacity: animation, child: child);
                     },
                     child: Text(
                       'Total: ₹${_formatAmount(snapshot.data!)}',
                       key: ValueKey<int>(snapshot.data!),
                       style: const TextStyle(
                         fontWeight: FontWeight.bold,
                         fontSize: 16,
                       ),
                     ),
                   );
                 },
               ),
             ],
           ),
           const SizedBox(height: 10),
           TextField(
             controller: _searchController,
             decoration: const InputDecoration(
               labelText: 'Search by name, phone, amount or place',
               prefixIcon: Icon(Icons.search),
               border: OutlineInputBorder(),
             ),
             onChanged: provider.setSearchQuery,
           ),
           const SizedBox(height: 10),
           isWide
               ? Expanded(child: listViewWidget) // safe in Row with bounded height
               : listViewWidget, // no Expanded in unbounded SingleChildScrollView
         ],
       ),
     );
   }
void _confirmDelete(
      BuildContext context,
      String id,
      int amount,
      bool isBankPayment,
      TransactionProvider provider,
      ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Transaction"),
        content: const Text(
          "Are you sure you want to delete this transaction?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTransaction(id,amount,isBankPayment);
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatAmount(int amount) {
    String amountStr = amount.toString();
    if (amountStr.length <= 3) return amountStr;
    String lastThree = amountStr.substring(amountStr.length - 3);
    String rest = amountStr.substring(0, amountStr.length - 3);
    rest = rest.replaceAllMapped(
      RegExp(r'\B(?=(\d{2})+(?!\d))'),
      (match) => ',${match.group(0)}',
    );
    return '$rest,$lastThree';
  }

  Future<void> _downloadExcel(BuildContext context) async {
    try {
      // 🔐 Request permissions for Android only
      if (!kIsWeb && Platform.isAndroid) {
        print("🔄 Requesting storage permissions...");

        final manageStorageStatus = await Permission.manageExternalStorage
            .request();
        final legacyStorageStatus = await Permission.storage.request();

        if (!manageStorageStatus.isGranted && !legacyStorageStatus.isGranted) {
          print("❌ Storage permission denied.");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission is required')),
          );
          return;
        }
      }

      print("📥 Fetching Firestore data...");
      final querySnapshot = await FirebaseFirestore.instance
          .collection('transactions')
          .get();
      final docs = querySnapshot.docs;

      print("📊 Total transactions: ${docs.length}");
      if (docs.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No transactions found')));
        return;
      }

      print("📄 Creating Excel...");
      final excel = Excel.createExcel();
      final Sheet sheet = excel['Transaction History'];

      // Add header row
      sheet.appendRow([
        TextCellValue('Name'),
        TextCellValue('Phone'),
        TextCellValue('Place'),
        TextCellValue('Amount'),
        TextCellValue('Added To Bank'),
        TextCellValue('Bank Name'),
        TextCellValue('Time'),
      ]);
      print("🧾 Header added");

      for (final doc in docs) {
        final data = doc.data();

        final name = data['name']?.toString() ?? '';
        final phone = data['phone']?.toString() ?? '';
        final place = data['place']?.toString() ?? '';
        final amount = data['amount']?.toString() ?? '';
        final addedToBank = data['addedToBank']?.toString() ?? '';
        final bankName = data['bankName']?.toString() ?? '';
        final time = (data['time'] is Timestamp)
            ? (data['time'] as Timestamp).toDate().toString()
            : data['time']?.toString() ?? '';

        print("🟢 Transaction: $name - $amount");

        sheet.appendRow([
          TextCellValue(name),
          TextCellValue(phone),
          TextCellValue(place),
          TextCellValue(amount),
          TextCellValue(addedToBank),
          TextCellValue(bankName),
          TextCellValue(time),
        ]);
      }

      final bytes = excel.encode();
      if (bytes == null) throw Exception("❌ Excel encoding failed");

      final filename = 'Transaction_History.xlsx';

      if (kIsWeb) {
        // 🌐 Download for web
        final blob = html.Blob([
          Uint8List.fromList(bytes),
        ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', filename)
          ..click();
        html.Url.revokeObjectUrl(url);

        print("✅ Excel downloaded in browser");
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Excel downloaded (Web)')));
      } else {
        // 📱 Save file on Android/iOS
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists())
          await downloadsDir.create(recursive: true);
        final file = File('${downloadsDir.path}/$filename');
        await file.writeAsBytes(bytes, flush: true);

        print('✅ Excel saved at: ${file.path}');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Excel saved at: ${file.path}')));
      }
    } catch (e, st) {
      print('❌ Error downloading Excel: $e');
      print(st);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }
}
