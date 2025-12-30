import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/transaction_db.dart';
import '../models/transaction_model.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../utils/receipt_parser.dart';



class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  File? _selectedImage;
String? _ocrResult;

  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isPemasukan = false;
  String _selectedCategory = 'Kebutuhan';

  final List<String> _categories = [
    'Kebutuhan',
    'Makanan',
    'Transportasi',
    'Hiburan',
    'Investasi',
    'Belanja',
    'Lainnya'
  ];

  @override
  void dispose() {
    _nominalController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          time?.hour ?? _selectedDate.hour,
          time?.minute ?? _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final nominal = double.tryParse(
          _nominalController.text.replaceAll(',', '').replaceAll('.', ''),
        ) ??
        double.parse(_nominalController.text);

    final transaksi = TransactionModel(
      nominal: nominal,
      isPemasukan: _isPemasukan,
      tanggal: _selectedDate,
      category: _isPemasukan ? 'Pemasukan' : _selectedCategory,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      receiptPath: null,
    );

    await TransactionDB.instance.insertTransaction(transaksi);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

Future<void> _pickImage() async {
  try {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile == null) return;

    setState(() {
      _selectedImage = File(pickedFile.path);
      _ocrResult = 'Membaca teks...';
    });

    // Gunakan ML Kit
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(pickedFile.path);
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
    await textRecognizer.close();

    final rawText = recognizedText.text;

    // Parsing otomatis dari teks
    final parsed = ReceiptParser.parse(rawText);

    setState(() {
      _ocrResult = rawText.isNotEmpty ? rawText : 'Tidak ada teks terbaca.';
      if (parsed.total != null) {
        _nominalController.text = parsed.total!.toStringAsFixed(0);
      }
      if (parsed.storeName != null) {
        _noteController.text = parsed.storeName!;
      }
      if (parsed.date != null) {
        _selectedDate = parsed.date!;
      }
    });
  } catch (e) {
    setState(() {
      _ocrResult = 'Gagal membaca teks: $e';
    });
  }
}



  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMM yyyy, HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Transaksi'),
        backgroundColor: const Color(0xFF0194F3),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Jenis Transaksi",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ToggleButtons(
                isSelected: [_isPemasukan, !_isPemasukan],
                onPressed: (i) {
                  setState(() => _isPemasukan = i == 0);
                },
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey[600],
                selectedColor: Colors.white,
                fillColor:
                    _isPemasukan ? Color(0xFF0194F3) : const Color(0xFF0194F3),
                constraints:
                    const BoxConstraints(minHeight: 40, minWidth: 120),
                children: const [
                  Text('Pemasukan'),
                  Text('Pengeluaran'),
                ],
              ),
              const SizedBox(height: 20),

              // NOMINAL
              TextFormField(
                controller: _nominalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Masukkan nominal';
                  if (double.tryParse(v.replaceAll(',', '').replaceAll('.', '')) ==
                          null &&
                      double.tryParse(v) == null) {
                    return 'Nominal tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // KATEGORI (hanya muncul jika pengeluaran)
              if (!_isPemasukan) ...[
                const Text(
                  "Kategori",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCategory = v);
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // CATATAN
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              // TANGGAL & WAKTU
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Tanggal & Waktu',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  df.format(_selectedDate),
                  style: const TextStyle(fontSize: 15),
                ),
                trailing: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: const Text('Ubah'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0194F3),
                    side: const BorderSide(color: Color(0xFF0194F3)),
                  ),
                  onPressed: _pickDate,
                ),
              ),

              const SizedBox(height: 20),

// 📸 STRUK (opsional)
const Text(
  "Struk (Opsional)",
  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
),
const SizedBox(height: 8),
ListTile(
  contentPadding: EdgeInsets.zero,
  title: _selectedImage == null
      ? const Text('Belum ada foto struk')
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                _selectedImage!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            if (_ocrResult != null)
              Text(
                'Teks Terbaca:\n$_ocrResult',
                style: const TextStyle(
                    fontSize: 13, color: Colors.black87, height: 1.4),
              ),
          ],
        ),
  trailing: ElevatedButton.icon(
    onPressed: _pickImage,
    icon: const Icon(Icons.camera_alt, color: Colors.white),
    label: const Text('Ambil Foto'),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF0194F3),
    ),
  ),
),

const SizedBox(height: 30),


              // TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0194F3),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    'Simpan Transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
