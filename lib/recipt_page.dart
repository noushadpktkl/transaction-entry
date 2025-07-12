// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:universal_html/html.dart' as html;
//
// import 'transaction_provider.dart';
//
// class ReceiptOverlay extends StatelessWidget {
//   final String name;
//   final int amount;
//   final ScreenshotController screenshotController = ScreenshotController();
//
//   ReceiptOverlay({
//     super.key,
//     required this.name,
//     required this.amount,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final screenSize = MediaQuery.of(context).size;
//     final isWideScreen = screenSize.width > 500;
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         iconTheme: const IconThemeData(color: Colors.white),
//         backgroundColor: Colors.black,
//         title: Text(
//           "Receipt",
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             color: Colors.white,
//             fontSize: isWideScreen ? 24 : 20,
//           ),
//         ),
//       ),
//       body: name.isEmpty || amount == 0
//           ? Center(
//         child: Text(
//           "No recent transaction",
//           style: GoogleFonts.poppins(
//             color: Colors.white,
//             fontSize: isWideScreen ? 18 : 16,
//           ),
//         ),
//       )
//           : _buildReceiptContent(context, isWideScreen),
//     );
//   }
//
//   Widget _buildReceiptContent(BuildContext context, bool isWideScreen) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//
//         final maxWidth = constraints.maxWidth;
//         final maxHeight = constraints.maxHeight;
//         final imageWidth = maxWidth * (isWideScreen ? 0.6 : 0.9);
//         final imageAspectRatio = 3 / 4; // adjust if your image ratio differs
//         final imageHeight = imageWidth / imageAspectRatio;
//         final width = MediaQuery.sizeOf(context).width;
//         final containerWidth = isWideScreen ? 500.0 : width;
//         final aspectRatio = imageHeight / imageWidth;
//         final containerHeight = containerWidth * aspectRatio;
//
//         return Column(
//           children: [
//
//
//         Expanded(
//           child: Center(
//             child: Screenshot(
//               controller: screenshotController,
//               child: Container(
//                 width: containerWidth,
//                 height: 1000,
//                 decoration: BoxDecoration(
//                   image: DecorationImage(
//                     image: AssetImage('assets/Receipt ...jpg'),
//                     fit: BoxFit.cover, // removes padding around image
//                   ),
//                 ),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                      SizedBox(height: isWideScreen?193:203),
//                     Padding(
//                       padding:  EdgeInsets.only(left:isWideScreen?43:containerWidth*0.069),
//                       child: Text(
//                         name,
//                         textAlign: TextAlign.center,
//                         style: GoogleFonts.poppins(
//                           fontSize: 18,
//                           color: Colors.black,
//                           fontWeight: FontWeight.bold,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     SizedBox(height: isWideScreen?137:142),
//
//                     Padding(
//                       padding:  EdgeInsets.only(left:isWideScreen?62:containerWidth*0.1),
//                       child: Text(
//                         "₹${_formatAmount(amount)}",
//                         style: GoogleFonts.poppins(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                           shadows: [
//                             Shadow(
//                               color: Colors.black.withOpacity(0.5),
//                               offset: Offset(1, 1),
//                               blurRadius: 3,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//
//         Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: isWideScreen ? 64.0 : 48.0,
//                 vertical: isWideScreen ? 32.0 : 24.0,
//               ),
//               child: ElevatedButton.icon(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF00796B),
//                   minimumSize: Size(maxWidth * 0.5, 50),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                 ),
//                 icon: const Icon(Icons.share, color: Colors.white),
//                 label: Text(
//                   kIsWeb ? "Download Receipt" : "Share Receipt",
//                   style: GoogleFonts.poppins(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w500,
//                     fontSize: isWideScreen ? 16 : 14,
//                   ),
//                 ),
//                 onPressed: () => _shareReceipt(context),
//               ),
//             ),
//             SizedBox(height: isWideScreen ? 30 : 20),
//           ],
//         );
//       },
//     );
//   }
//
//   Future<void> _shareReceipt(BuildContext context) async {
//     try {
//       final imageBytes = await screenshotController.capture();
//       if (imageBytes == null) {
//         throw Exception('Failed to capture screenshot');
//       }
//
//       debugPrint('📤 Sharing Receipt:');
//       debugPrint('👤 Name: $name');
//       debugPrint('💰 Amount: ₹${_formatAmount(amount)}');
//
//       if (kIsWeb) {
//         final canvas = html.document.createElement('canvas') as html.CanvasElement;
//         final ctx = canvas.getContext('2d') as html.CanvasRenderingContext2D;
//         final img = html.document.createElement('img') as html.ImageElement;
//         img.src = 'data:image/png;base64,${base64Encode(imageBytes)}';
//
//         await img.onLoad.first;
//         canvas.width = img.width;
//         canvas.height = img.height;
//         ctx.drawImage(img, 0, 0);
//
//         final url = canvas.toDataUrl('image/png');
//         final anchor = html.document.createElement('a') as html.AnchorElement
//           ..href = url
//           ..download = 'receipt.png'
//           ..style.display = 'none';
//         html.document.body?.append(anchor);
//         anchor.click();
//         anchor.remove();
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Receipt downloaded')),
//         );
//       } else {
//         final tempDir = await getTemporaryDirectory();
//         final file = await File('${tempDir.path}/receipt.png').create();
//         await file.writeAsBytes(imageBytes);
//
//         await Share.shareXFiles(
//           [XFile(file.path)],
//           text: 'Receipt from Shiju Charity for $name',
//         );
//       }
//     } catch (e) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error sharing receipt: $e')),
//         );
//       }
//       debugPrint('❌ Error while sharing: $e');
//     }
//   }
//
//   String _formatAmount(int amount) {
//     String amountStr = amount.toString();
//     if (amountStr.length <= 3) return amountStr;
//     String lastThree = amountStr.substring(amountStr.length - 3);
//     String rest = amountStr.substring(0, amountStr.length - 3);
//     final indianRegex = RegExp(r'\B(?=(\d{2})+(?!\d))');
//     rest = rest.replaceAllMapped(indianRegex, (match) => ',${match.group(0)}');
//     return '$rest,$lastThree';
//   }
// }

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:universal_html/html.dart' as html;

import 'transaction_provider.dart';

class ReceiptOverlay extends StatelessWidget {
  final String name;
  final int amount;
  final ScreenshotController screenshotController = ScreenshotController();

  ReceiptOverlay({
    super.key,
    required this.name,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isWideScreen = screenSize.width > 500;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: Text(
          "Receipt",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: isWideScreen ? 24 : 20,
          ),
        ),
      ),
      body: name.isEmpty || amount == 0
          ? Center(
        child: Text(
          "No recent transaction",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: isWideScreen ? 18 : 16,
          ),
        ),
      )
          : SingleChildScrollView(
        child: _buildReceiptContent(context, isWideScreen),
      ),
    );
  }

  Widget _buildReceiptContent(BuildContext context, bool isWideScreen) {
    final width = MediaQuery.sizeOf(context).width;
    final containerWidth = isWideScreen ? 500.0 : width * 0.9;
    final aspectRatio = 3 / 4; // adjust based on your receipt image aspect ratio
    final containerHeight = containerWidth / aspectRatio;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Center(
            child: Screenshot(
              controller: screenshotController,
              child: Container(
                width: containerWidth,
                height: containerHeight,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/Receipt ...jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Name positioned
                    Positioned(
                      top: containerHeight * 0.315,
                      left: containerWidth * 0.05,
                      // right: containerWidth * 0.1,
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Amount positioned
                    Positioned(
                      top: containerHeight * 0.575,
                      left: containerWidth * 0.1,
                      child: Text(
                        "₹${_formatAmount(amount)}",
                        style: GoogleFonts.poppins(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.5),
                              offset: Offset(1, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isWideScreen ? 64 : 32),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00796B),
                minimumSize: Size(containerWidth * 0.6, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.share, color: Colors.white),
              label: Text(
                kIsWeb ? "Download Receipt" : "Share Receipt",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: isWideScreen ? 16 : 14,
                ),
              ),
              onPressed: () => _shareReceipt(context),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _shareReceipt(BuildContext context) async {
    try {
      final imageBytes = await screenshotController.capture();
      if (imageBytes == null) {
        throw Exception('Failed to capture screenshot');
      }

      if (kIsWeb) {
        final blob = html.Blob([imageBytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = url
          ..download = 'receipt.png'
          ..style.display = 'none';
        html.document.body?.append(anchor);
        anchor.click();
        anchor.remove();
        html.Url.revokeObjectUrl(url);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receipt downloaded')),
        );
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/receipt.png').create();
        await file.writeAsBytes(imageBytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Receipt from Shiju Charity for $name',
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing receipt: $e')),
        );
      }
    }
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

