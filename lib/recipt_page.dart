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
  ReceiptOverlay({super.key});

  final ScreenshotController screenshotController = ScreenshotController();

  Future<void> _shareReceipt(BuildContext context) async {
    try {
      final imageBytes = await screenshotController.capture();
      if (imageBytes == null) {
        throw Exception('Failed to capture screenshot');
      }

      final provider = Provider.of<TransactionProvider>(context, listen: false);
      final name = provider.latestName;
      final amount = provider.latestAmount;

      // ✅ Print sharing details
      debugPrint('📤 Sharing Receipt:');
      debugPrint('👤 Name: $name');
      debugPrint('💰 Amount: ₹${_formatAmount(amount)}');

      if (kIsWeb) {
        final canvas =
            html.document.createElement('canvas') as html.CanvasElement;
        final ctx = canvas.getContext('2d') as html.CanvasRenderingContext2D;
        final img = html.document.createElement('img') as html.ImageElement;
        img.src = 'data:image/png;base64,${base64Encode(imageBytes)}';

        await img.onLoad.first;
        canvas.width = img.width;
        canvas.height = img.height;
        ctx.drawImage(img, 0, 0);

        final url = canvas.toDataUrl('image/png');
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = url
          ..download = 'receipt.png'
          ..style.display = 'none';
        html.document.body?.append(anchor);
        anchor.click();
        anchor.remove();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Receipt downloaded')));
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/receipt.png').create();
        await file.writeAsBytes(imageBytes);

        await Share.shareXFiles([
          XFile(file.path),
        ], text: 'Receipt from Shiju Charity for $name');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error sharing receipt: $e')));
      }
      debugPrint('❌ Error while sharing: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isWideScreen = screenSize.width > 600;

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
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          final name = provider.latestName;
          final amount = provider.latestAmount;

          if (name.isEmpty || amount == 0) {
            return Center(
              child: Text(
                "No recent transaction",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: isWideScreen ? 18 : 16,
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final maxHeight = constraints.maxHeight;
              final imageWidth = maxWidth * (isWideScreen ? 0.6 : 0.9);
              final imageAspectRatio =
                  3 / 4; // Based on the provided receipt image
              final imageHeight = imageWidth / imageAspectRatio;

              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Screenshot(
                        controller: screenshotController,
                        child: Container(
                          color: Colors.white,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                'assets/Receipt ...jpg',
                                width: imageWidth,
                                height: imageHeight,
                                fit: BoxFit.contain,
                              ),
                              Positioned(
                                top: imageHeight * 0.3,
                                left: imageWidth * 0.1,
                                right: imageWidth * 0.1,
                                child: Text(
                                  name,
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.poppins(
                                    fontSize: isWideScreen ? 18 : 15,
                                    color: Colors.black,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Positioned(
                                top: 110,
                                bottom: 0,
                                left: 0,
                                right: 200,
                                child: Center(
                                  child: Text(
                                    "₹${_formatAmount(amount)}",
                                    style: GoogleFonts.poppins(
                                      fontSize: isWideScreen ? 30 : 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWideScreen ? 64.0 : 48.0,
                      vertical: isWideScreen ? 32.0 : 24.0,
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                        minimumSize: Size(maxWidth * 0.5, 50),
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
                  SizedBox(height: isWideScreen ? 30 : 20),
                ],
              );
            },
          );
        },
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
