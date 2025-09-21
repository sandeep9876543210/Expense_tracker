import 'package:expense_tracker/presentation/pages/PinLockScreen.dart';
import 'package:expense_tracker/presentation/pages/add_transaction_page.dart';
import 'package:expense_tracker/presentation/pages/summary_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/blocs/transaction/transaction_bloc.dart';
import 'presentation/pages/home_page.dart';

void main() {
  runApp(BlocProvider(
    create: (context) => TransactionBloc(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const PinLockScreen(),
        '/home': (context) => const HomePage(),
        "/addTransaction": (_) => const AddTransactionPage(),
        "/summary": (_) => const SummaryPage(),
      },
    ),
  ));
}
