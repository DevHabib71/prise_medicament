import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'appointments_screen.dart';
import 'common.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'medications_screen.dart';
import 'settings_screen.dart';
import 'stock_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l = context.l10n;
    final lowStock = state.medications.where((m) => m.lowStock).length;

    return Scaffold(
      appBar: AppBar(
        title: PopupMenuButton<int>(
          onSelected: state.selectProfile,
          itemBuilder: (_) => [
            for (final p in state.profiles)
              PopupMenuItem(value: p.id, child: Text(p.name)),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  state.profile?.name ?? l.appTitle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: l.appointments,
            icon: const Icon(Icons.event),
            onPressed: () => _open(const AppointmentsScreen()),
          ),
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings),
            onPressed: () => _open(const SettingsScreen()),
          ),
        ],
      ),
      body: switch (_tab) {
        0 => const DashboardScreen(),
        1 => const MedicationsScreen(),
        2 => const HistoryScreen(),
        _ => const StockScreen(),
      },
      floatingActionButton: _tab > 1
          ? null
          : FloatingActionButton.extended(
              onPressed: () => openMedicationForm(context),
              icon: const Icon(Icons.add),
              label: Text(l.add),
            ),
      // Les libellés de la barre ne grandissent que modérément pour ne pas
      // être coupés.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1,
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.today),
              label: l.tabToday,
            ),
            NavigationDestination(
              icon: const Icon(Icons.medication),
              label: l.tabMeds,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart),
              label: l.tabHistory,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: lowStock > 0,
                label: Text('$lowStock'),
                child: const Icon(Icons.inventory_2),
              ),
              label: l.tabStock,
            ),
          ],
        ),
      ),
    );
  }
}
