import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shiju_charity_app/rashikh/rashik_homepage.dart';
import 'package:shiju_charity_app/rashikh/rashik_transactionprovider.dart';
import 'package:shiju_charity_app/rashikh/rashikhcharity_tvapp.dart';
import 'package:shiju_charity_app/shiju/home_page.dart';
import 'package:shiju_charity_app/shiju/recipt_page.dart';
import 'package:shiju_charity_app/shiju/shijucharity_tvapp.dart';
import 'package:shiju_charity_app/shiju/transact.dart';
import 'login_page.dart';
import 'shiju/firebase_options.dart';
import 'shiju/transaction_provider.dart';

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
        ChangeNotifierProvider(create: (_) => RashikTransactionProvider()),
        ChangeNotifierProvider(create: (_) => RashikBankBalanceProvider()),
      ],
      child: MaterialApp(
        title: 'Rashik App',
        theme: ThemeData(primarySwatch: Colors.teal),
        debugShowCheckedModeBanner: false,
        // home: TransactionScreen2(),
        // home: ShijuCharityTVPage(),
        home: RashikhCharityTvApp(),
        // home: ReceiptOverlay(name: 'Sainudheen maqdoomi', amount: 10000,),
        // home: RashikHomePage(),
        // home: LoginPage(),
      ),
    );
  }
}
