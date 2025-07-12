import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shiju_charity_app/home_page.dart';
import 'package:shiju_charity_app/recipt_page.dart';
import 'package:shiju_charity_app/shijucharity_tvapp.dart';
import 'package:shiju_charity_app/transact.dart';
import 'firebase_options.dart';
import 'transaction_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => BankBalanceProvider()),
      ],
      child: MaterialApp(
        title: 'Shiju Charity',
        theme: ThemeData(primarySwatch: Colors.teal),
        debugShowCheckedModeBanner: false,
        // home: TransactionScreen2(),
        home: ShijuCharityTVPage(),
        // home: ReceiptOverlay(name: 'Sainudheen maqdoomi', amount: 10000,),
      ),
    );
  }
}
