import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction.dart';

class SupabaseService {
  static const String url = 'https://rbcgedbccbjqcfyxibbj.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJiY2dlZGJjY2JqcWNmeXhpYmJqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg3MzIxODEsImV4cCI6MjA5NDMwODE4MX0.tseorvQc1EdS0P9PigTs9LL80dXBok1U8QREJ0Ejdi0';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  final _supabase = Supabase.instance.client;

  Future<List<Transaction>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String sortBy = 'date',
    bool ascending = false,
  }) async {
    var query = _supabase.from('transactions').select();

    if (startDate != null) {
      query = query.gte('date', startDate.toIso8601String().split('T')[0]);
    }

    if (endDate != null) {
      query = query.lte('date', endDate.toIso8601String().split('T')[0]);
    }

    final response = await query.order(sortBy, ascending: ascending);
    
    return (response as List).map((json) => Transaction.fromJson(json)).toList();
  }
}
