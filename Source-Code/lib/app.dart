import 'package:material_ui/material_ui.dart';

import 'providers/payment_controller.dart';
import 'providers/purchase_book_controller.dart';
import 'providers/return_controller.dart';
import 'providers/warranty_controller.dart';
import 'screens/add_purchase_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/record_book_screen.dart';
import 'screens/summary_screen.dart';
import 'theme/app_theme.dart';

class BuyLogApp extends StatefulWidget {
  const BuyLogApp({super.key});

  @override
  State<BuyLogApp> createState() => _BuyLogAppState();
}

class _BuyLogAppState extends State<BuyLogApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late final PurchaseBookController _controller;
  late final WarrantyController _warrantyController;
  late final ReturnController _returnController;
  late final PaymentController _paymentController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PurchaseBookController()..loadRecords();
    _warrantyController = WarrantyController()..loadRecords();
    _returnController = ReturnController()..loadRecords();
    _paymentController = PaymentController()..loadRecords();
  }

  @override
  void dispose() {
    _controller.dispose();
    _warrantyController.dispose();
    _returnController.dispose();
    _paymentController.dispose();
    super.dispose();
  }

  void _openTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        controller: _controller,
        warrantyController: _warrantyController,
        returnController: _returnController,
        paymentController: _paymentController,
        onAddPurchase: () => _openTab(2),
        onViewRecords: () => _openTab(1),
      ),
      RecordBookScreen(
        controller: _controller,
        onAddPressed: () => _openTab(2),
      ),
      AddPurchaseScreen(
        controller: _controller,
        onSaved: () => _openTab(1),
      ),
      SummaryScreen(
        controller: _controller,
        warrantyController: _warrantyController,
        returnController: _returnController,
        paymentController: _paymentController,
      ),
    ];

    return MaterialApp(
      title: 'BuyLog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _openTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Records',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Summary',
            ),
          ],
        ),
      ),
    );
  }
}
