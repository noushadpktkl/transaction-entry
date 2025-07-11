import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shiju_charity_app/transaction_provider.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _formatDateTime(DateTime dateTime) {
    return "${dateTime.day}/${dateTime.month}/${dateTime.year} "
        "${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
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
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        // mainAxisSize: MainAxisSize.min,
        children: [
          /// TRANSACTION FORM
          Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 20),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Add transactions",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    TextFormField(
                      controller: provider.nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                      val == null || val.isEmpty ? 'Enter name' : null,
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
                        LengthLimitingTextInputFormatter(10)
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Phone Number (Optional)',
                        border: OutlineInputBorder(),
                        prefixText: '+91 ',
                        hintText: '10-digit mobile number',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: provider.amountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount',
                              prefixText: '₹ ',
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) =>
                            val == null ||
                                val.isEmpty ||
                                int.tryParse(val) == null
                                ? 'Enter valid amount'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: CheckboxListTile(
                            value: provider.addedToBank,
                            onChanged: provider.toggleAddedToBank,
                            title: const Text("Add to Bank"),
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
                          backgroundColor: Colors.green, // Makes the button green
                          foregroundColor: Colors.white, // Makes the text white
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

          const Divider(
            color: Colors.grey,
            thickness: 2,
            indent: 5,
            endIndent: 5,
          ),

          SizedBox(height: 15,),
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                                  style: TextStyle(fontWeight: FontWeight.bold),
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
                                  style: TextStyle(fontWeight: FontWeight.bold),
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

                  /// Federal Balance Entry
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
                            backgroundColor: Colors.green, // Makes the button green
                            foregroundColor: Colors.white, // Makes the text white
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

                  /// Baroda Balance Entry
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
                            backgroundColor: Colors.green, // Makes the button green
                            foregroundColor: Colors.white, // Makes the text white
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
    );
  }




  Widget _buildTransactionHistorySection(
      BuildContext context,
      TransactionProvider provider,
      ) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transaction History',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: provider.transactionStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text("Error loading transactions");
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text("No transactions found."));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  shrinkWrap: !isWide,
                  physics: isWide
                      ? const AlwaysScrollableScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final Timestamp? timeTimestamp = data['time'];
                    final Timestamp? lastEditedTimestamp = data['lastEdited'];
                    final DateTime? timeDate = timeTimestamp?.toDate();
                    final DateTime? lastEditedDate = lastEditedTimestamp?.toDate();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          "${data['name']} - ₹${data['amount']}",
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
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => provider.editTransaction(doc),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(
                                  context, doc.id, provider),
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
              provider.deleteTransaction(id);
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
