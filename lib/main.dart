import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

const green = Color(0xFF075B3E);
const darkGreen = Color(0xFF043D2C);
const gold = Color(0xFFD9B65D);
const paper = Color(0xFFF5EEDC);

void main() => runApp(const QuranApp());

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AL-QURAN DIGITAL',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
      ),
      home: const Reader(),
    );
  }
}

class Reader extends StatefulWidget {
  const Reader({super.key});

  @override
  State<Reader> createState() => _ReaderState();
}

class _ReaderState extends State<Reader> {
  final PageController _pageController = PageController();
  final AudioPlayer _player = AudioPlayer();

  List<dynamic> _surahs = [];
  int _surahIndex = 0;
  int _ayahIndex = 0;
  int? _savedSurah;
  int? _savedAyah;
  bool _loading = true;
  bool _showLatin = true;
  bool _showTranslation = true;
  bool _playing = false;
  String _error = '';

  List<dynamic> get _ayahs => _surahs[_surahIndex]['ayahs'] as List<dynamic>;
  Map<String, dynamic> get _currentSurah =>
      _surahs[_surahIndex] as Map<String, dynamic>;

  @override
  void initState() {
    super.initState();
    _loadQuran();
    _restoreBookmark();
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _playing = state.playing);
    });
  }

  Future<void> _loadQuran() async {
    try {
      final raw = await rootBundle.loadString('assets/quran.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final list = data['surahs'] as List<dynamic>;
      final count = list.fold<int>(
        0,
        (sum, surah) => sum + (surah['ayahs'] as List<dynamic>).length,
      );
      if (list.length != 114 || count != 6236) {
        throw Exception('Data harus berisi 114 surah dan 6236 ayat.');
      }
      if (!mounted) return;
      setState(() {
        _surahs = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _restoreBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _savedSurah = prefs.getInt('saved_surah');
      _savedAyah = prefs.getInt('saved_ayah');
    });
  }

  Future<void> _saveBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('saved_surah', _surahIndex);
    await prefs.setInt('saved_ayah', _ayahIndex);
    if (!mounted) return;
    setState(() {
      _savedSurah = _surahIndex;
      _savedAyah = _ayahIndex;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bookmark tersimpan')),
    );
  }

  void _selectSurah(int index) {
    setState(() {
      _surahIndex = index;
      _ayahIndex = 0;
    });
    _pageController.jumpToPage(0);
    Navigator.pop(context);
  }

  Future<void> _toggleAudio() async {
    try {
      if (_playing) {
        await _player.pause();
        return;
      }
      final audioUrl = _ayahs[_ayahIndex]['audio'] as String;
      await _player.setUrl(audioUrl);
      await _player.play();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Audio gagal diputar. Periksa koneksi internet.'),
        ),
      );
    }
  }

  void _openSurahList() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: paper,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.82,
            child: ListView.builder(
              itemCount: _surahs.length,
              itemBuilder: (context, index) {
                final surah = _surahs[index] as Map<String, dynamic>;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    child: Text('${index + 1}'),
                  ),
                  title: Text(surah['englishName'] as String),
                  subtitle: Text('${surah['numberOfAyahs']} Ayat'),
                  trailing: Text(
                    surah['name'] as String,
                    textDirection: TextDirection.rtl,
                  ),
                  onTap: () => _selectSurah(index),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: darkGreen,
        body: Center(child: CircularProgressIndicator(color: gold)),
      );
    }

    if (_error.isNotEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Data mushaf gagal dimuat: $_error'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Column(
          children: [
            Text(
              'AL-QURAN DIGITAL',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                fontSize: 19,
              ),
            ),
            Text(
              'DESAIN BY SETIADI',
              style: TextStyle(color: gold, fontSize: 9, letterSpacing: 2),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openSurahList,
            icon: const Icon(Icons.menu_book),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                if (value == 'latin') {
                  _showLatin = !_showLatin;
                } else {
                  _showTranslation = !_showTranslation;
                }
              });
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem<String>(
                value: 'latin',
                checked: _showLatin,
                child: const Text('Transliterasi Latin'),
              ),
              CheckedPopupMenuItem<String>(
                value: 'translation',
                checked: _showTranslation,
                child: const Text('Terjemahan Indonesia'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: green,
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _currentSurah['englishName'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${_surahIndex + 1}/114',
                  style: const TextStyle(color: gold),
                ),
                const SizedBox(width: 12),
                Text(
                  _currentSurah['name'] as String,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _ayahs.length,
              onPageChanged: (index) {
                setState(() => _ayahIndex = index);
              },
              itemBuilder: (context, index) {
                final ayah = _ayahs[index] as Map<String, dynamic>;
                final isSaved =
                    _savedSurah == _surahIndex && _savedAyah == index;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFCF3),
                      border: Border.all(color: gold, width: 1.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'AYAT ${ayah['numberInSurah']}',
                              style: const TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: _saveBookmark,
                              icon: Icon(
                                isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: green,
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: gold),
                        const SizedBox(height: 14),
                        Text(
                          ayah['arabic'] as String,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontSize: 29,
                            height: 2,
                            color: Color(0xFF17251D),
                          ),
                        ),
                        if (_showLatin) ...[
                          const SizedBox(height: 20),
                          Text(
                            ayah['latin'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.8,
                              color: green,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                        if (_showTranslation) ...[
                          const SizedBox(height: 18),
                          const Divider(),
                          Text(
                            ayah['translation'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15, height: 1.8),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Text(
                          '${index + 1}/${_ayahs.length}',
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: darkGreen,
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: _surahIndex > 0
                      ? () => _selectSurah(_surahIndex - 1)
                      : null,
                  color: gold,
                  icon: const Icon(Icons.skip_previous),
                ),
                IconButton(
                  onPressed: _ayahIndex > 0
                      ? () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          )
                      : null,
                  color: Colors.white,
                  icon: const Icon(Icons.chevron_left),
                ),
                FilledButton.icon(
                  onPressed: _toggleAudio,
                  style: FilledButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: darkGreen,
                  ),
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  label: Text(_playing ? 'JEDA' : 'MUROTTAL'),
                ),
                IconButton(
                  onPressed: _ayahIndex + 1 < _ayahs.length
                      ? () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          )
                      : null,
                  color: Colors.white,
                  icon: const Icon(Icons.chevron_right),
                ),
                IconButton(
                  onPressed: _surahIndex < 113
                      ? () => _selectSurah(_surahIndex + 1)
                      : null,
                  color: gold,
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
