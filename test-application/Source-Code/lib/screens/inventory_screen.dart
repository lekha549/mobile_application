import 'package:flutter/material.dart';

import '../data/stocka_controller.dart';
import '../models/supply_item.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/stock_movement_dialogs.dart';
import '../widgets/supply_item_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Searchable, filterable, and sortable list of community supply records.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    super.key,
    required this.controller,
    this.initialAttentionOnly = false,
    this.filterVersion = 0,
  });

  final StockaController controller;
  final bool initialAttentionOnly;
  final int filterVersion;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  SupplyCategory? _selectedCategory;
  StockStatus? _selectedStatus;
  bool _attentionOnly = false;
  InventorySortOption _sortOption = InventorySortOption.urgency;

  @override
  void initState() {
    super.initState();
    _attentionOnly = widget.initialAttentionOnly;
  }

  @override
  void didUpdateWidget(covariant InventoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filterVersion != widget.filterVersion) {
      setState(() {
        _attentionOnly = widget.initialAttentionOnly;
        if (_attentionOnly) {
          _selectedCategory = null;
          _selectedStatus = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedStatus = null;
      _attentionOnly = false;
      _sortOption = InventorySortOption.urgency;
    });
  }

  Future<void> _showSortSheet() async {
    final chosen = await showModalBottomSheet<InventorySortOption>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    'Sort Supplies',
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                ...InventorySortOption.values.map((option) {
                  final selected = option == _sortOption;
                  return ListTile(
                    leading: Icon(
                      option.icon,
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    title: Text(
                      option.label,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.normal,
                        color: selected ? colorScheme.primary : null,
                      ),
                    ),
                    trailing: selected
                        ? Icon(Icons.check, color: colorScheme.primary)
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _sortOption = chosen);
    }
  }

  Future<void> _showStatusSheet() async {
    final chosen = await showModalBottomSheet<(bool, StockStatus?)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    'Filter by Stock Status',
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.all_inclusive),
                  title: const Text('All statuses'),
                  trailing: _selectedStatus == null
                      ? Icon(Icons.check, color: colorScheme.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop((true, null)),
                ),
                ...StockStatus.values.map((status) {
                  final selected = status == _selectedStatus;
                  return ListTile(
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    title: Text(status.label),
                    trailing: Text(
                      '${widget.controller.countByStatus(status)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onTap: () => Navigator.of(sheetContext).pop((true, status)),
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && chosen.$1 && mounted) {
      setState(() {
        _selectedStatus = chosen.$2;
        if (_selectedStatus != null) _attentionOnly = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final totalCount = widget.controller.items.length;
        final filtered = widget.controller.filterItems(
          query: _searchController.text,
          category: _selectedCategory,
          status: _selectedStatus,
          attentionOnly: _attentionOnly,
          sortBy: _sortOption,
        );
        final hasFilters = _selectedCategory != null ||
            _selectedStatus != null ||
            _attentionOnly ||
            _searchController.text.trim().isNotEmpty;
        final hasCustomState =
            hasFilters || _sortOption != InventorySortOption.urgency;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Supply Inventory'),
            actions: [
              IconButton(
                tooltip: 'Sort supplies',
                icon: const Icon(Icons.sort),
                onPressed: _showSortSheet,
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => SettingsSheet.show(context, widget.controller),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ItemFormScreen(controller: widget.controller),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Supply'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search name, location, status, or notes...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.sort, size: 16),
                        label: Text('Sort: ${_sortOption.label}'),
                        onPressed: _showSortSheet,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: const Icon(Icons.filter_list, size: 16),
                        label: Text(
                          _selectedStatus == null
                              ? 'Status'
                              : _selectedStatus!.label,
                        ),
                        selected: _selectedStatus != null,
                        onSelected: (_) => _showStatusSheet(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          'Needs attention (${widget.controller.attentionCount})',
                        ),
                        selected: _attentionOnly,
                        onSelected: (selected) {
                          setState(() {
                            _attentionOnly = selected;
                            if (selected) _selectedStatus = null;
                          });
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Categories'),
                        selected: _selectedCategory == null,
                        onSelected: (_) {
                          setState(() => _selectedCategory = null);
                        },
                      ),
                    ),
                    ...SupplyCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(category.icon, size: 16),
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (selected) {
                            setState(
                              () => _selectedCategory =
                                  selected ? category : null,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 12, 4),
                child: Row(
                  children: [
                    Text(
                      'Showing ${filtered.length} of $totalCount supplies',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (hasCustomState)
                      TextButton.icon(
                        onPressed: _clearFilters,
                        icon:
                            const Icon(Icons.filter_alt_off_outlined, size: 16),
                        label: const Text('Reset'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: hasFilters
                            ? Icons.filter_alt_off_outlined
                            : Icons.inventory_2_outlined,
                        title: hasFilters
                            ? 'No matching supplies'
                            : 'Inventory is empty',
                        message: hasFilters
                            ? 'Try adjusting your search or filter chips.'
                            : 'Add essential water, food, first-aid, and '
                                'lighting records to get started.',
                        actionLabel:
                            hasFilters ? 'Clear filters' : 'Add supply',
                        onAction: hasFilters
                            ? _clearFilters
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ItemFormScreen(
                                      controller: widget.controller,
                                    ),
                                  ),
                                );
                              },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return SupplyItemCard(
                            item: item,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ItemDetailScreen(
                                    controller: widget.controller,
                                    itemId: item.id,
                                  ),
                                ),
                              );
                            },
                            onDecrement: () =>
                                widget.controller.useStock(item.id, 1),
                            onIncrement: () =>
                                widget.controller.receiveStock(item.id, 1),
                            onAction: (action) {
                              switch (action) {
                                case SupplyCardAction.edit:
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ItemFormScreen(
                                        controller: widget.controller,
                                        existingItem: item,
                                      ),
                                    ),
                                  );
                                case SupplyCardAction.receive:
                                  StockMovementDialogs.showReceive(
                                    context,
                                    widget.controller,
                                    item,
                                  );
                                case SupplyCardAction.use:
                                  StockMovementDialogs.showUse(
                                    context,
                                    widget.controller,
                                    item,
                                  );
                                case SupplyCardAction.move:
                                  StockMovementDialogs.showMove(
                                    context,
                                    widget.controller,
                                    item,
                                  );
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
