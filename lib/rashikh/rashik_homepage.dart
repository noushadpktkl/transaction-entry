// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
//
// import 'rashik_transactionprovider.dart';
//
// class RashikHomePage extends StatefulWidget {
//   const RashikHomePage({super.key});
//
//   @override
//   State<RashikHomePage> createState() => _RashikHomePageState();
// }
//
// class _RashikHomePageState extends State<RashikHomePage> {
//   static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final _searchController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<RashikBankBalanceProvider>().loadLatestBalance();
//     });
//   }
//
//   String _formatDateTime(DateTime dt) =>
//       '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
//
//   @override
//   Widget build(BuildContext context) {
//     final tx = context.watch<RashikTransactionProvider>();
//     final bank = context.watch<RashikBankBalanceProvider>();
//
//     return Scaffold(
//       body: GestureDetector(
//         onTap: () => FocusScope.of(context).unfocus(),
//         child: LayoutBuilder(
//           builder: (context, c) {
//             final isWide = c.maxWidth > 700;
//             final left = _buildFormSection(context, tx, bank);
//             final right = _buildTransactionHistorySection(context, tx, bank);
//
//             return isWide
//                 ? Row(
//                     children: [
//                       Expanded(flex: 4, child: left),
//                       Expanded(flex: 6, child: right),
//                     ],
//                   )
//                 : SingleChildScrollView(
//                     padding: EdgeInsets.only(
//                       bottom: MediaQuery.of(context).viewInsets.bottom,
//                     ),
//                     child: Column(children: [left, right]),
//                   );
//           },
//         ),
//       ),
//     );
//   }
//
//   // ---------- LEFT: FORM + BANK ----------
//   Widget _buildFormSection(
//     BuildContext context,
//     RashikTransactionProvider provider,
//     RashikBankBalanceProvider bankProvider,
//   ) {
//     return Padding(
//       padding: const EdgeInsets.all(12),
//       child: Column(
//         children: [
//           Card(
//             elevation: 3,
//             margin: const EdgeInsets.only(bottom: 20),
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Add transactions',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextFormField(
//                       controller: provider.nameController,
//                       decoration: const InputDecoration(
//                         labelText: 'Name',
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (v) =>
//                           (v == null || v.trim().isEmpty) ? 'Enter name' : null,
//                     ),
//                     const SizedBox(height: 10),
//                     TextFormField(
//                       controller: provider.placeController,
//                       decoration: const InputDecoration(
//                         labelText: 'Place (Optional)',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextFormField(
//                       controller: provider.phoneController,
//                       keyboardType: TextInputType.phone,
//                       inputFormatters: [
//                         FilteringTextInputFormatter.digitsOnly,
//                         LengthLimitingTextInputFormatter(10),
//                       ],
//                       decoration: const InputDecoration(
//                         labelText: 'Phone Number (Optional)',
//                         prefixText: '+91 ',
//                         border: OutlineInputBorder(),
//                         hintText: '10-digit mobile number',
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     TextFormField(
//                       controller: provider.amountController,
//                       keyboardType: TextInputType.number,
//                       decoration: const InputDecoration(
//                         labelText: 'Amount',
//                         prefixText: '₹ ',
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (v) {
//                         if (v == null || v.isEmpty) {
//                           return 'Enter amount';
//                         }
//                         final amount = int.tryParse(v);
//                         if (amount == null) {
//                           return 'Enter valid amount';
//                         }
//                         if (amount <= 0) {
//                           return 'Amount must be greater than 0';
//                         }
//                         return null;
//                       },
//                     ),
//
//                     const SizedBox(height: 20),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: () async {
//                           final ok = await provider.submitForm(_formKey);
//                           if (!mounted) return;
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 ok
//                                     ? 'Transaction saved'
//                                     : 'Failed to save transaction',
//                               ),
//                             ),
//                           );
//                         },
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           backgroundColor: Colors.green,
//                           foregroundColor: Colors.white,
//                         ),
//                         child: Text(
//                           provider.editingId == null
//                               ? 'Add Transaction'
//                               : 'Update Transaction',
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           const Divider(color: Colors.grey, thickness: 2),
//           Card(
//             elevation: 3,
//             margin: const EdgeInsets.only(top: 20),
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Update Bank Balance',
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 10),
//                   if (bankProvider.lastBankAmount != null)
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade100,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.grey.shade300),
//                       ),
//                       child: Column(
//                         children: [
//                           const Text(
//                             'Current Bank Balance',
//                             style: TextStyle(fontWeight: FontWeight.bold),
//                           ),
//                           Text(
//                             '₹${bankProvider.lastBankAmount}',
//                             style: const TextStyle(
//                               color: Colors.green,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextFormField(
//                           controller: bankProvider.bankController,
//                           keyboardType: TextInputType.number,
//                           decoration: const InputDecoration(
//                             labelText: 'Bank Balance',
//                             prefixText: '₹ ',
//                             border: OutlineInputBorder(),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       ElevatedButton(
//                         onPressed: () async {
//                           final v = bankProvider.bankController.text.trim();
//                           final a = int.tryParse(v);
//                           if (a == null) return;
//                           final ok = await bankProvider.saveSingleBalance(a);
//                           if (!mounted) return;
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 ok
//                                     ? 'Bank balance updated'
//                                     : 'Failed to update',
//                               ),
//                             ),
//                           );
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                           foregroundColor: Colors.white,
//                         ),
//                         child: const Text('Save'),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ---------- RIGHT: HISTORY ----------
//   Widget _buildTransactionHistorySection(
//     BuildContext context,
//     RashikTransactionProvider provider,
//     RashikBankBalanceProvider bankProvider,
//   ) {
//     final isWide = MediaQuery.of(context).size.width > 700;
//
//     return Padding(
//       padding: const EdgeInsets.all(12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Transaction History',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               Row(
//                 children: [
//                   // Download CSV
//                   IconButton(
//                     tooltip: 'Download Excel (CSV)',
//                     onPressed: () => provider.exportToCsv(context),
//                     icon: const Icon(Icons.download),
//                   ),
//                   // Total = bank + live tx sum
//                   StreamBuilder<int>(
//                     stream: provider.totalTransactionsAmountStream,
//                     builder: (context, s) {
//                       final txTotal = s.data ?? 0;
//                       final bank = bankProvider.lastBankAmount ?? 0;
//                       final total = bank + txTotal;
//                       return AnimatedSwitcher(
//                         duration: const Duration(milliseconds: 300),
//                         child: Text(
//                           'Total: ₹${_formatAmount(total)}',
//                           key: ValueKey<int>(total),
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           TextField(
//             controller: _searchController,
//             decoration: const InputDecoration(
//               labelText: 'Search by name, phone, amount or place',
//               prefixIcon: Icon(Icons.search),
//               border: OutlineInputBorder(),
//             ),
//             onChanged: provider.setSearchQuery,
//           ),
//           const SizedBox(height: 10),
//           Expanded(
//             child:
//                 StreamBuilder<
//                   List<QueryDocumentSnapshot<Map<String, dynamic>>>
//                 >(
//                   stream: provider.filteredTransactionStream,
//                   builder: (context, s) {
//                     if (s.hasError) {
//                       return Center(child: Text('Error: ${s.error}'));
//                     }
//                     if (!s.hasData) {
//                       return const Center(child: CircularProgressIndicator());
//                     }
//                     final docs = s.data!;
//                     if (docs.isEmpty) {
//                       return const Center(
//                         child: Text('No transactions found.'),
//                       );
//                     }
//                     return ListView.builder(
//                       itemCount: docs.length,
//                       shrinkWrap: !isWide,
//                       physics: isWide
//                           ? const AlwaysScrollableScrollPhysics()
//                           : const NeverScrollableScrollPhysics(),
//                       itemBuilder: (context, i) {
//                         final doc = docs[i];
//                         final m = doc.data();
//                         final t = (m['time'] as Timestamp?)?.toDate();
//                         final le = (m['lastEdited'] as Timestamp?)?.toDate();
//                         final amount = (m['amount'] is int)
//                             ? m['amount'] as int
//                             : int.tryParse('${m['amount']}') ?? 0;
//
//                         return Card(
//                           margin: const EdgeInsets.only(bottom: 8),
//                           child: ListTile(
//                             title: Text(
//                               '${m['name'] ?? ''} - ₹$amount',
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             subtitle: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 if ((m['place'] ?? '').toString().isNotEmpty)
//                                   Text('Place: ${m['place']}'),
//                                 if ((m['phoneNumber'] ?? '')
//                                     .toString()
//                                     .isNotEmpty)
//                                   Text('Phone: ${m['phoneNumber']}'),
//                                 if (t != null)
//                                   Text('Time: ${_formatDateTime(t)}'),
//                                 if (le != null)
//                                   Text(
//                                     'Edited: ${_formatDateTime(le)}',
//                                     style: const TextStyle(
//                                       color: Colors.orange,
//                                     ),
//                                   ),
//                               ],
//                             ),
//                             trailing: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 IconButton(
//                                   icon: const Icon(
//                                     Icons.edit,
//                                     color: Colors.blue,
//                                   ),
//                                   onPressed: () =>
//                                       provider.editTransaction(doc),
//                                 ),
//                                 IconButton(
//                                   icon: const Icon(
//                                     Icons.delete,
//                                     color: Colors.red,
//                                   ),
//                                   onPressed: () =>
//                                       _confirmDelete(context, doc.id, provider),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _confirmDelete(
//     BuildContext context,
//     String id,
//     RashikTransactionProvider provider,
//   ) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete Transaction'),
//         content: const Text(
//           'Are you sure you want to delete this transaction?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               final ok = await provider.deleteTransaction(id);
//               if (!mounted) return;
//               Navigator.pop(ctx);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text(
//                     ok ? 'Transaction deleted' : 'Failed to delete',
//                   ),
//                 ),
//               );
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatAmount(int amount) {
//     final s = amount.toString();
//     if (s.length <= 3) return s;
//     final last3 = s.substring(s.length - 3);
//     String rest = s.substring(0, s.length - 3);
//     rest = rest.replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (m) => ',');
//     return '$rest,$last3';
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'rashik_transactionprovider.dart';

class RashikHomePage extends StatefulWidget {
  const RashikHomePage({super.key});

  @override
  State<RashikHomePage> createState() => _RashikHomePageState();
}

class _RashikHomePageState extends State<RashikHomePage> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RashikBankBalanceProvider>().loadLatestBalance();
    });
  }

  String _formatDateTime2(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  String _formatDateTime(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month}/${dt.year} $hour:${dt.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.watch<RashikTransactionProvider>();
    final bank = context.watch<RashikBankBalanceProvider>();

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: LayoutBuilder(
          builder: (context, c) {
            final isWide = c.maxWidth > 700;
            final left = _buildFormSection(context, tx, bank);
            final right = _buildTransactionHistorySection(context, tx, bank);

            return isWide
                ? Row(
              children: [
                Expanded(flex: 4, child: left),
                Expanded(flex: 6, child: right),
              ],
            )
                : SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(children: [left, right]),
            );
          },
        ),
      ),
    );
  }

  // ---------- LEFT: FORM + BALANCES ----------
  Widget _buildFormSection(
      BuildContext context,
      RashikTransactionProvider provider,
      RashikBankBalanceProvider bankProvider,
      ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 20),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Transaction',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: provider.nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter name' : null,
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
                        prefixText: '+91 ',
                        border: OutlineInputBorder(),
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
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Enter amount';
                        }
                        final amount = int.tryParse(v);
                        if (amount == null) {
                          return 'Enter valid amount';
                        }
                        if (amount <= 0) {
                          return 'Amount must be greater than 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    // Transaction Type Selection (Radio Buttons)
                    const Text(
                      'Transaction Type',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: provider.transactionTypes.map((type) {
                        return Expanded(
                          child: RadioListTile<String>(
                            value: type,
                            groupValue: provider.selectedType,
                            onChanged: (value) {
                              if (value != null) {
                                provider.setTransactionType(value);
                              }
                            },
                            title: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  type == 'GPay' ? Icons.phone_android : Icons.money,
                                  size: 18,
                                  color: type == 'GPay' ? Colors.blue : Colors.green,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  type,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                            contentPadding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final ok = await provider.submitForm(_formKey);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Transaction saved'
                                    : 'Failed to save transaction',
                              ),
                            ),
                          );
                        },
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
            ),
          ),
          const Divider(color: Colors.grey, thickness: 2),

          // Balance Management Section
          Card(
            elevation: 3,
            margin: const EdgeInsets.only(top: 20),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Balance Management',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // Current Balances Display
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                const Text(
                                  'Bank Balance',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '₹${_formatAmount(bankProvider.lastBankAmount ?? 0)}',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: Colors.grey.shade400,
                            ),
                            Column(
                              children: [
                                const Text(
                                  'Cash Balance',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '₹${_formatAmount(bankProvider.lastCashAmount ?? 0)}',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange.shade300),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Total: ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '₹${_formatAmount(bankProvider.totalBalance)}',
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Balance Updates in same row
                  const Text(
                    'Update Balances',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),

                  // Bank Balance Row
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: 120,
                          child: TextFormField(
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            controller: bankProvider.bankController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Bank',
                              prefixText: '₹ ',
                              border: OutlineInputBorder(),
                              // contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              isDense: true,
                            ),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          onPressed: () async {
                            final v = bankProvider.bankController.text.trim();
                            final a = int.tryParse(v);
                            if (a == null) return;
                            final ok = await bankProvider.saveBankBalance(a);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok ? 'Bank updated' : 'Failed',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Save', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Cash Balance Row
                      Expanded(
                        child: SizedBox(
                          width: 120,
                          child: TextFormField(
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            controller: bankProvider.cashController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Cash',
                              prefixText: '₹ ',
                              border: OutlineInputBorder(),
                              // contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              isDense: true,
                            ),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          onPressed: () async {
                            final v = bankProvider.cashController.text.trim();
                            final a = int.tryParse(v);
                            if (a == null) return;
                            final ok = await bankProvider.saveCashBalance(a);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok ? 'Cash updated' : 'Failed',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Save', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),



                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- RIGHT: HISTORY ----------
  Widget _buildTransactionHistorySection(
      BuildContext context,
      RashikTransactionProvider provider,
      RashikBankBalanceProvider bankProvider,
      ) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Padding(
      padding: const EdgeInsets.all(12),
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
              // Download CSV
              IconButton(
                tooltip: 'Download Excel (CSV)',
                onPressed: () => provider.exportToCsv(context),
                icon: const Icon(Icons.download),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search by name, phone, amount, place or type',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: provider.setSearchQuery,
          ),
          const SizedBox(height: 10),
          Flexible(
            child: StreamBuilder<
                List<QueryDocumentSnapshot<Map<String, dynamic>>>
            >(
              stream: provider.filteredTransactionStream,
              builder: (context, s) {
                if (s.hasError) {
                  return Center(child: Text('Error: ${s.error}'));
                }
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = s.data!;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No transactions found.'),
                  );
                }
                return ListView.builder(
                  itemCount: docs.length,
                  shrinkWrap: true,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final m = doc.data();
                    final t = (m['time'] as Timestamp?)?.toDate();
                    final le = (m['lastEdited'] as Timestamp?)?.toDate();
                    final amount = (m['amount'] is int)
                        ? m['amount'] as int
                        : int.tryParse('${m['amount']}') ?? 0;
                    final type = m['type'] ?? 'GPay';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: type == 'GPay' ? Colors.blue.shade100 : Colors.green.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            type == 'GPay' ? Icons.phone_android : Icons.money,
                            color: type == 'GPay' ? Colors.blue : Colors.green,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          '${m['name'] ?? ''} - ₹${_formatAmount(amount)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Type: $type',
                              style: TextStyle(
                                color: type == 'GPay' ? Colors.blue : Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if ((m['place'] ?? '').toString().isNotEmpty)
                              Text('Place: ${m['place']}'),
                            if ((m['phoneNumber'] ?? '')
                                .toString()
                                .isNotEmpty)
                              Text('Phone: ${m['phoneNumber']}'),
                            if (t != null)
                              Text('Time: ${_formatDateTime(t)}'),
                            if (le != null)
                              Text(
                                'Edited: ${_formatDateTime(le)}',
                                style: const TextStyle(
                                  color: Colors.orange,
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                              ),
                              onPressed: () =>
                                  provider.editTransaction(doc),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  _confirmDelete(context, doc.id, provider),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context,
      String id,
      RashikTransactionProvider provider,
      ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final ok = await provider.deleteTransaction(id);
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok ? 'Transaction deleted' : 'Failed to delete',
                  ),
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatAmount(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    String rest = s.substring(0, s.length - 3);
    rest = rest.replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (m) => ',');
    return '$rest,$last3';
  }
}
