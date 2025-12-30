import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../db/transaction_db.dart';
import '../models/transaction_model.dart';

class InsightChart extends StatefulWidget {
  const InsightChart({super.key});

  @override
  InsightChartState createState() => InsightChartState();
}

class InsightChartState extends State<InsightChart> {
  Map<String, double> pengeluaranPerKategori = {};
  double totalPengeluaran = 0;
  String topCategory = '';
  double topPercentage = 0;
  String selectedCategory = '';

  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  /// Warna tetap per kategori agar konsisten
  final List<Color> colors = [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.cyan,
    Colors.pink,
    Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final allTransactions = await TransactionDB.instance.getAllTransactions();
    final pengeluaran = allTransactions.where((t) => !t.isPemasukan).toList();

    final Map<String, double> perKategori = {};
    for (var t in pengeluaran) {
      perKategori[t.category] = (perKategori[t.category] ?? 0) + t.nominal;
    }

    final total = perKategori.values.fold(0.0, (a, b) => a + b);

    String kategoriTeratas = '';
    double nilaiTertinggi = 0;
    if (perKategori.isNotEmpty) {
      final topEntry = perKategori.entries.reduce((a, b) => a.value > b.value ? a : b);
      kategoriTeratas = topEntry.key;
      nilaiTertinggi = topEntry.value;
    }

    setState(() {
      pengeluaranPerKategori = perKategori;
      totalPengeluaran = total;
      topCategory = kategoriTeratas;
      topPercentage = total > 0 ? (nilaiTertinggi / total) * 100 : 0;
      selectedCategory = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pengeluaranPerKategori.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        alignment: Alignment.center,
        child: const Text(
          "Belum ada data pengeluaran untuk ditampilkan.",
          style: TextStyle(fontSize: 15, color: Colors.black54),
        ),
      );
    }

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Insight Pengeluaran",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0194F3),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 18),

          AspectRatio(
            aspectRatio: 1.4,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 55,
                borderData: FlBorderData(show: false),
                sections: _generateSections(),
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      setState(() => selectedCategory = '');
                      return;
                    }

                    final index = response.touchedSection!.touchedSectionIndex;
                    final category =
                        pengeluaranPerKategori.keys.elementAt(index);
                    setState(() => selectedCategory = category);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          _buildCategoryList(),
          const Divider(thickness: 1.2, height: 28),

          _buildInsightSection(),
        ],
      ),
    );
  }

  List<PieChartSectionData> _generateSections() {
    if (totalPengeluaran == 0) return [];

    int i = 0;
    return pengeluaranPerKategori.entries.map((e) {
      final persen = (e.value / totalPengeluaran) * 100;
      final isSelected = e.key == selectedCategory;

      return PieChartSectionData(
        color: colors[i++ % colors.length],
        value: e.value,
        title: "${persen.toStringAsFixed(1)}%",
        radius: isSelected ? 70 : 55,
        titleStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isSelected ? 16 : 13,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildCategoryList() {
    int i = 0;
    return Column(
      children: pengeluaranPerKategori.entries.map((e) {
        final persen = totalPengeluaran == 0
            ? 0
            : (e.value / totalPengeluaran * 100).toDouble();
        final warna = colors[i++ % colors.length];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            onTap: () => setState(() => selectedCategory = e.key),
            leading: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: warna,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
            ),
            title: Text(
              e.key,
              style: TextStyle(
                fontWeight: e.key == selectedCategory
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: e.key == selectedCategory
                    ? const Color(0xFF0194F3)
                    : Colors.black87,
                fontSize: 15,
              ),
            ),
            trailing: Text(
              "${persen.toStringAsFixed(1)}% (${formatter.format(e.value)})",
              style: TextStyle(
                color: e.key == selectedCategory
                    ? const Color(0xFF0194F3)
                    : Colors.black54,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInsightSection() {
    final kategori = selectedCategory.isNotEmpty ? selectedCategory : topCategory;
    final nominal = pengeluaranPerKategori[kategori] ?? 0;
    final persen =
        totalPengeluaran == 0 ? 0 : (nominal / totalPengeluaran * 100).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB3E5FC)),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(fontSize: 15, color: Colors.black87),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "📊 Analisis:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              "Kategori pengeluaran terbesar saat ini adalah *$topCategory* (${topPercentage.toStringAsFixed(1)}% dari total).",
            ),
            const SizedBox(height: 12),

            const Text(
              "💡 Insight:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              selectedCategory.isNotEmpty
                  ? "Pengeluaran di kategori *$kategori* mencapai ${persen.toStringAsFixed(1)}% dari total pengeluaran."
                  : "Pengeluaran terbesarmu saat ini adalah *$topCategory*, sebesar ${topPercentage.toStringAsFixed(1)}% dari total pengeluaranmu.",
            ),
            const SizedBox(height: 12),

            const Text(
              "🎯 Rekomendasi:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              "Pertimbangkan untuk mengurangi pengeluaran di kategori *$kategori* sekitar ${(persen / 2).toStringAsFixed(1)}%. "
              "Langkah kecil ini bisa menghemat sekitar ${formatter.format(totalPengeluaran * (persen / 200))} setiap bulannya.",
            ),
          ],
        ),
      ),
    );
  }
}
