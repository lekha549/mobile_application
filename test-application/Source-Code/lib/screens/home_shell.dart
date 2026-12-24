import 'package:flutter/material.dart';

import '../data/stocka_controller.dart';
import 'activity_screen.dart';
import 'guidance_screen.dart';
import 'inventory_screen.dart';
import 'status_screen.dart';

/// Top-level 4-tab Material 3 navigation shell for Stocka.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final StockaController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  bool _inventoryAttentionOnly = false;
  int _inventoryFilterVersion = 0;

  void _openInventory({bool attentionOnly = false}) {
    setState(() {
      _currentIndex = 1;
      _inventoryAttentionOnly = attentionOnly;
      _inventoryFilterVersion++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      StatusScreen(
        controller: widget.controller,
        onNavigateToInventory: _openInventory,
        onNavigateToGuidance: () => setState(() => _currentIndex = 2),
        onNavigateToActivity: () => setState(() => _currentIndex = 3),
      ),
      InventoryScreen(
        controller: widget.controller,
        initialAttentionOnly: _inventoryAttentionOnly,
        filterVersion: _inventoryFilterVersion,
      ),
      GuidanceScreen(controller: widget.controller),
      ActivityScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final alerts = widget.controller.attentionCount;
          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Status',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: alerts > 0,
                  label: Text('$alerts'),
                  child: const Icon(Icons.inventory_2_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: alerts > 0,
                  label: Text('$alerts'),
                  child: const Icon(Icons.inventory_2),
                ),
                label: 'Inventory',
              ),
              const NavigationDestination(
                icon: Icon(Icons.shield_outlined),
                selectedIcon: Icon(Icons.shield),
                label: 'Guidance',
              ),
              const NavigationDestination(
                icon: Icon(Icons.history_outlined),
                selectedIcon: Icon(Icons.history),
                label: 'Activity',
              ),
            ],
          );
        },
      ),
    );
  }
}
