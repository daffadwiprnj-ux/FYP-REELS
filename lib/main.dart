import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(
      home: FypPredictorApp(),
      debugShowCheckedModeBanner: false,
    ));

class FypPredictorApp extends StatefulWidget {
  const FypPredictorApp({super.key});
  @override
  State<FypPredictorApp> createState() => _FypPredictorAppState();
}

class _FypPredictorAppState extends State<FypPredictorApp> {
  final _nicheCtrl = TextEditingController();
  final _viewsCtrl = TextEditingController(text: "0");
  final _followersCtrl = TextEditingController(text: "0");
  String _platform = "Instagram Reels";
  bool _loading = false;
  Map<String, dynamic>? _hasil;

  final String apiUrl = "https://" "fypapi.daffadwiprnj.workers.dev";

  Future<void> _analisisKonten() async {
    if (_nicheCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Isi dulu niche atau topik kontenmu!")),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final res = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "niche": _nicheCtrl.text.trim(),
          "platform": _platform,
          "avgViews": int.tryParse(_viewsCtrl.text) ?? 0,
          "followers": int.tryParse(_followersCtrl.text) ?? 0,
        }),
      );

      if (res.statusCode == 200) {
        setState(() => _hasil = jsonDecode(res.body));
      } else {
        throw Exception("Server merespons kode ${res.statusCode}");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memproses: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _salinTeks(String teks) {
    Clipboard.setData(ClipboardData(text: teks));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Teks berhasil disalin!"), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("FYP & Hook Predictor AI", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _platform,
                      decoration: const InputDecoration(
                        labelText: "Platform Medsos",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.video_collection),
                      ),
                      items: ["Instagram Reels", "TikTok", "YouTube Shorts"]
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (val) => setState(() => _platform = val!),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nicheCtrl,
                      decoration: const InputDecoration(
                        labelText: "Niche / Topik (misal: Edukasi Lambung)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.topic),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _viewsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Rata-rata Views",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _followersCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Followers",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _analisisKonten,
                        icon: _loading
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.auto_awesome),
                        label: Text(_loading ? "Menganalisis..." : "Riset FYP & Hitung Estimasi", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_hasil != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.deepPurple.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("📊 Perkiraan Performa Nyata", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple)),
                      const Divider(),
                      _barisMetrik("👀 Perkiraan Views", _hasil!['estimasi']['views'].toString()),
                      _barisMetrik("❤️ Perkiraan Like", _hasil!['estimasi']['like'].toString()),
                      _barisMetrik("💬 Perkiraan Comment", _hasil!['estimasi']['comment'].toString()),
                      _barisMetrik("➕ Follow Baru", _hasil!['estimasi']['follow'].toString()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("🔥 5 Saran Hook Judul (Ketuk untuk Salin)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 10),
                      ...(_hasil!['hooks'] as List).map((h) => InkWell(
                            onTap: () => _salinTeks(h.toString()),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  Expanded(child: Text(h.toString())),
                                  const Icon(Icons.copy, size: 16, color: Colors.deepPurple),
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("🎯 Cara FYP & Alur Video", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(_hasil!['strategi_fyp'].toString(), style: const TextStyle(height: 1.4)),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Expanded(child: Text("📢 CTA Pemancing Interaksi", style: TextStyle(fontWeight: FontWeight.bold))),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 18, color: Colors.deepPurple),
                            onPressed: () => _salinTeks(_hasil!['cta_rekomendasi'].toString()),
                          )
                        ],
                      ),
                      Text(_hasil!['cta_rekomendasi'].toString(), style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _barisMetrik(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(nilai, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }
}
