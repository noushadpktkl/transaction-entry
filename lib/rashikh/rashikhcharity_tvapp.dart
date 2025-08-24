// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:provider/provider.dart';
//
// import 'rashik_transactionprovider.dart'; // only used for total stream
//
// class RashikhCharityTvApp extends StatelessWidget {
//   const RashikhCharityTvApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final w = MediaQuery.of(context).size.width;
//     final h = MediaQuery.of(context).size.height;
//
//     return Scaffold(
//       backgroundColor: const Color(0xFF0A0A0A),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Column(
//             children: [
//               // Top section (Main + Transactions)
//               Expanded(
//                 flex: 8, // Give more space to top section
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Left side - Main panel (65%)
//                     Expanded(flex: 65, child: _buildMainPanel(context, w, h)),
//                     const SizedBox(width: 12), // spacing between panels
//                     // Right side - Transactions (35%)
//                     Expanded(flex: 35, child: _buildTransactionsList(h)),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//
//               // Bottom - Financial cards (fixed height)
//               SizedBox(
//                 height: h * 0.15, // Fixed height for bottom cards
//                 child: _buildBottomBanner(context),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ------------------ MAIN PANEL ------------------
//   Widget _buildMainPanel(
//     BuildContext context,
//     double screenWidth,
//     double screenHeight,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0A0A0A),
//         borderRadius: BorderRadius.circular(24),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           // Total amount card - fixed height
//           SizedBox(
//             height: screenHeight * 0.18, // Fixed proportion of screen height
//             child: _buildTotalAmountCard(context),
//           ),
//
//           const SizedBox(height: 20),
//
//           // Top donors section - takes remaining space
//           Expanded(child: _buildTopDonorsSection()),
//         ],
//       ),
//     );
//   }
//
//   // ------------------ TOTAL AMOUNT CARD ------------------
//   Widget _buildTotalAmountCard(BuildContext context) {
//     final txProvider = context.read<RashikTransactionProvider>();
//
//     return StreamBuilder<int>(
//       stream: txProvider.totalTransactionsAmountStream,
//       builder: (context, txSnap) {
//         final txTotal = txSnap.data ?? 0;
//
//         return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
//           stream: FirebaseFirestore.instance
//               .collection('BANK BALANCE')
//               .doc('BANK BALANCE')
//               .snapshots(),
//           builder: (context, bankSnap) {
//             if (txSnap.connectionState == ConnectionState.waiting ||
//                 bankSnap.connectionState == ConnectionState.waiting) {
//               return Container(
//                 height: 100,
//                 margin: const EdgeInsets.symmetric(
//                   vertical: 12,
//                   horizontal: 16,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Color(0xffFCFF44),
//                   borderRadius: BorderRadius.circular(24),
//                 ),
//                 child: const Center(
//                   child: CircularProgressIndicator(
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
//                   ),
//                 ),
//               );
//             }
//
//             final bankData = bankSnap.data?.data();
//             final bank = _parseAmount(bankData?['BANK']);
//             final total = txTotal + bank;
//
//             return Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 Container(
//                   height: 100,
//                   margin: const EdgeInsets.symmetric(
//                     vertical: 12,
//                     horizontal: 16,
//                   ),
//                   padding: const EdgeInsets.only(left: 20, right: 80),
//                   decoration: BoxDecoration(
//                     color: Color(0xffFCFF44),
//                     borderRadius: BorderRadius.circular(24),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       Image.asset(
//                         'assets/rupee (1) 1.png',
//                         width: 60,
//                         height: 60,
//                         fit: BoxFit.contain,
//                         errorBuilder: (context, error, stackTrace) {
//                           return const Icon(
//                             Icons.currency_rupee,
//                             size: 60,
//                             color: Colors.black,
//                           );
//                         },
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             AnimatedSwitcher(
//                               duration: const Duration(milliseconds: 500),
//                               transitionBuilder: (child, animation) {
//                                 return FadeTransition(
//                                   opacity: animation,
//                                   child: child,
//                                 );
//                               },
//                               child: Text(
//                                 '₹${_formatAmount(total)}',
//                                 key: ValueKey<int>(total),
//                                 style: const TextStyle(
//                                   fontSize: 32,
//                                   fontWeight: FontWeight.w900,
//                                   color: Colors.black,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             const Text(
//                               'Collected so far',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w400,
//                                 color: Colors.black87,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Positioned(
//                   right: 4,
//                   top: 40,
//                   child: Container(
//                     width: 60,
//                     height: 40,
//                     decoration: const BoxDecoration(
//                       color: Colors.black,
//                       borderRadius: BorderRadius.only(
//                         topLeft: Radius.circular(20),
//                         bottomLeft: Radius.circular(20),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // ------------------ TOP DONORS SECTION ------------------
//   Widget _buildTopDonorsSection() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0A0A0A),
//         borderRadius: BorderRadius.circular(24),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'All-Time Toppers',
//             style: TextStyle(
//               color: Color(0xFF00D4FF),
//               fontSize: 26,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 24),
//           Expanded(child: _buildTopDonorsList()),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTopDonorsList() {
//     return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
//       stream: FirebaseFirestore.instance
//           .collection('transaction')
//           .where('status', isEqualTo: 'active')
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(
//             child: CircularProgressIndicator(
//               valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
//             ),
//           );
//         }
//         if (snapshot.hasError) {
//           return const Center(
//             child: Text(
//               'Error loading donors',
//               style: TextStyle(color: Colors.red),
//               textAlign: TextAlign.center,
//             ),
//           );
//         }
//
//         final docs = snapshot.data?.docs ?? [];
//         if (docs.isEmpty) {
//           return const Center(
//             child: Text(
//               'No donors yet',
//               style: TextStyle(color: Colors.white54, fontSize: 18),
//             ),
//           );
//         }
//
//         // Aggregate donations by donor name
//         final Map<String, ({String name, String place, int totalAmount})>
//         donorMap = {};
//
//         for (final doc in docs) {
//           final data = doc.data();
//           final name = (data['name'] ?? '').toString();
//           final place = (data['place'] ?? '').toString();
//           final amount = _parseAmount(data['amount']);
//
//           if (name.isNotEmpty) {
//             if (donorMap.containsKey(name)) {
//               donorMap[name] = (
//                 name: name,
//                 place: place,
//                 totalAmount: donorMap[name]!.totalAmount + amount,
//               );
//             } else {
//               donorMap[name] = (name: name, place: place, totalAmount: amount);
//             }
//           }
//         }
//
//         // Convert to list and sort by total amount
//         final topDonors = donorMap.values.toList()
//           ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
//
//         // Take top 5
//         final top5 = topDonors.take(5).toList();
//
//         return ListView.builder(
//           padding: EdgeInsets.zero,
//           itemCount: top5.length,
//           itemBuilder: (context, index) {
//             final donor = top5[index];
//             return _buildTopDonorItem(
//               index + 1,
//               donor.name,
//               donor.place,
//               donor.totalAmount,
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildTopDonorItem(
//     int position,
//     String name,
//     String location,
//     int amount,
//   ) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.08), // Slightly more visible
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           // Rank number
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: const Color(0xFF1F2937),
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: const Color(0xFF00D4FF).withOpacity(0.3),
//                 width: 2,
//               ),
//             ),
//             child: Center(
//               child: Text(
//                 '$position',
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 20),
//
//           // Donor details
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   name,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                     height: 1.2,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 if (location.isNotEmpty) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     location,
//                     style: const TextStyle(
//                       color: Colors.white60,
//                       fontSize: 14,
//                       height: 1.2,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ],
//             ),
//           ),
//
//           const SizedBox(width: 16),
//
//           // Amount
//           Text(
//             '₹${_formatAmount(amount)}',
//             style: const TextStyle(
//               color: Color(0xFF00D4FF),
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ------------------ TRANSACTIONS LIST ------------------
//   Widget _buildTransactionsList(double screenHeight) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0A0A0A),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Transactions',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 20),
//           Expanded(
//             child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
//               stream: FirebaseFirestore.instance
//                   .collection('transaction')
//                   .where('status', isEqualTo: 'active')
//                   .orderBy('time', descending: true)
//                   .limit(20)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(
//                     child: CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         Color(0xFFFBBF24),
//                       ),
//                     ),
//                   );
//                 }
//                 if (snapshot.hasError) {
//                   return const Center(
//                     child: Text(
//                       'Error loading transactions',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   );
//                 }
//
//                 final transactions = snapshot.data?.docs ?? [];
//                 if (transactions.isEmpty) {
//                   return const Center(
//                     child: Text(
//                       'No transactions yet',
//                       style: TextStyle(color: Colors.white54, fontSize: 16),
//                     ),
//                   );
//                 }
//
//                 return ListView.builder(
//                   padding: EdgeInsets.zero,
//                   itemCount: transactions.length,
//                   itemBuilder: (context, index) {
//                     final data = transactions[index].data();
//                     final name = (data['name'] ?? '').toString();
//                     final place = (data['place'] ?? '').toString();
//                     final amount = _parseAmount(data['amount']);
//
//                     return _buildTransactionItem(name, place, amount);
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTransactionItem(String name, String location, int amount) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           // Left side: name + location
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   name.isNotEmpty ? name : 'Anonymous',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     height: 1.2,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 if (location.isNotEmpty) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     location,
//                     style: const TextStyle(
//                       color: Colors.white60,
//                       fontSize: 13,
//                       height: 1.2,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ],
//             ),
//           ),
//
//           const SizedBox(width: 12),
//
//           // Right side: amount
//           Text(
//             '₹${_formatAmount(amount)}',
//             style: const TextStyle(
//               color: Color(0xFF00D4FF),
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ------------------ BOTTOM BANNER ------------------
//   Widget _buildBottomBanner(BuildContext context) {
//     return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
//       stream: FirebaseFirestore.instance
//           .collection('BANK BALANCE')
//           .doc('BANK BALANCE') // ✅ correct document ID
//           .snapshots(),
//
//       builder: (context, bankSnap) {
//         if (!bankSnap.hasData) {
//           return const SizedBox.shrink();
//         }
//
//         final bankData = bankSnap.data!.data();
//         final bank = bankData?['BANK'] ?? 0;
//
//         return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
//           stream: FirebaseFirestore.instance
//               .collection('transaction')
//               .snapshots(),
//           builder: (context, txSnap) {
//             if (!txSnap.hasData) {
//               return const SizedBox.shrink();
//             }
//
//             // sum all "amount" from transaction docs
//             int totalCashInHand = 0;
//             for (var doc in txSnap.data!.docs) {
//               final data = doc.data();
//               if (data['status'] != 'deleted') {
//                 totalCashInHand += (data['amount'] ?? 0) as int;
//               }
//             }
//
//             return Row(
//               children: [
//                 const SizedBox(width: 10),
//
//                 // 🏦 Federal Bank card
//                 Expanded(
//                   child: _balanceCard(
//                     amount: bank,
//                     label: "Federal Bank",
//                     icon: Icons.account_balance,
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF003362), Color(0xFF100C0D)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     iconColor: Colors.blue,
//                   ),
//                 ),
//
//                 const SizedBox(width: 5),
//
//                 // 💵 Cash In Hand card
//                 Expanded(
//                   child: _balanceCard(
//                     amount: totalCashInHand,
//                     label: "Cash In Hand",
//                     icon: Icons.account_balance_wallet,
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF722400), Color(0xFF100C0D)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     iconColor: Colors.red,
//                   ),
//                 ),
//
//                 const SizedBox(width: 5),
//                 const Image(image: AssetImage('assets/logo.png')),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _balanceCard({
//     required int amount,
//     required String label,
//     required IconData icon,
//     required LinearGradient gradient,
//     required Color iconColor,
//   }) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Container(
//           width: 580,
//           height: double.infinity,
//           decoration: BoxDecoration(
//             gradient: gradient,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const SizedBox(height: 4),
//                 Container(
//                   height: 70,
//                   width: 500,
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 20,
//                     horizontal: 30,
//                   ),
//                   decoration: BoxDecoration(
//                     color: const Color(0x08FFFFFF),
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Center(
//                     child: Text(
//                       '₹${_formatAmount(amount)}',
//                       style: const TextStyle(
//                         color: Color(0xFFFCFF44),
//                         fontSize: 25,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     color: Colors.white70,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         Positioned(
//           top: -8,
//           left: -8,
//           child: CircleAvatar(
//             backgroundColor: Colors.white,
//             radius: 20,
//             child: Icon(icon, color: iconColor, size: 22),
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ------------------ HELPERS ------------------
//   static int _parseAmount(dynamic v) {
//     if (v is int) return v;
//     if (v is double) return v.round();
//     if (v is String) {
//       final cleaned = v.replaceAll(RegExp(r'[^\d.]'), '');
//       return int.tryParse(cleaned.split('.')[0]) ?? 0;
//     }
//     return 0;
//   }
//
//   static String _formatAmount(int amount) {
//     if (amount == 0) return '0';
//
//     final s = amount.toString();
//     if (s.length <= 3) return s;
//
//     // Indian numbering system: last 3 digits, then groups of 2
//     final last3 = s.substring(s.length - 3);
//     String rest = s.substring(0, s.length - 3);
//
//     // Add commas every 2 digits from right to left
//     rest = rest
//         .split('')
//         .reversed
//         .join()
//         .replaceAllMapped(RegExp(r'(\d{2})'), (match) => '${match.group(1)},')
//         .split('')
//         .reversed
//         .join();
//
//     // Remove leading comma if exists
//     if (rest.startsWith(',')) {
//       rest = rest.substring(1);
//     }
//
//     return '$rest,$last3';
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'rashik_transactionprovider.dart'; // only used for total stream

class RashikhCharityTvApp extends StatelessWidget {
  const RashikhCharityTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Top section (Main + Transactions)
              Expanded(
                flex: 8, // Give more space to top section
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left side - Main panel (65%)
                    Expanded(flex: 65, child: _buildMainPanel(context, w, h)),
                    const SizedBox(width: 12), // spacing between panels
                    // Right side - Transactions (35%)
                    Expanded(flex: 35, child: _buildTransactionsList(h)),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Bottom - Financial cards (fixed height)
              SizedBox(
                height: h * 0.15, // Fixed height for bottom cards
                child: _buildBottomBanner(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------ MAIN PANEL ------------------
  Widget _buildMainPanel(
      BuildContext context,
      double screenWidth,
      double screenHeight,
      ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Total amount card - fixed height
          SizedBox(
            height: screenHeight * 0.18, // Fixed proportion of screen height
            child: _buildTotalAmountCard(context),
          ),

          const SizedBox(height: 20),

          // Top donors section - takes remaining space
          Expanded(child: _buildTopDonorsSection()),
        ],
      ),
    );
  }

  // ------------------ TOTAL AMOUNT CARD ------------------
  Widget _buildTotalAmountCard(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('BALANCE') // Updated collection name
          .doc('BALANCE') // Updated document name
          .snapshots(),
      builder: (context, balanceSnap) {
        if (balanceSnap.connectionState == ConnectionState.waiting) {
          return Container(
            height: 100,
            margin: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
            decoration: BoxDecoration(
              color: Color(0xffFCFF44),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
              ),
            ),
          );
        }

        final balanceData = balanceSnap.data?.data();
        final bank = _parseAmount(balanceData?['BANK']);
        final cash = _parseAmount(balanceData?['CASH']);
        final total = bank + cash; // Only bank + cash, no transactions

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 100,
              margin: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 16,
              ),
              padding: const EdgeInsets.only(left: 20, right: 80),
              decoration: BoxDecoration(
                color: Color(0xffFCFF44),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/rupee (1) 1.png',
                    width: 60,
                    height: 60,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.currency_rupee,
                        size: 60,
                        color: Colors.black,
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          child: Text(
                            '₹${_formatAmount(total)}',
                            key: ValueKey<int>(total),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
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
                decoration: const BoxDecoration(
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
  }

  // ------------------ TOP DONORS SECTION ------------------
  Widget _buildTopDonorsSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'All-Time Toppers',
            style: TextStyle(
              color: Color(0xFF00D4FF),
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(child: _buildTopDonorsList()),
        ],
      ),
    );
  }

  Widget _buildTopDonorsList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('transaction')
          .where('status', isEqualTo: 'active')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
            ),
          );
        }
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Error loading donors',
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'No donors yet',
              style: TextStyle(color: Colors.white54, fontSize: 18),
            ),
          );
        }

        // Aggregate donations by donor name
        final Map<String, ({String name, String place, int totalAmount})>
        donorMap = {};

        for (final doc in docs) {
          final data = doc.data();
          final name = (data['name'] ?? '').toString();
          final place = (data['place'] ?? '').toString();
          final amount = _parseAmount(data['amount']);

          if (name.isNotEmpty) {
            if (donorMap.containsKey(name)) {
              donorMap[name] = (
              name: name,
              place: place,
              totalAmount: donorMap[name]!.totalAmount + amount,
              );
            } else {
              donorMap[name] = (name: name, place: place, totalAmount: amount);
            }
          }
        }

        // Convert to list and sort by total amount
        final topDonors = donorMap.values.toList()
          ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

        // Take top 5
        final top5 = topDonors.take(5).toList();

        return ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: top5.length,
          itemBuilder: (context, index) {
            final donor = top5[index];
            return _buildTopDonorItem(
              index + 1,
              donor.name,
              donor.place,
              donor.totalAmount,
            );
          },
        );
      },
    );
  }

  Widget _buildTopDonorItem(
      int position,
      String name,
      String location,
      int amount,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08), // Slightly more visible
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Rank number
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1F2937),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF00D4FF).withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                '$position',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Donor details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    location,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Amount
          Text(
            '₹${_formatAmount(amount)}',
            style: const TextStyle(
              color: Color(0xFF00D4FF),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------ TRANSACTIONS LIST ------------------
  Widget _buildTransactionsList(double screenHeight) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transactions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('transaction')
                  .where('status', isEqualTo: 'active')
                  .orderBy('time', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFFBBF24),
                      ),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Error loading transactions',
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                }

                final transactions = snapshot.data?.docs ?? [];
                if (transactions.isEmpty) {
                  return const Center(
                    child: Text(
                      'No transactions yet',
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final data = transactions[index].data();
                    final name = (data['name'] ?? '').toString();
                    final place = (data['place'] ?? '').toString();
                    final amount = _parseAmount(data['amount']);
                    final type = (data['type'] ?? 'GPay').toString(); // Get transaction type

                    return _buildTransactionItem(name, place, amount, type);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(String name, String location, int amount, String type) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Transaction type icon
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: type == 'GPay' ? Colors.blue.withOpacity(0.2) : Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              type == 'GPay' ? Icons.phone_android : Icons.money,
              size: 16,
              color: type == 'GPay' ? Colors.blue : Colors.green,
            ),
          ),

          const SizedBox(width: 12),

          // Left side: name + location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.isNotEmpty ? name : 'Anonymous',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    location,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Right side: amount
          Text(
            '₹${_formatAmount(amount)}',
            style: const TextStyle(
              color: Color(0xFF00D4FF),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------ BOTTOM BANNER ------------------
  Widget _buildBottomBanner(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('BALANCE') // Updated collection name
          .doc('BALANCE') // Updated document name
          .snapshots(),

      builder: (context, balanceSnap) {
        if (!balanceSnap.hasData) {
          return const SizedBox.shrink();
        }

        final balanceData = balanceSnap.data!.data();
        final bank = _parseAmount(balanceData?['BANK']);
        final cash = _parseAmount(balanceData?['CASH']);

        return Row(
          children: [
            const SizedBox(width: 10),

            // 🏦 Federal Bank card
            Expanded(
              child: _balanceCard(
                amount: bank,
                label: "Federal Bank",
                icon: Icons.account_balance,
                gradient: const LinearGradient(
                  colors: [Color(0xFF003362), Color(0xFF100C0D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                iconColor: Colors.blue,
              ),
            ),

            const SizedBox(width: 5),

            // 💵 Cash Balance card (now from direct balance, not transaction sum)
            Expanded(
              child: _balanceCard(
                amount: cash,
                label: "Cash Balance",
                icon: Icons.account_balance_wallet,
                gradient: const LinearGradient(
                  colors: [Color(0xFF722400), Color(0xFF100C0D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                iconColor: Colors.red,
              ),
            ),

            const SizedBox(width: 5),
            const Image(image: AssetImage('assets/logo.png')),
          ],
        );
      },
    );
  }

  Widget _balanceCard({
    required int amount,
    required String label,
    required IconData icon,
    required LinearGradient gradient,
    required Color iconColor,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 580,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 4),
                Container(
                  height: 70,
                  width: 500,
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 30,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x08FFFFFF),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text(
                      '₹${_formatAmount(amount)}',
                      style: const TextStyle(
                        color: Color(0xFFFCFF44),
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -8,
          left: -8,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 20,
            child: Icon(icon, color: iconColor, size: 22),
          ),
        ),
      ],
    );
  }

  // ------------------ HELPERS ------------------
  static int _parseAmount(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is String) {
      final cleaned = v.replaceAll(RegExp(r'[^\d.]'), '');
      return int.tryParse(cleaned.split('.')[0]) ?? 0;
    }
    return 0;
  }

  static String _formatAmount(int amount) {
    if (amount == 0) return '0';

    final s = amount.toString();
    if (s.length <= 3) return s;

    // Indian numbering system: last 3 digits, then groups of 2
    final last3 = s.substring(s.length - 3);
    String rest = s.substring(0, s.length - 3);

    // Add commas every 2 digits from right to left
    rest = rest
        .split('')
        .reversed
        .join()
        .replaceAllMapped(RegExp(r'(\d{2})'), (match) => '${match.group(1)},')
        .split('')
        .reversed
        .join();

    // Remove leading comma if exists
    if (rest.startsWith(',')) {
      rest = rest.substring(1);
    }

    return '$rest,$last3';
  }
}