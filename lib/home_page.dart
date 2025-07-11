import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shiju_charity_app/recipt_page.dart';
import 'transaction_provider.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  String? selectedBank;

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
      appBar: AppBar(
        title: const Text("Transaction App"),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () => transactionProvider.checkCollectionData(),
          ),
        ],
      ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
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
                      padding: const EdgeInsets.all(12),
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
                  const SizedBox(height: 10),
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
                          validator: (value) {
                            if (value == null || value.isEmpty) return null;
                            if (int.tryParse(value) == null) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text("Save"),
                          onPressed: () async {
                            final value = bankProvider.federalController.text
                                .trim();
                            if (value.isNotEmpty) {
                              final amount = int.tryParse(value);
                              if (amount != null) {
                                final success = await bankProvider
                                    .saveSingleBalance('federal', amount);
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Federal Bank balance updated',
                                      ),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Failed to update Federal Bank balance',
                                      ),
                                    ),
                                  );
                                }
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                          validator: (value) {
                            if (value == null || value.isEmpty) return null;
                            if (int.tryParse(value) == null) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text("Save"),
                          onPressed: () async {
                            final value = bankProvider.barodaController.text
                                .trim();
                            if (value.isNotEmpty) {
                              final amount = int.tryParse(value);
                              if (amount != null) {
                                final success = await bankProvider
                                    .saveSingleBalance('baroda', amount);
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Bank of Baroda balance updated',
                                      ),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Failed to update Bank of Baroda balance',
                                      ),
                                    ),
                                  );
                                }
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
                const SizedBox(height: 10),
                TextFormField(
                  controller: provider.placeController,
                  decoration: const InputDecoration(
                    labelText: 'Place',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: provider.phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (Optional)',
                    border: OutlineInputBorder(),
                    prefixText: '+91 ',
                    hintText: '10-digit mobile number',
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return null;
                    if (val.length != 10 || int.tryParse(val) == null) {
                      return 'Enter a valid 10-digit phone number';
                    }
                    return null;
                  },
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
                        onChanged: (val) {
                          provider.setAddedToBank(val ?? false);
                        },
                        title: const Text("Add to Bank"),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
                if (provider.addedToBank)
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          title: const Text("Federal Bank"),
                          value: selectedBank == 'federal',
                          onChanged: provider.addedToBank
                              ? (val) {
                                  setState(() {
                                    selectedBank = val == true
                                        ? 'federal'
                                        : null;
                                    provider.setBankName(selectedBank);
                                  });
                                }
                              : null,
                        ),
                      ),
                      Expanded(
                        child: CheckboxListTile(
                          title: const Text("Bank of Baroda"),
                          value: selectedBank == 'baroda',
                          onChanged: provider.addedToBank
                              ? (val) {
                                  setState(() {
                                    selectedBank = val == true
                                        ? 'baroda'
                                        : null;
                                    provider.setBankName(selectedBank);
                                  });
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (provider.addedToBank && selectedBank == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select a bank')),
                        );
                        return;
                      }
                      final success = await provider.submitForm(_formKey);
                      if (success &&
                          provider.latestName.isNotEmpty &&
                          provider.latestAmount > 0) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ReceiptOverlay()),
                        );
                      } else if (!success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Failed to save transaction'),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
        ],
      ),
    );
  }

  Widget _buildTransactionHistorySection(
    BuildContext context,
    TransactionProvider provider,
  ) {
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
                      key: ValueKey<int>(
                        snapshot.data!,
                      ), // Ensure unique key for animation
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
          SizedBox(
            height: 300,
            child: StreamBuilder<List<QueryDocumentSnapshot>>(
              stream: provider.filteredTransactionStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!;
                if (docs.isEmpty) {
                  return const Center(child: Text('No transactions found.'));
                }
                return ListView.builder(
                  itemCount: docs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == docs.length) {
                      return Center(
                        child: TextButton(
                          onPressed: provider.loadMore,
                          child: const Text('Load More'),
                        ),
                      );
                    }
                    final data = docs[index].data() as Map<String, dynamic>;
                    final time = (data['time'] as Timestamp?)?.toDate();
                    return Card(
                      child: ListTile(
                        title: Text(
                          "${data['name']} - ₹${_formatAmount(data['amount'])}",
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (data['place'] != null)
                              Text("Place: ${data['place']}"),
                            if (data['phoneNumber'] != null)
                              Text("Phone: ${data['phoneNumber']}"),
                            if (time != null)
                              Text("Time: ${_formatDateTime(time)}"),
                            if (data['bankName'] != null)
                              Text(
                                "Bank: ${data['bankName']}",
                                style: const TextStyle(color: Colors.indigo),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  provider.editTransaction(docs[index]),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(
                                context,
                                docs[index].id,
                                provider,
                              ),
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
            onPressed: () async {
              final success = await provider.deleteTransaction(id);
              Navigator.pop(ctx);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Transaction deleted')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to delete transaction')),
                );
              }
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
    final indianRegex = RegExp(r'\B(?=(\d{2})+(?!\d))');
    rest = rest.replaceAllMapped(indianRegex, (match) => ',${match.group(0)}');
    return '$rest,$lastThree';
  }
}
