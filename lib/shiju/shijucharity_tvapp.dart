import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'transaction_provider.dart';

class ShijuCharityTVPage extends StatelessWidget {
  const ShijuCharityTVPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bankProvider = Provider.of<BankBalanceProvider>(
        context,
        listen: false,
      );
      final transactionProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );
      bankProvider.loadLatestBalance();
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // TOP: Video & Donation Panel
            Expanded(
              flex: 8,
              child: Row(
                children: [
                  // LEFT: Video
                  Expanded(
                    flex: 6,
                    child: Stack(
                      children: [
                        Container(
                          margin: EdgeInsets.all(screenWidth * 0.01),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            border: Border.all(color: Colors.white12, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text(
                              'Live Video Stream',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 22,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: screenHeight * 0.015,
                          right: screenWidth * 0.015,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // RIGHT: Donations
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        // Total Amount
                        Consumer<TransactionProvider>(
                          builder: (context, provider, _) {
                            return StreamBuilder<int>(
                              stream: provider.totalCombinedAmountStream,
                              builder: (context, snapshot) {
                                final amount = snapshot.data ?? 0;
                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      height: 100,
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 16,
                                      ),
                                      padding: const EdgeInsets.only(
                                        left: 20,
                                        right: 80,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            'assets/rupee (1) 1.png',
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.contain,
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                AnimatedSwitcher(
                                                  duration: const Duration(
                                                    milliseconds: 500,
                                                  ),
                                                  transitionBuilder:
                                                      (child, animation) {
                                                        return FadeTransition(
                                                          opacity: animation,
                                                          child: child,
                                                        );
                                                      },
                                                  child: Text(
                                                    '₹${_formatAmount(amount)}',
                                                    key: ValueKey<int>(
                                                      amount,
                                                    ), // Ensure unique key for animation
                                                    style: const TextStyle(
                                                      fontSize: 32,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                const Text(
                                                  'Collected so far',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w400,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 40,
                                      child: Container(
                                        width: 60,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(20),
                                            bottomLeft: Radius.circular(20),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                        // Donation List
                        Expanded(
                          child: Consumer<TransactionProvider>(
                            builder: (context, provider, _) {
                              return StreamBuilder<QuerySnapshot>(
                                stream: provider.transactionStream,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    );
                                  }
                                  if (snapshot.hasError) {
                                    return Center(
                                      child: Text(
                                        'Error: ${snapshot.error}',
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    );
                                  }

                                  final docs = snapshot.data?.docs ?? [];
                                  if (docs.isEmpty) {
                                    return const Center(
                                      child: Text(
                                        'No donations yet',
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    );
                                  }

                                  return ListView.separated(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    itemCount: docs.length + 1,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      if (index == docs.length) {
                                        return Center(
                                          child: TextButton(
                                            onPressed: provider.loadMore,
                                            child: const Text(
                                              'Load More',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      final data =
                                          docs[index].data()
                                              as Map<String, dynamic>;
                                      String noNameStatus =
                                          data['noName']
                                              ?.toString()
                                              .toLowerCase() ??
                                          '';
                                      String donorName = noNameStatus == 'yes'
                                          ? 'അനുഭാവി'
                                          : data['name'];
                                      bool isBankPayment =
                                          data['addedToBank'] == 'yes';
                                      return Container(
                                        padding: const EdgeInsets.all(12),
                                        // decoration: BoxDecoration(
                                        //   color: Colors.grey[900],
                                        //   borderRadius: BorderRadius.circular(
                                        //     8,
                                        //   ),
                                        //   border: Border.all(
                                        //     color: Colors.white10,
                                        //   ),
                                        // ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  donorName,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 20,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  data['place'] ?? 'Unknown',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                // Text(
                                                //   data['phoneNumber'] ??
                                                //       'Anonymous',
                                                //   style: const TextStyle(
                                                //     color: Colors.white,
                                                //     fontWeight: FontWeight.bold,
                                                //     fontSize: 20,
                                                //   ),
                                                //   overflow:
                                                //       TextOverflow.ellipsis,
                                                // ),
                                                if (isBankPayment)
                                                  Text(
                                                    'Bank Payment',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 25,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                              ],
                                            ),
                                            Text(
                                              '₹${_formatAmount(data['amount'] ?? 0)}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 27,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // BOTTOM BANNER
            _buildBottomBanner(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBanner(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.18,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // LEFT: Image & Title
          Image.asset('assets/shiju1.png', height: screenHeight * 0.16),

          const SizedBox(width: 20),

          // MIDDLE: Bank Cards
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Consumer<BankBalanceProvider>(
                    builder: (context, provider, _) {
                      return _bankCard(
                        title: 'Federal Bank',
                        fieldKey: 'FEDERAL',
                        logoPath: 'assets/federalbank.png',
                        gradient: const LinearGradient(
                          colors: [Color(0xFF002F6C), Color(0xFF101214)],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Consumer<BankBalanceProvider>(
                    builder: (context, provider, _) {
                      return _bankCard(
                        title: 'Bank of Baroda',
                        fieldKey: 'BOB',
                        logoPath: 'assets/bankofbaroda.png',
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8A1A11), Color(0xFF1C0E0A)],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 20),

          // RIGHT: Logos
          Image.asset('assets/newicon.png', height: 110),
        ],
      ),
    );
  }

  Widget _bankCard({
    required String title,
    required String fieldKey,
    required String logoPath,
    required Gradient gradient,
  }) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('BANK BALANCE')
          .doc('BANK BALANCE')
          .snapshots(),
      builder: (context, snapshot) {
        int amount = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          amount = int.tryParse(data[fieldKey]?.toString() ?? '0') ?? 0;
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 110,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(15),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                child: Column(
                  children: [
                    const SizedBox(height: 15),
                    Container(
                      width: 330,
                      height: 55,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '₹${_formatAmount(amount)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -2,
              left: -2,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                radius: 20,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(logoPath, height: 32, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        );
      },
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
