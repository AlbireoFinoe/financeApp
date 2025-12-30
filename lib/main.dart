import 'package:flutter/material.dart';
import 'package:financeapp/pages/home.dart';
import 'db/transaction_db.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Jalankan sekali jika kamu menambah kolom baru seperti "tanggal"
  //await TransactionDB.instance.resetDatabase();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Budget',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0194F3)),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),
      home: const HomePage(),
    );
  }
}
