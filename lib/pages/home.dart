import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/transaction_db.dart';
import '../models/transaction_model.dart';
import 'add_transaction_page.dart';
import '../widgets/insight_chart.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<InsightChartState> _chartKey = GlobalKey<InsightChartState>();
 // ✅ Tambah ini

  List<TransactionModel> transactions = [];
  double totalPemasukan = 0;
  double totalPengeluaran = 0;

  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  /// ✅ Load data dari database + hitung total
  Future<void> _loadTransactions() async {
    final data = await TransactionDB.instance.getAllTransactions();

    final pemasukan = await TransactionDB.instance.sumTotal(pemasukan: true);
    final pengeluaran = await TransactionDB.instance.sumTotal(pemasukan: false);

    setState(() {
      transactions = data;
      totalPemasukan = pemasukan;
      totalPengeluaran = pengeluaran;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF0194F3),
        title: const Text(
          'Smart Budget',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadTransactions,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _saldoCard(),
            const SizedBox(height: 20),
            _summaryRow(),
            const SizedBox(height: 20),
            _tambahTransaksiButton(context),
            const SizedBox(height: 30),
            const SizedBox(height: 20),

            // ✅ Ganti ini
            InsightChart(key: _chartKey),

            const SizedBox(height: 30),
            const Text(
              "Riwayat Transaksi",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (transactions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text("Belum ada transaksi"),
                ),
              )
            else
              ...transactions.map(_transactionTile).toList(),
          ],
        ),
      ),
    );
  }

  /// ✅ Card saldo utama
  Widget _saldoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0194F3), Color(0xFF47B5FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saldo Saat Ini', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            formatter.format(totalPemasukan - totalPengeluaran),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Ringkasan pemasukan & pengeluaran
  Widget _summaryRow() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            title: 'Pemasukan',
            amount: totalPemasukan,
            color: Colors.green,
            icon: Icons.arrow_downward,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _summaryCard(
            title: 'Pengeluaran',
            amount: totalPengeluaran,
            color: Colors.red,
            icon: Icons.arrow_upward,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  formatter.format(amount),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Tombol tambah transaksi (diperbarui)
  Widget _tambahTransaksiButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0194F3),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionPage()),
          );

          if (added == true) {
            await _loadTransactions();
            _chartKey.currentState?.loadData(); // ✅ inilah kunci refresh chart
          }
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Tambah Transaksi",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  /// ✅ Tile daftar transaksi
  Widget _transactionTile(TransactionModel t) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: t.isPemasukan
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          child: Icon(
            t.isPemasukan ? Icons.arrow_downward : Icons.arrow_upward,
            color: t.isPemasukan ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          t.isPemasukan ? "Pemasukan" : "Pengeluaran",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${t.category} • ${DateFormat('dd MMM yyyy, HH:mm').format(t.tanggal)}",
        ),
        trailing: Text(
          formatter.format(t.nominal),
          style: TextStyle(
            color: t.isPemasukan ? Colors.green : Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
