import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:intl/intl.dart';
import '../utils/receipt_parser.dart'; // file parser yang tadi kita buat

class ScanReceiptPage extends StatefulWidget {
  const ScanReceiptPage({super.key});

  @override
  State<ScanReceiptPage> createState() => _ScanReceiptPageState();
}

class _ScanReceiptPageState extends State<ScanReceiptPage> {
  File? _image;
  String _scannedText = '';
  String? storeName;
  String? dateText;
  String? totalText;
  bool _loading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _scannedText = '';
      });
      await _processImage(_image!);
    }
  }

  Future<void> _processImage(File image) async {
    setState(() => _loading = true);
    final inputImage = InputImage.fromFile(image);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      final rawText = recognizedText.text;

      setState(() {
        _scannedText = rawText;
      });

      // Gunakan parser otomatis
      final parsed = ReceiptParser.parse(rawText);

      setState(() {
        storeName = parsed.storeName ?? 'Tidak ditemukan';
        dateText = parsed.date != null
            ? DateFormat('yyyy-MM-dd').format(parsed.date!)
            : 'Tidak ditemukan';
        totalText = parsed.total != null
            ? parsed.total!.toStringAsFixed(0)
            : 'Tidak ditemukan';
      });
    } catch (e) {
      debugPrint('Error OCR: $e');
    } finally {
      await textRecognizer.close();
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Struk'),
        backgroundColor: const Color(0xFF0194F3),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              _image == null
                  ? const Text('Belum ada gambar di-scan.')
                  : Image.file(_image!, height: 300),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: const Text('Ambil Gambar'),
                onPressed: _loading ? null : _pickImage,
              ),
              const SizedBox(height: 30),

              if (_loading) const CircularProgressIndicator(),

              if (!_loading && _scannedText.isNotEmpty) ...[
                const Text(
                  '📋 Hasil Deteksi:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('🛍️ Toko: $storeName'),
                Text('📅 Tanggal: $dateText'),
                Text('💰 Total: $totalText'),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Gunakan Data ke Transaksi'),
                  onPressed: () {
                    Navigator.pop(context, {
                      'store': storeName,
                      'date': dateText,
                      'total': totalText,
                    });
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
