import 'package:flutter/material.dart';

import '../../widgets/enalisis_logo.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/trade_history_screen.dart';
import '../logs/trade_logs_screen.dart';
import '../onboarding/api_setup_screen.dart';
import '../positions/positions_screen.dart';
import '../wallet/wallet_screen.dart';
import 'widgets/pill_nav_bar.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _titles = ['Dashboard', 'Positions', 'Trade Logs', 'History', 'Wallet'];

  static const _screens = [
    DashboardScreen(),
    PositionsScreen(),
    TradeLogsScreen(),
    TradeHistoryScreen(),
    WalletScreen(),
  ];

  static const _navItems = [
    PillNavItem(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded, label: 'Dashboard'),
    PillNavItem(icon: Icons.pie_chart_outline_rounded, selectedIcon: Icons.pie_chart_rounded, label: 'Positions'),
    PillNavItem(icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long_rounded, label: 'Logs'),
    PillNavItem(icon: Icons.history_rounded, selectedIcon: Icons.history_rounded, label: 'History'),
    PillNavItem(icon: Icons.account_balance_wallet_outlined, selectedIcon: Icons.account_balance_wallet_rounded, label: 'Wallet'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _index == 0
            ? const EnalisisWordmark(fontSize: 20)
            : Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'API & Security',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ApiSetupScreen(isFirstRun: false)),
            ),
          ),
        ],
      ),
      extendBody: true,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: PillNavBar(
        items: _navItems,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
