import 'package:flutter/material.dart';

void main() {
  runApp(const AlQuranApp());
}

class AlQuranApp extends StatelessWidget {
  const AlQuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AL-QURAN',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF126B50),
        ),
        useMaterial3: true,
      ),
      home: const MushafHome(),
    );
  }
}

class MushafHome extends StatelessWidget {
  const MushafHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E5),
      appBar: AppBar(
        title: const Text(
          'AL-QURAN',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF126B50),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD5C69A)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book, size: 64, color: Color(0xFF126B50)),
                SizedBox(height: 18),
                Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 27, height: 2),
                ),
                SizedBox(height: 16),
                Text(
                  'AL-QURAN DIGITAL',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Mushaf • Arab • Latin • Terjemahan Indonesia',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 18),
                Text(
                  'Kerangka aplikasi berhasil dibuat.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
