import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0A3A2C),
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const QuranApp());
}

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'قرآن كريم',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F4C3A),
          primary: const Color(0xFF0F4C3A),
          surface: const Color(0xFFFAF3E0),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF3E0),
      ),
      home: const MushafHomePage(),
    );
  }
}

class MushafHomePage extends StatefulWidget {
  const MushafHomePage({super.key});

  @override
  State<MushafHomePage> createState() => _MushafHomePageState();
}

class _MushafHomePageState extends State<MushafHomePage> {
  static const int _totalPages = 604;
  static const String _whatsappUrl = 'https://wa.me/967773332124';
  static const String _instagramUrl =
      'https://www.instagram.com/sjn5t?gwpx=OTA0N2N1c250dGU3';

  static const Color _primaryDark = Color(0xFF0A3A2C);
  static const Color _primaryGreen = Color(0xFF0F4C3A);
  static const Color _pageBg = Color(0xFFFAF3E0);
  static const Color _borderGold = Color(0xFFC5A869);

  late final PageController _pageController;
  int _currentPage = 1;
  int? _bookmarkedPage;
  double _fontSize = 23.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadSavedState();
  }

  Future<void> _loadSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastPage = prefs.getInt('last_page') ?? 1;
      final bookmark = prefs.getInt('bookmark_page');
      final savedFontSize = prefs.getDouble('font_size') ?? 23.0;

      if (!mounted) return;
      setState(() {
        _currentPage = lastPage.clamp(1, _totalPages);
        _bookmarkedPage = bookmark;
        _fontSize = savedFontSize.clamp(18.0, 34.0);
        _isLoading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.jumpToPage(_currentPage - 1);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveLastPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_page', page);
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (_bookmarkedPage == _currentPage) {
      await prefs.remove('bookmark_page');
      setState(() => _bookmarkedPage = null);
      _showMessage('تمت إزالة العلامة المرجعية');
    } else {
      await prefs.setInt('bookmark_page', _currentPage);
      setState(() => _bookmarkedPage = _currentPage);
      _showMessage('تم حفظ العلامة المرجعية عند صفحة $_currentPage');
    }
  }

  void _goToPage(int page) {
    final target = page.clamp(1, _totalPages);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
    setState(() => _currentPage = target);
    _saveLastPage(target);
  }

  Future<void> _openExternalUrl(String urlString, String label) async {
    try {
      final uri = Uri.parse(urlString);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _showMessage('تعذّر فتح $label، تأكد من وجود التطبيق أو الاتصال بالإنترنت');
      }
    } catch (_) {
      _showMessage('تعذّر فتح $label');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, textAlign: TextAlign.center),
        backgroundColor: _primaryGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSurahIndex() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _borderGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'فهرس السور (114 سورة)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _primaryDark,
                        ),
                      ),
                      if (_bookmarkedPage != null)
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _goToPage(_bookmarkedPage!);
                          },
                          icon: const Icon(Icons.bookmark, size: 18),
                          label: Text('صفحة $_bookmarkedPage'),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: quran.totalSurahCount,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16),
                    itemBuilder: (_, index) {
                      final surahNumber = index + 1;
                      final pageNumber = quran.getPageNumber(surahNumber, 1);
                      final verseCount = quran.getVerseCount(surahNumber);
                      final isMakkah = quran.getPlaceOfRevelation(surahNumber) == 'Makkah';

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _primaryGreen,
                          foregroundColor: Colors.white,
                          radius: 18,
                          child: Text(
                            '$surahNumber',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        title: Text(
                          'سورة ${quran.getSurahNameArabic(surahNumber)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _primaryDark,
                          ),
                        ),
                        subtitle: Text(
                          '${isMakkah ? "مكية" : "مدنية"} • $verseCount آية',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                        ),
                        trailing: Text(
                          'ص $pageNumber',
                          style: const TextStyle(
                            color: _primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          _goToPage(pageNumber);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSearchSheet() {
    final controller = TextEditingController();
    List<Map<String, dynamic>> results = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void runSearch(String query) {
              final q = query.trim();
              if (q.length < 2) {
                setModalState(() => results = []);
                return;
              }
              final found = quran.searchWords(q);
              final list = (found['result'] as List<dynamic>? ?? [])
                  .take(60)
                  .map((e) => Map<String, dynamic>.from(e as Map))
                  .toList();
              setModalState(() => results = list);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 12,
                left: 16,
                right: 16,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.72,
                child: Column(
                  children: [
                    TextField(
                      controller: controller,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'ابحث عن كلمة في القرآن الكريم...',
                        prefixIcon: const Icon(Icons.search, color: _primaryGreen),
                        suffixIcon: controller.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  controller.clear();
                                  runSearch('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: _borderGold),
                        ),
                      ),
                      onChanged: runSearch,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: results.isEmpty
                          ? Center(
                              child: Text(
                                controller.text.trim().length < 2
                                    ? 'اكتب كلمتين أو حرفين على الأقل للبحث'
                                    : 'لا توجد نتائج مطابقة',
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            )
                          : ListView.separated(
                              itemCount: results.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final item = results[i];
                                final surah = item['surah'] as int;
                                final verse = item['verse'] as int;
                                final page = quran.getPageNumber(surah, verse);
                                return ListTile(
                                  title: Text(
                                    quran.getVerse(surah, verse),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 15, height: 1.7),
                                  ),
                                  subtitle: Text(
                                    'سورة ${quran.getSurahNameArabic(surah)} • آية $verse • صفحة $page',
                                    style: const TextStyle(color: _primaryGreen, fontSize: 12),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _goToPage(page);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFontSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'حجم خط المصحف',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _primaryDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('أ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 18,
                          max: 34,
                          activeColor: _primaryGreen,
                          onChanged: (v) async {
                            setModalState(() => _fontSize = v);
                            setState(() => _fontSize = v);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setDouble('font_size', v);
                          },
                        ),
                      ),
                      const Text('أ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPageContent(int pageNumber) {
    final pageData = quran.getPageData(pageNumber);
    final List<Widget> sections = [];

    for (final entry in pageData) {
      final int surah = entry['surah'] as int;
      final int start = entry['start'] as int;
      final int end = entry['end'] as int;

      if (start == 1) {
        sections.add(
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6, bottom: 8),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFE4C8),
              border: Border.all(color: _borderGold, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'سورة ${quran.getSurahNameArabic(surah)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: _primaryDark,
              ),
            ),
          ),
        );

        if (surah != 1 && surah != 9) {
          sections.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                quran.basmala,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _fontSize - 1,
                  fontWeight: FontWeight.w600,
                  color: _primaryDark,
                ),
              ),
            ),
          );
        }
      }

      final List<InlineSpan> verseSpans = [];
      for (int v = start; v <= end; v++) {
        verseSpans.add(
          TextSpan(
            text: '${quran.getVerse(surah, v, verseEndSymbol: true)} ',
            style: TextStyle(
              fontSize: _fontSize,
              height: 1.95,
              color: const Color(0xFF1F1A12),
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }

      sections.add(
        RichText(
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          text: TextSpan(children: verseSpans),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF8EC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderGold, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: sections,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isBookmarked = _bookmarkedPage == _currentPage;
    final pageData = quran.getPageData(_currentPage);
    final int currentSurah = pageData.isNotEmpty ? (pageData.first['surah'] as int) : 1;
    final int currentJuz = quran.getJuzNumber(
      currentSurah,
      pageData.isNotEmpty ? (pageData.first['start'] as int) : 1,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'فهرس السور',
          icon: const Icon(Icons.menu_book_rounded),
          onPressed: _showSurahIndex,
        ),
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'قرآن كريم',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            Text(
              'تطوير وبرمجة BASHAR',
              style: TextStyle(fontSize: 11, color: Color(0xFFD5E6DF)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'حجم الخط',
            icon: const Icon(Icons.format_size_rounded),
            onPressed: _showFontSettings,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryGreen))
          : Column(
              children: [
                // Sub-header bar matching the screenshot
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  color: _primaryGreen,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'مصحف المدينة المنورة • بدون إنترنت • جزء $currentJuz',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFF3E6C4),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$_totalPages / $_currentPage',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Swipeable Mushaf pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _totalPages,
                    onPageChanged: (index) {
                      final page = index + 1;
                      setState(() => _currentPage = page);
                      _saveLastPage(page);
                    },
                    itemBuilder: (_, index) => _buildPageContent(index + 1),
                  ),
                ),

                // Bottom navigation bar + contact buttons
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Controls row (matching screenshot)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'بحث',
                                icon: const Icon(Icons.search, color: _primaryDark),
                                onPressed: _showSearchSheet,
                              ),
                              IconButton(
                                tooltip: 'علامة مرجعية',
                                icon: Icon(
                                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                  color: isBookmarked ? _borderGold : _primaryDark,
                                ),
                                onPressed: _toggleBookmark,
                              ),
                              IconButton(
                                tooltip: 'الصفحة السابقة',
                                icon: const Icon(Icons.chevron_right, color: _primaryDark),
                                onPressed: _currentPage > 1
                                    ? () => _goToPage(_currentPage - 1)
                                    : null,
                              ),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 3,
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                                  ),
                                  child: Slider(
                                    value: _currentPage.toDouble(),
                                    min: 1,
                                    max: _totalPages.toDouble(),
                                    activeColor: _primaryGreen,
                                    inactiveColor: const Color(0xFFDCE5E1),
                                    onChanged: (v) {
                                      _goToPage(v.round());
                                    },
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'الصفحة التالية',
                                icon: const Icon(Icons.chevron_left, color: _primaryDark),
                                onPressed: _currentPage < _totalPages
                                    ? () => _goToPage(_currentPage + 1)
                                    : null,
                              ),
                            ],
                          ),
                        ),

                        // Contact row: WhatsApp & Instagram
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _openExternalUrl(_whatsappUrl, 'واتساب'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF128C7E),
                                    side: const BorderSide(color: Color(0xFF128C7E)),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.chat_rounded, size: 18),
                                  label: const Text(
                                    'واتساب',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _openExternalUrl(_instagramUrl, 'إنستغرام'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFC13584),
                                    side: const BorderSide(color: Color(0xFFC13584)),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                                  label: const Text(
                                    'إنستغرام',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
