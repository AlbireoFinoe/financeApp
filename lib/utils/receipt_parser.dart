import 'package:intl/intl.dart';

class ParsedReceipt {
  final String? storeName;
  final DateTime? date;
  final double? total;
  final String? category;
  final String? description;

  ParsedReceipt({
    this.storeName,
    this.date,
    this.total,
    this.category,
    this.description,
  });

  // =============================
  // Tambahan: Analisis Otomatis
  // =============================
  String get analysis {
    if (total == null || total == 0) {
      return 'Belum ada data pengeluaran yang valid untuk dianalisis.';
    }

    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
    final nominal = formatter.format(total);
    final kategori = category ?? 'Lainnya';

    return 'Kategori pengeluaran saat ini adalah **$kategori** dengan total sebesar $nominal.';
  }

  String get insight {
    if (category == null) return 'Belum ada insight yang dapat ditampilkan.';

    switch (category) {
      case 'Makanan & Minuman':
        return 'Sebagian besar pengeluaranmu berasal dari makanan dan minuman. Coba batasi pembelian yang tidak perlu.';
      case 'Hiburan':
        return 'Pengeluaran hiburan cukup tinggi. Pertimbangkan untuk menyeimbangkan antara kebutuhan dan kesenangan.';
      case 'Transportasi':
        return 'Transportasi cukup menyita anggaran. Coba gunakan transportasi umum atau kendaraan hemat bahan bakar.';
      case 'Kebutuhan':
        return 'Pengeluaran untuk kebutuhan pokok masih dalam batas wajar.';
      case 'Belanja Online':
        return 'Belanja online sering kali impulsif. Pastikan hanya membeli barang yang benar-benar dibutuhkan.';
      case 'Kesehatan':
        return 'Pengeluaran kesehatan adalah investasi jangka panjang. Pertahankan gaya hidup sehat agar biaya bisa ditekan.';
      case 'Investasi':
        return 'Bagus! Pengeluaran ini termasuk produktif karena mengarah ke aset atau investasi jangka panjang.';
      default:
        return 'Pengeluaran ini termasuk kategori umum. Catat secara rutin agar analisis keuangan makin akurat.';
    }
  }

  String get recommendation {
    if (total == null || total == 0) {
      return 'Tambahkan lebih banyak data transaksi untuk rekomendasi yang lebih akurat.';
    }

    switch (category) {
      case 'Makanan & Minuman':
        return 'Coba masak di rumah lebih sering untuk menekan biaya makan di luar.';
      case 'Hiburan':
        return 'Buat anggaran hiburan bulanan agar tidak melebihi batas.';
      case 'Transportasi':
        return 'Rencanakan perjalanan dan isi bahan bakar di SPBU dengan promo atau diskon.';
      case 'Kebutuhan':
        return 'Pertahankan pembelian kebutuhan pokok sesuai daftar belanja.';
      case 'Belanja Online':
        return 'Gunakan fitur wishlist untuk menunda pembelian dan menghindari impuls.';
      case 'Kesehatan':
        return 'Coba lakukan pencegahan dini dan asuransi agar biaya tidak membengkak.';
      case 'Investasi':
        return 'Pertahankan proporsi investasi, pastikan tetap seimbang dengan dana darurat.';
      default:
        return 'Catat transaksi secara rutin agar sistem bisa memberi rekomendasi lebih presisi.';
    }
  }

  @override
  String toString() {
    return 'ParsedReceipt(store: $storeName, date: $date, total: $total, category: $category, desc: $description)';
  }
}

class ReceiptParser {
  final String rawText;
  ReceiptParser(this.rawText);

  static ParsedReceipt parse(String text) => ReceiptParser(text).run();

  static const double _minPriceThreshold = 1000.0;

  ParsedReceipt run() {
    final lines = rawText
        .split('\n')
        .map((l) => l.replaceAll('\r', '').trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final store = _extractStoreName(lines);
    final date = _extractDate(text: rawText);
    final total = _extractTotal(lines, rawText);
    final category = _classifyCategory(rawText, store, lines);
    final description = _extractDescription(store, lines);

    return ParsedReceipt(
      storeName: store,
      date: date,
      total: total,
      category: category,
      description: description,
    );
  }

  String? _extractStoreName(List<String> lines) {
    if (lines.isEmpty) return null;
    for (var i = 0; i < (lines.length > 4 ? 4 : lines.length); i++) {
      final line = lines[i];
      final lower = line.toLowerCase();
      if (lower.contains(RegExp(r'[a-zA-Z]')) &&
          !lower.contains('tanggal') &&
          !lower.contains('no') &&
          !lower.contains('nota') &&
          !lower.contains('invoice')) {
        return _cleanStoreLine(line);
      }
    }
    return _cleanStoreLine(lines.first);
  }

  String _cleanStoreLine(String s) {
    return s.replaceAll(RegExp(r'[^0-9A-Za-z\-\.\,\s&]'), '').trim();
  }

  DateTime? _extractDate({required String text}) {
    final datePatterns = [
      RegExp(r'(\d{1,2}[\/\-\. ]\d{1,2}[\/\-\. ]\d{2,4})'),
      RegExp(r'(\d{4}[\/\-\. ]\d{1,2}[\/\-\. ]\d{1,2})'),
      RegExp(r'(\d{1,2}\s+[A-Za-z]{3,9}\s+\d{2,4})', caseSensitive: false),
    ];

    for (final p in datePatterns) {
      final m = p.firstMatch(text);
      if (m != null) {
        final raw = m.group(0)!.replaceAll('.', '/').replaceAll('-', '/').trim();
        final candidates = [
          'dd/MM/yyyy',
          'd/MM/yyyy',
          'dd/MM/yy',
          'yyyy/MM/dd',
          'dd MMM yyyy',
          'd MMM yyyy'
        ];
        for (final f in candidates) {
          try {
            return DateFormat(f).parseStrict(raw);
          } catch (_) {}
        }
        try {
          return DateTime.parse(m.group(0)!);
        } catch (_) {}
      }
    }
    return null;
  }

  double? _extractTotal(List<String> lines, String rawText) {
    final keyRegex = RegExp(
        r'(total|grand total|jumlah bayar|amount due|paid|total paid|payment)',
        caseSensitive: false);
    final bottomSliceStart = lines.length - 8 >= 0 ? lines.length - 8 : 0;
    final bottomLines = lines.sublist(bottomSliceStart);

    for (var i = bottomLines.length - 1; i >= 0; i--) {
      final line = bottomLines[i];
      final m = keyRegex.firstMatch(line);
      if (m != null) {
        final num = _findNumberInString(line);
        if (num != null && num >= _minPriceThreshold) return num;
      }
    }

    for (var i = lines.length - 1; i >= 0; i--) {
      final line = lines[i];
      final m = keyRegex.firstMatch(line);
      if (m != null) {
        final num = _findNumberInString(line);
        if (num != null && num >= _minPriceThreshold) return num;
      }
    }

    final halfIndex = (lines.length / 2).floor();
    final bottomText = lines.sublist(halfIndex).join(' ');
    final bottomNumbers =
        _extractAllNumbers(bottomText).where((n) => n >= _minPriceThreshold);
    if (bottomNumbers.isNotEmpty) {
      return bottomNumbers.reduce((a, b) => a > b ? a : b);
    }

    final allNumbers =
        _extractAllNumbers(rawText).where((n) => n >= _minPriceThreshold);
    if (allNumbers.isNotEmpty) {
      return allNumbers.reduce((a, b) => a > b ? a : b);
    }

    final anyNumbers = _extractAllNumbers(rawText);
    if (anyNumbers.isNotEmpty) {
      return anyNumbers.reduce((a, b) => a > b ? a : b);
    }

    return null;
  }

  double? _findNumberInString(String s) {
    final numRegex =
        RegExp(r'(\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{0,2})?|\d{2,5})');
    final matches = numRegex.allMatches(s).map((m) => m.group(0)!).toList();
    if (matches.isEmpty) return null;

    for (final m in matches.reversed) {
      final cleaned = m.replaceAll('.', '').replaceAll(',', '.');
      final val = double.tryParse(cleaned);
      if (val != null && val >= _minPriceThreshold) return val;
    }

    final vals = matches
        .map((m) => double.tryParse(m.replaceAll('.', '').replaceAll(',', '.')))
        .whereType<double>()
        .toList();
    if (vals.isEmpty) return null;
    return vals.reduce((a, b) => a > b ? a : b);
  }

  Iterable<double> _extractAllNumbers(String text) sync* {
    final numRegex =
        RegExp(r'(\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{0,2})?|\d{2,5})');
    for (final m in numRegex.allMatches(text)) {
      final cleaned = m.group(0)!.replaceAll('.', '').replaceAll(',', '.');
      final val = double.tryParse(cleaned);
      if (val != null) yield val;
    }
  }

  String _classifyCategory(String rawText, String? storeName, List<String> lines) {
    final text = rawText.toLowerCase();
    final store = storeName?.toLowerCase() ?? '';

    final Map<String, List<String>> keywords = {
      'Makanan & Minuman': ['kopi', 'coffee', 'cafe', 'resto', 'nasi', 'mie'],
      'Kebutuhan': ['indomaret', 'alfamart', 'supermarket'],
      'Belanja Online': ['shopee', 'tokopedia', 'lazada', 'blibli'],
      'Transportasi': ['pertamina', 'spbu', 'bensin', 'shell'],
      'Kesehatan': ['apotek', 'pharmacy', 'klinik', 'dokter'],
      'Hiburan': ['bioskop', 'netflix', 'game', 'playstation'],
      'Tagihan': ['pln', 'pdam', 'telkom', 'listrik', 'internet'],
      'Investasi': ['reksadana', 'saham', 'deposito', 'obligasi'],
    };

    final scores = <String, int>{};
    for (final cat in keywords.keys) scores[cat] = 0;

    for (final cat in keywords.keys) {
      for (final kw in keywords[cat]!) {
        if (store.contains(kw)) scores[cat] = scores[cat]! + 4;
        if (text.contains(kw)) scores[cat] = scores[cat]! + 2;
      }
    }

    final best = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (best.isEmpty || best.first.value == 0) return 'Lainnya';
    return best.first.key;
  }

  String _extractDescription(String? storeName, List<String> lines) {
    if (lines.isEmpty) return storeName != null ? 'Pembelian di $storeName' : 'Pembelian';
    final maxHeaderSearch = lines.length < 6 ? lines.length : 6;
    for (var i = 0; i < maxHeaderSearch; i++) {
      final l = lines[i];
      if (l.length > 3 &&
          l.length < 40 &&
          RegExp(r'[A-Za-z]').hasMatch(l) &&
          !RegExp(r'no nota|tanggal|kasir|total', caseSensitive: false).hasMatch(l)) {
        return 'Pembelian di ${storeName ?? 'toko'} - ${_shortenLine(l)}';
      }
    }
    return storeName != null ? 'Pembelian di $storeName' : 'Pembelian';
  }

  String _shortenLine(String s) {
    var out = s.replaceAll(RegExp(r'[^0-9A-Za-z\-\.\,\s&]'), '').trim();
    if (out.length > 40) out = out.substring(0, 37) + '...';
    return out;
  }
}
