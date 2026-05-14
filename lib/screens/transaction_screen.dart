import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../services/supabase_service.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final SupabaseService _service = SupabaseService();
  final ValueNotifier<List<Transaction>> _transactionsNotifier = ValueNotifier([]);
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<DateTimeRange?> _dateRangeNotifier = ValueNotifier(null);
  
  final List<SortConfig> _sortOptions = [
    SortConfig('date', false, 'Terbaru'),
    SortConfig('date', true, 'Terlama'),
    SortConfig('amount', true, 'Termurah'),
    SortConfig('amount', false, 'Termahal'),
  ];
  late final ValueNotifier<SortConfig> _currentSortNotifier = ValueNotifier(_sortOptions[0]);

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    _isLoadingNotifier.value = true;
    try {
      final data = await _service.getTransactions(
        startDate: _dateRangeNotifier.value?.start,
        endDate: _dateRangeNotifier.value?.end,
        sortBy: _currentSortNotifier.value.column,
        ascending: _currentSortNotifier.value.ascending,
      );
      _transactionsNotifier.value = data;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      initialDateRange: _dateRangeNotifier.value,
    );
    if (picked != null && picked != _dateRangeNotifier.value) {
      _dateRangeNotifier.value = picked;
      _fetchData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
          ),
          PopupMenuButton<SortConfig>(
            icon: const Icon(Icons.sort),
            onSelected: (config) {
              _currentSortNotifier.value = config;
              _fetchData();
            },
            itemBuilder: (context) => _sortOptions.map((opt) {
              return PopupMenuItem(
                value: opt,
                child: Text(opt.label),
              );
            }).toList(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: _dateRangeNotifier,
            builder: (context, range, _) {
              if (range == null) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(8.0),
                color: Colors.blue.withOpacity(0.1),
                child: Row(
                  children: [
                    const Icon(Icons.filter_alt, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Filter: ${DateFormat('dd MMM yyyy').format(range.start)} - ${DateFormat('dd MMM yyyy').format(range.end)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: () {
                        _dateRangeNotifier.value = null;
                        _fetchData();
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, _) {
                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ValueListenableBuilder(
                  valueListenable: _transactionsNotifier,
                  builder: (context, transactions, _) {
                    if (transactions.isEmpty) {
                      return const Center(child: Text('No transactions found.'));
                    }
                    return ListView.builder(
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final tx = transactions[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(tx.category[0].toUpperCase()),
                            ),
                            title: Text(tx.name),
                            subtitle: Text(DateFormat('dd MMMM yyyy').format(tx.date)),
                            trailing: Text(
                              _currencyFormat.format(tx.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
class SortConfig {
  final String column;
  final bool ascending;
  final String label;

  SortConfig(this.column, this.ascending, this.label);
}
