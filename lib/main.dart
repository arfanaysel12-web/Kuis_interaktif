import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: const QuizApp(),
    ),
  );
}

class QuizApp extends StatefulWidget {
  const QuizApp({super.key});

  @override
  State<QuizApp> createState() => _QuizAppState();
}

class _QuizAppState extends State<QuizApp> with SingleTickerProviderStateMixin {
  late AnimationController _splashCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    _splashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _splashCtrl, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _splashCtrl, curve: const Interval(0.5, 1.0, curve: Curves.easeIn)),
    );
    _splashCtrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(() => _showContent = true);
    });
    _splashCtrl.forward();
  }

  @override
  void dispose() {
    _splashCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final themeIndex = auth.themeIndex;
        return MaterialApp(
          title: 'Kuis Nusantara',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(themeIndex),
          home: _showContent
              ? FadeTransition(
                  opacity: _fadeAnim,
                  child: Consumer<AuthProvider>(
                    builder: (context, auth, child) {
                      if (!auth.isLoggedIn) return const AuthScreen();
                      return const MainNavigationScreen();
                    },
                  ),
                )
              : _buildSplash(),
        );
      },
    );
  }

  ThemeData _buildTheme(int index) {
    switch (index) {
      case 1: // Gelap
        return ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE53935),
            primary: const Color(0xFFE53935),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF121212),
          useMaterial3: true,
        );
      case 2: // Biru
        return ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1565C0),
            primary: const Color(0xFF1565C0),
          ),
          scaffoldBackgroundColor: const Color(0xFFF0F4FF),
          useMaterial3: true,
        );
      case 3: // Oren
        return ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE65100),
            primary: const Color(0xFFE65100),
          ),
          scaffoldBackgroundColor: const Color(0xFFFFF8F0),
          useMaterial3: true,
        );
      default: // Putih
        return ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE53935),
            primary: const Color(0xFFE53935),
          ),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          useMaterial3: true,
        );
    }
  }

  Widget _buildSplash() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFE53935), Color(0xFFB71C1C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.flag_rounded, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 20),
                const Text('Kuis Nusantara', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text('Jelajahi Budaya & Wawasan Indonesia', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14)),
                const SizedBox(height: 40),
                const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MODEL & AUTH PROVIDER
// -----------------------------------------------------------------------------
class QuizHistoryModel {
  final String categoryName;
  final int score;
  final String grade;
  final DateTime date;

  QuizHistoryModel({
    required this.categoryName,
    required this.score,
    required this.grade,
    required this.date,
  });
}

class UserModel {
  final String name;
  final String email;
  final String password;
  int highScore;
  String? profileImageBase64;
  List<QuizHistoryModel> history;

  UserModel({
    required this.name,
    required this.email,
    required this.password,
    this.highScore = 0,
    this.profileImageBase64,
    List<QuizHistoryModel>? history,
  }) : history = history ?? [];
}

class AuthProvider with ChangeNotifier {
  final List<UserModel> _users = [
    UserModel(
      name: 'Aysel',
      email: 'aysel@gmail.smkjp1',
      password: '123',
      highScore: 280,
      history: [
        QuizHistoryModel(
          categoryName: 'Sejarah & Kebudayaan',
          score: 280,
          grade: 'A+',
          date: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
    UserModel(name: 'Budi Santoso', email: 'budi@gmail.com', password: '123', highScore: 240),
    UserModel(name: 'Siti Rahma', email: 'siti@gmail.com', password: '123', highScore: 200),
  ];

  UserModel? _currentUser;
  int _xp = 0;
  int _level = 1;
  int _totalQuizzesPlayed = 0;
  int _bestScoreAllTime = 0;
  int _themeIndex = 0;
  final List<Map<String, dynamic>> _achievements = [];

  bool get isLoggedIn => _currentUser != null;
  UserModel? get currentUser => _currentUser;

  int get xp => _xp;
  int get level => _level;
  int get xpForNextLevel => _level * 150;
  int get xpProgress => _xp - ((_level - 1) * 150);
  int get totalQuizzesPlayed => _totalQuizzesPlayed;
  int get bestScoreAllTime => _bestScoreAllTime;
  int get themeIndex => _themeIndex;
  List<Map<String, dynamic>> get achievements => _achievements;

  void setThemeIndex(int index) {
    _themeIndex = index;
    notifyListeners();
  }

  List<UserModel> get leaderboard {
    List<UserModel> sortedList = List.from(_users);
    sortedList.sort((a, b) => b.highScore.compareTo(a.highScore));
    return sortedList;
  }

  String? register(String name, String email, String password) {
    String cleanEmail = email.trim().toLowerCase();
    String cleanPass = password.trim();

    bool emailExists = _users.any((u) => u.email.trim().toLowerCase() == cleanEmail);
    if (emailExists) return 'Email sudah terdaftar!';

    UserModel newUser = UserModel(name: name.trim(), email: cleanEmail, password: cleanPass);
    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    return null;
  }

  String? login(String email, String password) {
    String cleanEmail = email.trim().toLowerCase();
    String cleanPass = password.trim();

    try {
      UserModel user = _users.firstWhere(
        (u) => u.email.trim().toLowerCase() == cleanEmail && u.password.trim() == cleanPass,
      );
      _currentUser = user;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Email atau Password salah! Pastikan ketik dengan benar.';
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void updateProfileImageBytes(Uint8List bytes) {
    if (_currentUser != null) {
      _currentUser!.profileImageBase64 = base64Encode(bytes);
      notifyListeners();
    }
  }

  void addQuizHistory(String categoryName, int score, String grade) {
    if (_currentUser != null) {
      _currentUser!.history.insert(
        0,
        QuizHistoryModel(
          categoryName: categoryName,
          score: score,
          grade: grade,
          date: DateTime.now(),
        ),
      );

      if (score > _currentUser!.highScore) {
        _currentUser!.highScore = score;
      }

      _addXp(score);
      _totalQuizzesPlayed++;
      if (score > _bestScoreAllTime) _bestScoreAllTime = score;
      _checkAchievements();
      notifyListeners();
    }
  }

  void _addXp(int amount) {
    _xp += amount;
    int newLevel = (_xp / 150).floor() + 1;
    if (newLevel > _level) {
      _level = newLevel;
    }
  }

  List<Map<String, dynamic>> _initAchievements() {
    if (_achievements.isNotEmpty) return _achievements;
    _achievements.addAll([
      {'id': 'first_quiz', 'name': 'Pertama Kali', 'desc': 'Selesaikan 1 kuis', 'icon': Icons.star_rounded, 'unlocked': false, 'color': Colors.amber},
      {'id': 'score_300', 'name': 'Sempurna!', 'desc': 'Skor 300 poin', 'icon': Icons.workspace_premium_rounded, 'unlocked': false, 'color': Colors.amber},
      {'id': 'quiz_10', 'name': 'Rajin', 'desc': '10 kuis selesai', 'icon': Icons.menu_book_rounded, 'unlocked': false, 'color': Colors.blue},
      {'id': 'streak_5', 'name': 'Hangat', 'desc': '5 benar berturut-turut', 'icon': Icons.local_fire_department_rounded, 'unlocked': false, 'color': Colors.orange},
      {'id': 'streak_10', 'name': 'Membara', 'desc': '10 benar berturut-turut', 'icon': Icons.whatshot_rounded, 'unlocked': false, 'color': Colors.red},
      {'id': 'explorer', 'name': 'Penjelajah', 'desc': 'Coba 3 kategori berbeda', 'icon': Icons.explore_rounded, 'unlocked': false, 'color': Colors.green},
      {'id': 'level_5', 'name': 'Cendekiawan', 'desc': 'Level 5', 'icon': Icons.school_rounded, 'unlocked': false, 'color': Colors.purple},
      {'id': 'level_10', 'name': 'Legenda', 'desc': 'Level 10', 'icon': Icons.auto_awesome_rounded, 'unlocked': false, 'color': Colors.teal},
    ]);
    return _achievements;
  }

  void _checkAchievements() {
    _initAchievements();
    final history = _currentUser?.history ?? [];
    if (history.length >= 1) _unlock('first_quiz');
    if (history.any((h) => h.score >= 300)) _unlock('score_300');
    if (history.length >= 10) _unlock('quiz_10');
    if (history.length >= 3) _unlock('streak_5');
    if (history.length >= 6) _unlock('streak_10');
    if (history.map((h) => h.categoryName).toSet().length >= 3) _unlock('explorer');
    if (_level >= 5) _unlock('level_5');
    if (_level >= 10) _unlock('level_10');
  }

  void _unlock(String id) {
    final idx = _achievements.indexWhere((a) => a['id'] == id && a['unlocked'] == false);
    if (idx != -1) _achievements[idx]['unlocked'] = true;
  }
}

// -----------------------------------------------------------------------------
// MODEL & BANK SOAL
// -----------------------------------------------------------------------------
class QuizModel {
  final String question;
  final String correctAnswer;
  final List<String> options;

  QuizModel({
    required this.question,
    required this.correctAnswer,
    required this.options,
  });
}

class UserAnswerModel {
  final QuizModel question;
  final String selectedAnswer;
  final bool isCorrect;

  UserAnswerModel({
    required this.question,
    required this.selectedAnswer,
    required this.isCorrect,
  });
}

class LocalQuizData {
  static Map<int, Map<String, dynamic>> getCategoryData() {
    return {
      1: {
        'name': 'Sejarah & Kebudayaan',
        'desc': 'Candi, kerajaan, & pahlawan nasional',
        'icon': Icons.history_edu,
        'color': const Color(0xFFFF9800),
        'questions': [
          QuizModel(question: 'Siapakah Presiden pertama Republik Indonesia?', correctAnswer: 'Ir. Soekarno', options: ['Ir. Soekarno', 'Drs. Mohammad Hatta', 'Soeharto', 'B.J. Habibie']),
          QuizModel(question: 'Candi Borobudur terletak di provinsi...', correctAnswer: 'Jawa Tengah', options: ['Jawa Tengah', 'D.I. Yogyakarta', 'Jawa Timur', 'Jawa Barat']),
          QuizModel(question: 'Lagu kebangsaan "Indonesia Raya" diciptakan oleh...', correctAnswer: 'W.R. Supratman', options: ['W.R. Supratman', 'Ismail Marzuki', 'Ibu Soed', 'C. Simanjuntak']),
          QuizModel(question: 'Peristiwa Proklamasi Kemerdekaan RI terjadi pada tanggal...', correctAnswer: '17 Agustus 1945', options: ['17 Agustus 1945', '18 Agustus 1945', '20 Mei 1908', '28 Oktober 1928']),
          QuizModel(question: 'Pahlawan nasional berjuluk "Ayam Jantan dari Timur" adalah...', correctAnswer: 'Sultan Hasanuddin', options: ['Sultan Hasanuddin', 'Pangeran Diponegoro', 'Tuanku Imam Bonjol', 'Pattimura']),
          QuizModel(question: 'Hari Sumpah Pemuda diperingati setiap tanggal...', correctAnswer: '28 Oktober', options: ['28 Oktober', '20 Mei', '10 November', '1 Juni']),
          QuizModel(question: 'Candi Hindu terbesar di Indonesia adalah...', correctAnswer: 'Candi Prambanan', options: ['Candi Prambanan', 'Candi Borobudur', 'Candi Mendut', 'Candi Dieng']),
          QuizModel(question: 'Kerajaan Islam pertama di Indonesia adalah...', correctAnswer: 'Samudera Pasai', options: ['Samudera Pasai', 'Demak', 'Mataram Islam', 'Ternate']),
          QuizModel(question: 'Semboyan "Bhinneka Tunggal Ika" diambil dari kitab...', correctAnswer: 'Sutasoma', options: ['Sutasoma', 'Negarakertagama', 'Arjunawijaya', 'Mahabharata']),
          QuizModel(question: 'Pahlawan wanita dari Jepara yang memperjuangkan hak wanita adalah...', correctAnswer: 'R.A. Kartini', options: ['R.A. Kartini', 'Cut Nyak Dien', 'Dewi Sartika', 'Martha Christina Tiahahu']),
          QuizModel(question: 'Hari Kebangkitan Nasional diperingati setiap tanggal...', correctAnswer: '20 Mei', options: ['20 Mei', '17 Agustus', '28 Oktober', '10 November']),
          QuizModel(question: 'Tokoh penjahit Bendera Pusaka Sang Saka Merah Putih adalah...', correctAnswer: 'Fatmawati', options: ['Fatmawati', 'R.A. Kartini', 'Dewi Sartika', 'Cut Nyak Dien']),
          QuizModel(question: 'Pahlawan nasional yang memimpin Pertempuran 10 November di Surabaya adalah...', correctAnswer: 'Bung Tomo', options: ['Bung Tomo', 'Jenderal Soedirman', 'Sutan Sjahrir', 'Tan Malaka']),
          QuizModel(question: 'Kerajaan Hindu tertua di Indonesia adalah...', correctAnswer: 'Kerajaan Kutai', options: ['Kerajaan Kutai', 'Tarumanagara', 'Majapahit', 'Singasari']),
          QuizModel(question: 'Pancasila disahkan sebagai dasar negara pada tanggal...', correctAnswer: '18 Agustus 1945', options: ['18 Agustus 1945', '17 Agustus 1945', '1 Juni 1945', '22 Juni 1945']),
        ]
      },
      2: {
        'name': 'Geografi Nusantara',
        'desc': 'Keindahan alam, gunung, & pulau',
        'icon': Icons.map_rounded,
        'color': const Color(0xFF2196F3),
        'questions': [
          QuizModel(question: 'Ibu kota negara Indonesia yang baru dinamakan...', correctAnswer: 'Nusantara (IKN)', options: ['Nusantara (IKN)', 'Jakarta', 'Bandung', 'Surabaya']),
          QuizModel(question: 'Danau terbesar di Indonesia dan Asia Tenggara adalah...', correctAnswer: 'Danau Toba', options: ['Danau Toba', 'Danau Singkarak', 'Danau Maninjau', 'Danau Poso']),
          QuizModel(question: 'Pulau terbesar di Indonesia berdasarkan wilayah daratannya adalah...', correctAnswer: 'Papua', options: ['Papua', 'Kalimantan', 'Sumatra', 'Sulawesi']),
          QuizModel(question: 'Gunung tertinggi di Indonesia adalah...', correctAnswer: 'Puncak Jaya', options: ['Puncak Jaya', 'Gunung Rinjani', 'Gunung Semeru', 'Gunung Kerinci']),
          QuizModel(question: 'Selat yang memisahkan Pulau Jawa dan Pulau Sumatra adalah...', correctAnswer: 'Selat Sunda', options: ['Selat Sunda', 'Selat Bali', 'Selat Makassar', 'Selat Malaka']),
          QuizModel(question: 'Provinsi paling barat di wilayah Indonesia adalah...', correctAnswer: 'Aceh', options: ['Aceh', 'Sumatra Utara', 'Riau', 'Bengkulu']),
          QuizModel(question: 'Sungai terpanjang di Indonesia yang berada di Kalimantan adalah...', correctAnswer: 'Sungai Kapuas', options: ['Sungai Kapuas', 'Sungai Musi', 'Sungai Bengawan Solo', 'Sungai Barito']),
          QuizModel(question: 'Jumlah provinsi di Indonesia saat ini adalah...', correctAnswer: '38 Provinsi', options: ['38 Provinsi', '34 Provinsi', '32 Provinsi', '36 Provinsi']),
          QuizModel(question: 'Pulau di Indonesia yang terkenal dengan sebutan "Pulau Dewata" adalah...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Nias', 'Bintan']),
          QuizModel(question: 'Tugu Khatulistiwa berada di kota...', correctAnswer: 'Pontianak', options: ['Pontianak', 'Padang', 'Balikpapan', 'Manado']),
          QuizModel(question: 'Kepulauan Raja Ampat berada di provinsi...', correctAnswer: 'Papua Barat', options: ['Papua Barat', 'Maluku', 'Sulawesi Utara', 'NTT']),
          QuizModel(question: 'Laut yang terletak di sebelah utara Pulau Jawa adalah...', correctAnswer: 'Laut Jawa', options: ['Laut Jawa', 'Samudra Hindia', 'Laut Banda', 'Laut Sulawesi']),
          QuizModel(question: 'Gunung berapi aktif di Perbatasan Yogyakarta dan Jawa Tengah adalah...', correctAnswer: 'Gunung Merapi', options: ['Gunung Merapi', 'Gunung Bromo', 'Gunung Agung', 'Gunung Slamet']),
          QuizModel(question: 'Taman Nasional Baluran terletak di provinsi...', correctAnswer: 'Jawa Timur', options: ['Jawa Timur', 'Jawa Tengah', 'Bali', 'NTB']),
          QuizModel(question: 'Pulau Komodo terletak di provinsi...', correctAnswer: 'Nusa Tenggara Timur', options: ['Nusa Tenggara Timur', 'NTB', 'Bali', 'Maluku']),
        ]
      },
      3: {
        'name': 'Kuliner Khas Daerah',
        'desc': 'Makan tradisional dari berbagai daerah',
        'icon': Icons.restaurant_menu_rounded,
        'color': const Color(0xFF4CAF50),
        'questions': [
          QuizModel(question: 'Makanan khas Padang yang terlezat di dunia adalah...', correctAnswer: 'Rendang', options: ['Rendang', 'Soto', 'Gado-gado', 'Gudeg']),
          QuizModel(question: 'Makanan khas Yogyakarta dari nangka muda dinamakan...', correctAnswer: 'Gudeg', options: ['Gudeg', 'Kerak Telor', 'Pempek', 'Papeda']),
          QuizModel(question: 'Pempek adalah makanan khas dari kota...', correctAnswer: 'Palembang', options: ['Palembang', 'Medan', 'Makassar', 'Bandung']),
          QuizModel(question: 'Makanan pokok khas Papua terbuat dari sagu adalah...', correctAnswer: 'Papeda', options: ['Papeda', 'Tinutuan', 'Coto', 'Seblak']),
          QuizModel(question: 'Soto Makassar khas rempah dinamakan...', correctAnswer: 'Coto Makassar', options: ['Coto Makassar', 'Soto Lamongan', 'Soto Kudus', 'Soto Betawi']),
          QuizModel(question: 'Kuliner khas Betawi dari beras ketan dan telur adalah...', correctAnswer: 'Kerak Telor', options: ['Kerak Telor', 'Nasi Uduk', 'Nasi Ulam', 'Lontong Sayur']),
          QuizModel(question: 'Ayam Betutu adalah kuliner khas dari...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Sumbawa', 'Jawa Timur']),
          QuizModel(question: 'Kerupuk basah pedas khas Sunda dinamakan...', correctAnswer: 'Seblak', options: ['Seblak', 'Karedok', 'Lotek', 'Batam']),
          QuizModel(question: 'Bika Ambon berasal dari kota...', correctAnswer: 'Medan', options: ['Medan', 'Ambon', 'Padang', 'Palembang']),
          QuizModel(question: 'Lumpia adalah kuliner khas dari...', correctAnswer: 'Semarang', options: ['Semarang', 'Solo', 'Surabaya', 'Malang']),
          QuizModel(question: 'Nasi Liwet gurih berasal dari kota...', correctAnswer: 'Solo', options: ['Solo', 'Yogyakarta', 'Bandung', 'Cirebon']),
          QuizModel(question: 'Bubur Manado yang kaya sayuran dinamakan...', correctAnswer: 'Tinutuan', options: ['Tinutuan', 'Papeda', 'Bubur Ayam', 'Coto']),
          QuizModel(question: 'Minuman khas Sunda dari santan dan gula merah dinamakan...', correctAnswer: 'Es Goyobod', options: ['Es Goyobod', 'Es Dawet', 'Es Teler', 'Es Pisang Ijo']),
          QuizModel(question: 'Es Pisang Ijo adalah minuman khas dari...', correctAnswer: 'Makassar', options: ['Makassar', 'Manado', 'Palembang', 'Medan']),
          QuizModel(question: 'Mendoan adalah makanan khas dari daerah...', correctAnswer: 'Banyumas', options: ['Banyumas', 'Semarang', 'Surakarta', 'Kudus']),
        ]
      },
      4: {
        'name': 'Alat Musik Tradisional',
        'desc': 'Instrumen musik khas daerah Nusantara',
        'icon': Icons.music_note_rounded,
        'color': const Color(0xFFE91E63),
        'questions': [
          QuizModel(question: 'Alat musik Angklung berasal dari provinsi...', correctAnswer: 'Jawa Barat', options: ['Jawa Barat', 'Jawa Tengah', 'Banten', 'DKI Jakarta']),
          QuizModel(question: 'Alat musik petik Sasando berasal dari daerah...', correctAnswer: 'Rote (NTT)', options: ['Rote (NTT)', 'Papua', 'Maluku', 'Bali']),
          QuizModel(question: 'Alat musik Tifa berasal dari daerah...', correctAnswer: 'Papua dan Maluku', options: ['Papua dan Maluku', 'Kalimantan', 'Sumatra', 'Sulawesi']),
          QuizModel(question: 'Gamelan merupakan seperangkat alat musik tradisional dari...', correctAnswer: 'Jawa dan Bali', options: ['Jawa dan Bali', 'Sumatra', 'Kalimantan', 'Papua']),
          QuizModel(question: 'Alat musik Kolintang terbuat dari kayu yang berasal dari...', correctAnswer: 'Sulawesi Utara', options: ['Sulawesi Utara', 'Sulawesi Selatan', 'Gorontalo', 'Central Sulawesi']),
          QuizModel(question: 'Alat musik tiup Saluang berasal dari daerah...', correctAnswer: 'Sumatra Barat', options: ['Sumatra Barat', 'Aceh', 'Riau', 'Jambi']),
          QuizModel(question: 'Alat musik Kendang dimainkan dengan cara...', correctAnswer: 'Ditepuk/Dipukul', options: ['Ditepuk/Dipukul', 'Dipetik', 'Ditiup', 'Digesek']),
          QuizModel(question: 'Alat musik khas Suku Dayak yang dipetik dinamakan...', correctAnswer: 'Sampe', options: ['Sampe', 'Sasando', 'Kacapi', 'Tifa']),
          QuizModel(question: 'Gong dimainkan dengan cara...', correctAnswer: 'Dipukul', options: ['Dipukul', 'Ditiup', 'Dipetik', 'Digoyang']),
          QuizModel(question: 'Kecapi merupakan alat musik petik dari daerah...', correctAnswer: 'Jawa Barat', options: ['Jawa Barat', 'Jawa Timur', 'Bali', 'NTB']),
          QuizModel(question: 'Alat musik Serune Kalee berasal dari...', correctAnswer: 'Aceh', options: ['Aceh', 'Sumatra Utara', 'Riau', 'Bengkulu']),
          QuizModel(question: 'Alat musik Aramba dipukul berasal dari...', correctAnswer: 'Nias (Sumut)', options: ['Nias (Sumut)', 'Mentawai', 'Bangka', 'Belitung']),
          QuizModel(question: 'Alat musik Panting berasal dari daerah...', correctAnswer: 'Kalimantan Selatan', options: ['Kalimantan Selatan', 'Kalimantan Barat', 'Kalimantan Timur', 'Kaltara']),
          QuizModel(question: 'Alat musik Calung mirip angklung terbuat dari...', correctAnswer: 'Bambu', options: ['Bambu', 'Kayu', 'Besi', 'Perunggu']),
          QuizModel(question: 'Alat musik Talempong terbuat dari kuningan berasal dari...', correctAnswer: 'Sumatra Barat', options: ['Sumatra Barat', 'Riau', 'Jambi', 'Lampung']),
        ]
      },
      5: {
        'name': 'Rumah Adat Indonesia',
        'desc': 'Arsitektur rumah tradisional suku bangsa',
        'icon': Icons.home_rounded,
        'color': const Color(0xFF9C27B0),
        'questions': [
          QuizModel(question: 'Rumah adat khas Minangkabau dinamakan...', correctAnswer: 'Rumah Gadang', options: ['Rumah Gadang', 'Rumah Joglo', 'Rumah Tongkonan', 'Rumah Honai']),
          QuizModel(question: 'Rumah adat berbentuk bundar dari Papua dinamakan...', correctAnswer: 'Rumah Honai', options: ['Rumah Honai', 'Rumah Tongkonan', 'Rumah Kebaya', 'Rumah Panggung']),
          QuizModel(question: 'Rumah adat khas Jawa dinamakan...', correctAnswer: 'Rumah Joglo', options: ['Rumah Joglo', 'Rumah Gadang', 'Rumah Limasan', 'Rumah Panjang']),
          QuizModel(question: 'Rumah Tongkonan adalah rumah adat suku Toraja di provinsi...', correctAnswer: 'Sulawesi Selatan', options: ['Sulawesi Selatan', 'Sulawesi Tengah', 'Sulawesi Utara', 'Sultra']),
          QuizModel(question: 'Rumah adat khas Betawi dinamakan...', correctAnswer: 'Rumah Kebaya', options: ['Rumah Kebaya', 'Rumah Joglo', 'Rumah Panggung', 'Rumah Rakit']),
          QuizModel(question: 'Rumah Lamin adalah rumah adat suku Dayak di provinsi...', correctAnswer: 'Kalimantan Timur', options: ['Kalimantan Timur', 'Kalimantan Barat', 'Kalsel', 'Kalteng']),
          QuizModel(question: 'Rumah adat khas Sumatra Utara dinamakan...', correctAnswer: 'Rumah Bolon', options: ['Rumah Bolon', 'Rumah Gadang', 'Rumah Krong Bade', 'Rumah Radakng']),
          QuizModel(question: 'Rumah Krong Bade berasal dari daerah...', correctAnswer: 'Aceh', options: ['Aceh', 'Riau', 'Jambi', 'Bengkulu']),
          QuizModel(question: 'Rumah adat suku Sasak di Lombok dinamakan...', correctAnswer: 'Rumah Dalam Loka', options: ['Rumah Dalam Loka', 'Rumah Bale', 'Rumah Gapura', 'Rumah Souraja']),
          QuizModel(question: 'Rumah adat khas Nusa Tenggara Timur dinamakan...', correctAnswer: 'Mbaru Niang', options: ['Mbaru Niang', 'Honai', 'Tongkonan', 'Bolon']),
          QuizModel(question: 'Rumah adat Baileo berasal dari provinsi...', correctAnswer: 'Maluku', options: ['Maluku', 'Papua', 'NTT', 'Bali']),
          QuizModel(question: 'Rumah adat Gapura Candi Bentar berasal dari...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Jawa Timur', 'NTT']),
          QuizModel(question: 'Rumah adat Limasan berasal dari...', correctAnswer: 'Jawa Tengah', options: ['Jawa Tengah', 'Sunda', 'Madura', 'Bali']),
          QuizModel(question: 'Rumah Banjar berasal dari provinsi...', correctAnswer: 'Kalimantan Selatan', options: ['Kalimantan Selatan', 'Kalimantan Tengah', 'Kalbar', 'Kaltara']),
          QuizModel(question: 'Rumah Nuwo Sesat adalah rumah adat daerah...', correctAnswer: 'Lampung', options: ['Lampung', 'Bengkulu', 'Palembang', 'Jambi']),
        ]
      },
      6: {
        'name': 'Senjata Tradisional',
        'desc': 'Senjata khas warisan leluhur',
        'icon': Icons.sports_martial_arts_rounded,
        'color': const Color(0xFF795548),
        'questions': [
          QuizModel(question: 'Senjata tradisional khas suku Sunda di Jawa Barat adalah...', correctAnswer: 'Kujang', options: ['Kujang', 'Keris', 'Rencong', 'Mandau']),
          QuizModel(question: 'Senjata tradisional melegenda bergelombang khas Jawa adalah...', correctAnswer: 'Keris', options: ['Keris', 'Kujang', 'Badik', 'Pedang']),
          QuizModel(question: 'Senjata Rencong berasal dari daerah...', correctAnswer: 'Aceh', options: ['Aceh', 'Sumatra Utara', 'Padang', 'Riau']),
          QuizModel(question: 'Senjata Mandau merupakan senjata khas suku Dayak dari pulau...', correctAnswer: 'Kalimantan', options: ['Kalimantan', 'Sumatra', 'Sulawesi', 'Papua']),
          QuizModel(question: 'Senjata Badik merupakan senjata tradisional dari suku Bugis di...', correctAnswer: 'Sulawesi Selatan', options: ['Sulawesi Selatan', 'Sulawesi Utara', 'Sultra', 'Sulteng']),
          QuizModel(question: 'Senjata tradisional khas Madura berbentuk bulan sabit dinamakan...', correctAnswer: 'Clurit', options: ['Clurit', 'Keris', 'Kujang', 'Sumpit']),
          QuizModel(question: 'Senjata tradisional Golok sangat lekat dengan masyarakat...', correctAnswer: 'Betawi', options: ['Betawi', 'Batak', 'Toraja', 'Dayak']),
          QuizModel(question: 'Senjata tradisional Kurambik berbentuk kuku harimau berasal dari...', correctAnswer: 'Sumatra Barat', options: ['Sumatra Barat', 'Aceh', 'Jambi', 'Lampung']),
          QuizModel(question: 'Senjata tradisional Piso Surrit berasal dari suku Batak Aro di...', correctAnswer: 'Sumatra Utara', options: ['Sumatra Utara', 'Sumatra Barat', 'Riau', 'Bengkulu']),
          QuizModel(question: 'Senjata Sumpit digunakan dengan cara ditiup oleh suku...', correctAnswer: 'Dayak', options: ['Dayak', 'Jawa', 'Bugis', 'Asmat']),
          QuizModel(question: 'Senjata Pedang Jenawi berasal dari provinsi...', correctAnswer: 'Riau', options: ['Riau', 'Jambi', 'Bangka', 'Sumsel']),
          QuizModel(question: 'Senjata Parang Salawaku khas dari daerah...', correctAnswer: 'Maluku', options: ['Maluku', 'Papua', 'NTT', 'Bali']),
          QuizModel(question: 'Senjata Klewang berbentuk mirip parang berasal dari...', correctAnswer: 'Sumatra', options: ['Sumatra', 'Jawa', 'Bali', 'Sulawesi']),
          QuizModel(question: 'Senjata Sundang berbentuk mirip keris lebar berasal dari...', correctAnswer: 'Sulawesi', options: ['Sulawesi', 'Kalimantan', 'Papua', 'Jawa']),
          QuizModel(question: 'Senjata Tulup khas ditiup berasal dari suku Sasak di...', correctAnswer: 'Lombok (NTB)', options: ['Lombok (NTB)', 'Bali', 'Sumba', 'Flores']),
        ]
      },
      7: {
        'name': 'Flora & Fauna Endemik',
        'desc': 'Tumbuhan dan hewan asli Indonesia',
        'icon': Icons.pets_rounded,
        'color': const Color(0xFF009688),
        'questions': [
          QuizModel(question: 'Kadal terbesar di dunia yang hanya ada di Indonesia adalah...', correctAnswer: 'Komodo', options: ['Komodo', 'Iguana', 'Biawak', 'Buaya']),
          QuizModel(question: 'Bunga raksasa langka khas Bengkulu dinamakan...', correctAnswer: 'Rafflesia Arnoldii', options: ['Rafflesia Arnoldii', 'Anggrek Hitam', 'Bunga Cempaka', 'Bunga Melati']),
          QuizModel(question: 'Hewan Burung Cendrawasih yang sangat indah berasal dari...', correctAnswer: 'Papua', options: ['Papua', 'Maluku', 'Sulawesi', 'Kalimantan']),
          QuizModel(question: 'Kera besar berambut merah khas Kalimantan & Sumatra adalah...', correctAnswer: 'Orangutan', options: ['Orangutan', 'Bekantan', 'Kera Gibon', 'Tarsius']),
          QuizModel(question: 'Hewan Bekantan berhidung panjang endemik dari pulau...', correctAnswer: 'Kalimantan', options: ['Kalimantan', 'Sumatra', 'Jawa', 'Sulawesi']),
          QuizModel(question: 'Bunga nasional Indonesia yang dijuluki "Puspa Bangsa" adalah...', correctAnswer: 'Melati Putih', options: ['Melati Putih', 'Anggrek Bulan', 'Rafflesia', 'Mawar']),
          QuizModel(question: 'Taman Nasional Ujung Kulon melindungi hewan langka yaitu...', correctAnswer: 'Badak Bercula Satu', options: ['Badak Bercula Satu', 'Gajah', 'Harimau', 'Banteng']),
          QuizModel(question: 'Tarsius primate terkecil di dunia habitatnya ada di pulau...', correctAnswer: 'Sulawesi', options: ['Sulawesi', 'Jawa', 'Sumatra', 'Bali']),
          QuizModel(question: 'Burung Anoa dan Babi Rusa merupakan hewan endemik pulau...', correctAnswer: 'Sulawesi', options: ['Sulawesi', 'Kalimantan', 'Papua', 'Sumatra']),
          QuizModel(question: 'Harimau terakhir yang tersisa di Indonesia adalah...', correctAnswer: 'Harimau Sumatra', options: ['Harimau Sumatra', 'Harimau Jawa', 'Harimau Bali', 'Harimau Kalimantan']),
          QuizModel(question: 'Tumbuhan Anggrek Hitam langka dapat ditemukan di...', correctAnswer: 'Kalimantan Timur', options: ['Kalimantan Timur', 'Jawa Barat', 'Papua', 'NTT']),
          QuizModel(question: 'Pohon Cendana yang harum tumbuh subur di provinsi...', correctAnswer: 'Nusa Tenggara Timur', options: ['Nusa Tenggara Timur', 'Bali', 'Maluku', 'Papua']),
          QuizModel(question: 'Hewan Gajah Sumatra memiliki habitat terlindungi di Taman Nasional...', correctAnswer: 'Way Kambas', options: ['Way Kambas', 'Ujung Kulon', 'Baluran', 'Komodo']),
          QuizModel(question: 'Bunga "Puspa Pesona" Indonesia adalah...', correctAnswer: 'Anggrek Bulan', options: ['Anggrek Bulan', 'Melati', 'Rafflesia', 'Kantil']),
          QuizModel(question: 'Burung Jalak Bali merupakan burung endemik pulau...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Jawa', 'Sumba']),
        ]
      },
      8: {
        'name': 'Tarian Tradisional',
        'desc': 'Seni tari daerah seluruh Nusantara',
        'icon': Icons.theater_comedy_rounded,
        'color': const Color(0xFF673AB7),
        'questions': [
          QuizModel(question: 'Tari Saman yang serempak berasal dari daerah...', correctAnswer: 'Aceh', options: ['Aceh', 'Sumatra Utara', 'Padang', 'Riau']),
          QuizModel(question: 'Tari Kecak yang diiringi seruan "Cak Cak Cak" berasal dari...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Jawa Timur', 'NTT']),
          QuizModel(question: 'Tari Jaipong merupakan tarian khas masyarakat...', correctAnswer: 'Sunda (Jawa Barat)', options: ['Sunda (Jawa Barat)', 'Jawa Tengah', 'Betawi', 'Madura']),
          QuizModel(question: 'Tari Pendet berfungsi sebagai tari penyambutan tamu dari...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Jawa', 'Papua']),
          QuizModel(question: 'Tari Piring membawa piring di kedua tangan berasal dari...', correctAnswer: 'Sumatra Barat', options: ['Sumatra Barat', 'Aceh', 'Jambi', 'Riau']),
          QuizModel(question: 'Tari Tor-Tor merupakan tarian ritual khas suku Batak di...', correctAnswer: 'Sumatra Utara', options: ['Sumatra Utara', 'Sumatra Barat', 'Aceh', 'Lampung']),
          QuizModel(question: 'Tari Merak menggambarkan keindahan burung merak berasal dari...', correctAnswer: 'Jawa Barat', options: ['Jawa Barat', 'Jawa Tengah', 'Bali', 'DKI Jakarta']),
          QuizModel(question: 'Tari Reog Ponorogo menggunakan topeng raksasa berasal dari...', correctAnswer: 'Jawa Timur', options: ['Jawa Timur', 'Jawa Tengah', 'DIY', 'Bali']),
          QuizModel(question: 'Tari Topeng Betawi berasal dari provinsi...', correctAnswer: 'DKI Jakarta', options: ['DKI Jakarta', 'Jawa Barat', 'Banten', 'Jawa Tengah']),
          QuizModel(question: 'Tari Serimpi merupakan tarian sakral keraton dari...', correctAnswer: 'Yogyakarta & Surakarta', options: ['Yogyakarta & Surakarta', 'Bali', 'Sunda', 'Cirebon']),
          QuizModel(question: 'Tari Kipas Pakarena berasal dari daerah...', correctAnswer: 'Gowa (Sulsel)', options: ['Gowa (Sulsel)', 'Manado', 'Sultra', 'Palu']),
          QuizModel(question: 'Tari Cakalele merupakan tari perang tradisional dari...', correctAnswer: 'Maluku', options: ['Maluku', 'Papua', 'NTT', 'Bali']),
          QuizModel(question: 'Tari Yospan merupakan tarian pergaulan dari daerah...', correctAnswer: 'Papua', options: ['Papua', 'Maluku', 'Sulawesi', 'NTT']),
          QuizModel(question: 'Tari Legong ditarikan oleh penari wanita dari...', correctAnswer: 'Bali', options: ['Bali', 'Lombok', 'Jawa Timur', 'NTT']),
          QuizModel(question: 'Tari Bedhaya ditarikan oleh penari berjumlah...', correctAnswer: '9 Orang', options: ['9 Orang', '5 Orang', '7 Orang', '12 Orang']),
        ]
      },
      9: {
        'name': 'Bahasa & Suku Bangsa',
        'desc': 'Ragam suku dan bahasa daerah',
        'icon': Icons.record_voice_over_rounded,
        'color': const Color(0xFF3F51B5),
        'questions': [
          QuizModel(question: 'Bahasa persatuan nasional bangsa Indonesia adalah...', correctAnswer: 'Bahasa Indonesia', options: ['Bahasa Indonesia', 'Bahasa Jawa', 'Bahasa Melayu', 'Bahasa Inggris']),
          QuizModel(question: 'Suku bangsa dengan populasi terbesar di Indonesia adalah...', correctAnswer: 'Suku Jawa', options: ['Suku Jawa', 'Suku Sunda', 'Suku Batak', 'Suku Bugis']),
          QuizModel(question: 'Suku Asmat dan Suku Dani mendiami wilayah pulau...', correctAnswer: 'Papua', options: ['Papua', 'Maluku', 'Sulawesi', 'Kalimantan']),
          QuizModel(question: 'Suku Baduy terletak di pedalaman provinsi...', correctAnswer: 'Banten', options: ['Banten', 'Jawa Barat', 'DKI Jakarta', 'Jawa Tengah']),
          QuizModel(question: 'Suku Dayak merupakan suku asli penghuni pulau...', correctAnswer: 'Kalimantan', options: ['Kalimantan', 'Sumatra', 'Sulawesi', 'Papua']),
          QuizModel(question: 'Kata "Matur Nuwun" dalam bahasa Jawa artinya...', correctAnswer: 'Terima Kasih', options: ['Terima Kasih', 'Sama-sama', 'Selamat Pagi', 'Sampai Jumpa']),
          QuizModel(question: 'Kata "Hatur Nuhun" dalam bahasa Sunda artinya...', correctAnswer: 'Terima Kasih', options: ['Terima Kasih', 'Maaf', 'Apa Kabar', 'Silakan']),
          QuizModel(question: 'Suku Bugis dan Makassar merupakan suku asal provinsi...', correctAnswer: 'Sulawesi Selatan', options: ['Sulawesi Selatan', 'Sulawesi Utara', 'Sulteng', 'Sultra']),
          QuizModel(question: 'Bahasa daerah yang paling banyak dituturkan di Jawa Barat adalah...', correctAnswer: 'Bahasa Sunda', options: ['Bahasa Sunda', 'Bahasa Jawa', 'Bahasa Betawi', 'Bahasa Cirebon']),
          QuizModel(question: 'Suku Minangkabau menganut sistem kekerabatan garis ibu yaitu...', correctAnswer: 'Matrilineal', options: ['Matrilineal', 'Patrilineal', 'Parental', 'Bilateral']),
          QuizModel(question: 'Suku Batak menganut sistem kekerabatan garis ayah yaitu...', correctAnswer: 'Patrilineal', options: ['Patrilineal', 'Matrilineal', 'Parental', 'Bilateral']),
          QuizModel(question: 'Salam "Horas!" merupakan salam khas dari suku...', correctAnswer: 'Batak', options: ['Batak', 'Minang', 'Nias', 'Melayu']),
          QuizModel(question: 'Suku Sasak merupakan suku asli yang mendiami pulau...', correctAnswer: 'Lombok', options: ['Lombok', 'Bali', 'Sumbawa', 'Flores']),
          QuizModel(question: 'Suku Tengger mendiami kawasan gunung berapi aktif yaitu...', correctAnswer: 'Gunung Bromo', options: ['Gunung Bromo', 'Gunung Merapi', 'Gunung Rinjani', 'Gunung Agung']),
          QuizModel(question: 'Suku Mentawai berada di kepulauan provinsi...', correctAnswer: 'Sumatra Barat', options: ['Sumatra Barat', 'Sumatra Utara', 'Riau', 'Bengkulu']),
        ]
      },
      10: {
        'name': 'Olahraga & Prestasi',
        'desc': 'Pencak silat, atlet, & rekor nasional',
        'icon': Icons.sports_soccer_rounded,
        'color': const Color(0xFFD84315),
        'questions': [
          QuizModel(question: 'Seni bela diri asli warisan leluhur Indonesia adalah...', correctAnswer: 'Pencak Silat', options: ['Pencak Silat', 'Karate', 'Taekwondo', 'Judo']),
          QuizModel(question: 'Ajang pesta olahraga terbesar se-Indonesia dinamakan...', correctAnswer: 'PON (Pekan Olahraga Nasional)', options: ['PON (Pekan Olahraga Nasional)', 'SEA Games', 'Asian Games', 'Olimpiade']),
          QuizModel(question: 'Cabang olahraga yang paling banyak menyumbang emas Olimpiade untuk Indonesia adalah...', correctAnswer: 'Bulutangkis', options: ['Bulutangkis', 'Angkat Besi', 'Panahan', 'Pencak Silat']),
          QuizModel(question: 'Pasangan ganda putra bulutangkis legendaris julukan "The Minions" adalah...', correctAnswer: 'Marcus / Kevin', options: ['Marcus / Kevin', 'Ahsan / Hendra', 'Fajar / Rian', 'Tontowi / Liliyana']),
          QuizModel(question: 'Ganda putri bulutangkis peraih emas Olimpiade Tokyo 2020 adalah...', correctAnswer: 'Greysia Polii / Apriyani Rahayu', options: ['Greysia Polii / Apriyani Rahayu', 'Susi Susanti', 'Liliyana Natsir', 'Verawaty']),
          QuizModel(question: 'Pebulu tangkis tunggal putri pertama Indonesia peraih emas Olimpiade 1992 adalah...', correctAnswer: 'Susi Susanti', options: ['Susi Susanti', 'Mia Audina', 'Yuni Kartika', 'Gregoria Mariska']),
          QuizModel(question: 'Pebulu tangkis tunggal putra peraih emas Olimpiade Barcelona 1992 adalah...', correctAnswer: 'Alan Budikusuma', options: ['Alan Budikusuma', 'Taufik Hidayat', 'Rudy Hartono', 'Liem Swie King']),
          QuizModel(question: 'Pebulu tangkis peraih emas Olimpiade Athens 2004 tunggal putra adalah...', correctAnswer: 'Taufik Hidayat', options: ['Taufik Hidayat', 'Sony Dwi Kuncoro', 'Simon Santoso', 'Anthony Ginting']),
          QuizModel(question: 'Stadion olahraga terbesar di Indonesia terletak di Jakarta yaitu...', correctAnswer: 'Stadion Gelora Bung Karno (GBK)', options: ['Stadion Gelora Bung Karno (GBK)', 'Stadion JIS', 'Stadion GBT', 'Stadion Manahan']),
          QuizModel(question: 'Tradisi Lompat Batu (Fahombo) berasal dari daerah...', correctAnswer: 'Nias', options: ['Nias', 'Mentawai', 'Sumba', 'Rote']),
          QuizModel(question: 'Pelari tercepat Indonesia (Lari 100m) Juara Dunia Junior 2018 adalah...', correctAnswer: 'Lalu Muhammad Zohri', options: ['Lalu Muhammad Zohri', 'Suryo Agung', 'M. Yusuph', 'Sudirman Hadi']),
          QuizModel(question: 'Olahraga Pacu Jalur merupakan perlombaan dayung tradisional dari...', correctAnswer: 'Riau', options: ['Riau', 'Jambi', 'Sumsel', 'Kalbar']),
          QuizModel(question: 'Olahraga Karapan Sapi berasal dari daerah...', correctAnswer: 'Madura', options: ['Madura', 'Bali', 'Lombok', 'Sumbawa']),
          QuizModel(question: 'Pencak silat resmi diakui sebagai warisan budaya takbenda oleh...', correctAnswer: 'UNESCO', options: ['UNESCO', 'UNICEF', 'WHO', 'PBB']),
          QuizModel(question: 'Kompetisi liga sepak bola kasta tertinggi di Indonesia dinamakan...', correctAnswer: 'Liga 1', options: ['Liga 1', 'Liga 2', 'Piala Presiden', 'Copa Indonesia']),
        ]
      },
    };
  }
}

// -----------------------------------------------------------------------------
// QUIZ PROVIDER (WITH REVIEW ANSWER FEATURE)
// -----------------------------------------------------------------------------
class QuizProvider with ChangeNotifier {
  List<QuizModel> _questions = [];
  List<UserAnswerModel> _userAnswers = [];
  int _currentIndex = 0;
  int _score = 0;
  int _timeBonus = 0;
  bool _quizStarted = false;
  int _selectedCategory = 0;
  String _currentCategoryName = '';

  int _timerDuration = 15;
  int _currentStreak = 0;
  int _bestStreak = 0;

  List<QuizModel> get questions => _questions;
  List<UserAnswerModel> get userAnswers => _userAnswers;
  int get currentIndex => _currentIndex;
  int get score => _score;
  int get timeBonus => _timeBonus;
  bool get quizStarted => _quizStarted;
  String get currentCategoryName => _currentCategoryName;
  bool get finished => _quizStarted && _currentIndex >= _questions.length;

  int get timerDuration => _timerDuration;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;

  int get correctCount => _userAnswers.where((a) => a.isCorrect).length;
  int get wrongCount => _userAnswers.where((a) => !a.isCorrect).length;

  String get grade {
    if (_score >= 260) return 'A+';
    if (_score >= 200) return 'B';
    if (_score >= 140) return 'C';
    return 'D';
  }

  void startQuiz(int categoryId) {
    _selectedCategory = categoryId;
    _quizStarted = true;
    _score = 0;
    _timeBonus = 0;
    _currentIndex = 0;
    _userAnswers = [];
    _currentStreak = 0;
    _bestStreak = 0;

    final categoryData = LocalQuizData.getCategoryData()[categoryId];
    _currentCategoryName = categoryData?['name'] ?? 'Kuis General';

    List<QuizModel> rawQuestions = List.from(categoryData?['questions'] ?? []);
    rawQuestions.shuffle();
    _questions = rawQuestions;

    for (var q in _questions) {
      q.options.shuffle();
    }

    notifyListeners();
  }

  void answer(String selectedAnswer, BuildContext context, {int elapsedSeconds = 0}) {
    if (finished || _questions.isEmpty) return;

    QuizModel currentQ = _questions[_currentIndex];
    bool isCorrect = selectedAnswer == currentQ.correctAnswer;

    if (isCorrect) {
      _score += 20;
      _currentStreak++;
      if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;

      int bonus = 0;
      if (elapsedSeconds <= 3) {
        bonus = 10;
      } else if (elapsedSeconds <= 7) {
        bonus = 5;
      } else if (elapsedSeconds <= 12) {
        bonus = 2;
      }
      _timeBonus += bonus;
      _score += bonus;
    } else {
      _currentStreak = 0;
    }

    _userAnswers.add(UserAnswerModel(
      question: currentQ,
      selectedAnswer: selectedAnswer,
      isCorrect: isCorrect,
    ));

    if (_currentIndex == _questions.length - 1) {
      Provider.of<AuthProvider>(context, listen: false)
          .addQuizHistory(_currentCategoryName, _score, grade);
    }

    nextQuestion();
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void backToCategories() {
    _quizStarted = false;
    notifyListeners();
  }

  void restart() {
    startQuiz(_selectedCategory);
  }

  void setTimerDuration(int seconds) {
    _timerDuration = seconds;
    notifyListeners();
  }

}

// -----------------------------------------------------------------------------
// SCREEN: AUTHENTICATION
// -----------------------------------------------------------------------------
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);

    String? error = isLogin
        ? auth.login(_emailController.text, _passwordController.text)
        : auth.register(_nameController.text, _emailController.text, _passwordController.text);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.flag_rounded, size: 50, color: Color(0xFFE53935)),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Kuis Nusantara 🇮🇩',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isLogin ? 'Masuk untuk mulai bermain' : 'Daftar akun baru kamu',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 28),
                    if (!isLogin) ...[
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      validator: (v) => v != null && v.contains('@') ? null : 'Email tidak valid',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      validator: (v) => v != null && v.trim().length >= 3 ? null : 'Password min 3 karakter',
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _submit,
                        child: Text(
                          isLogin ? 'MASUK' : 'DAFTAR AKUN',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => setState(() => isLogin = !isLogin),
                      child: Text(
                        isLogin ? 'Belum punya akun? Daftar' : 'Sudah punya akun? Masuk',
                        style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MAIN NAVIGATION WITH BERANDA TAB
// -----------------------------------------------------------------------------
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(onNavigateTab: _navigateToTab),
      const QuizMainWrapper(),
      const LeaderboardScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFFE53935),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.quiz_outlined), activeIcon: Icon(Icons.quiz), label: 'Kuis'),
            BottomNavigationBarItem(icon: Icon(Icons.emoji_events_outlined), activeIcon: Icon(Icons.emoji_events), label: 'Leaderboard'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Akun Saya'),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 0: HOME / BERANDA SCREEN
// -----------------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  final Function(int) onNavigateTab;
  const HomeScreen({super.key, required this.onNavigateTab});

  static const List<String> _dailyFacts = [
    'Indonesia memiliki 17.000+ pulau & 700+ bahasa daerah!',
    'Rafflesia Arnoldii adalah bunga terbesar di dunia.',
    'Komodo hanya ditemukan di Indonesia.',
    'Candi Borobudur adalah candi Buddha terbesar di dunia.',
    'Batik diakui UNESCO sebagai warisan budaya dunia.',
    'Indonesia adalah negara kepulauan terbesar di dunia.',
    'Wayang Kulit diakui UNESCO sebagai Masterpiece.',
    'Gamelan berasal dari Jawa & Bali sejak abad ke-8.',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final xpProgress = auth.xpProgress;
    final xpNeeded = auth.xpForNextLevel - ((auth.level - 1) * 150);
    final progressRatio = (xpProgress / xpNeeded).clamp(0.0, 1.0);
    final todayFact = _dailyFacts[DateTime.now().day % _dailyFacts.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis Nusantara', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFB71C1C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Selamat Datang, ${user?.name ?? 'Pemain'}!', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),
                      const Text('Jelajahi wawasan Nusantara melalui kuis interaktif!', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFFE53935), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () => onNavigateTab(1),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Mulai Kuis Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFFF6F00)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text('${auth.level}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Level ${auth.level}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: progressRatio,
                                    minHeight: 8,
                                    backgroundColor: Colors.grey.shade200,
                                    color: const Color(0xFFE53935),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('$xpProgress / $xpNeeded XP menuju Level ${auth.level + 1}', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildQuickStat(Icons.quiz_rounded, '${auth.totalQuizzesPlayed}', 'Kuis', Colors.blue),
                          _buildQuickStat(Icons.emoji_events_rounded, '${auth.bestScoreAllTime}', 'Skor Terbaik', Colors.amber),
                          _buildQuickStat(Icons.auto_awesome_rounded, '${auth.achievements.where((a) => a['unlocked'] == true).length}', 'Prestasi', Colors.purple),
                          _buildQuickStat(Icons.stars_rounded, '${auth.xp}', 'Total XP', Colors.teal),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.lightbulb_rounded, color: Colors.orange.shade700, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(todayFact, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text('Akses Cepat Menu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                const SizedBox(height: 16),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.3,
                  children: [
                    _buildMenuCard(title: 'Kuis Nusantara', subtitle: '10 Kategori', icon: Icons.quiz_rounded, color: Colors.orange, onTap: () => onNavigateTab(1)),
                    _buildMenuCard(title: 'Leaderboard', subtitle: 'Peringkat Terbaik', icon: Icons.emoji_events_rounded, color: Colors.amber.shade700, onTap: () => onNavigateTab(2)),
                    _buildMenuCard(title: 'Info Edukasi', subtitle: 'Fakta Unik RI', icon: Icons.menu_book_rounded, color: Colors.blue, onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const EducationInfoScreen()));
                    }),
                    _buildMenuCard(title: 'Profil Saya', subtitle: 'Riwayat Kuis', icon: Icons.person_rounded, color: Colors.purple, onTap: () => onNavigateTab(3)),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 8,
            right: 12,
            child: Opacity(
              opacity: 0.35,
              child: Text(
                'By: Arfan Aysel & Muhammad Alif Faturahman (XII RPL 1)',
                style: const TextStyle(fontSize: 10, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
      ],
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MODAL FITUR BARU: INFO EDUKASI NUSANTARA
// -----------------------------------------------------------------------------
class EduFact {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const EduFact({required this.title, required this.description, required this.icon, required this.color});
}

final List<Map<String, dynamic>> _eduCategories = [
  {
    'name': 'Geografi',
    'icon': Icons.public_rounded,
    'color': const Color(0xFF2E7D32),
    'facts': [
      EduFact(title: '17.000+ Pulau', description: 'Indonesia memiliki lebih dari 17.000 pulau yang membentang dari Sabang sampai Merauke, menjadikannya negara kepulauan terbesar di dunia. Dari jumlah tersebut, hanya sekitar 6.000 pulau yang berpenghuni, sementara sisanya masih alami dan tidak dihuni manusia. Pulau terbesar adalah Kalimantan, Sumatra, Papua, Sulawesi, dan Jawa yang juga menjadi pusat populasi dan ekonomi.', icon: Icons.public_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: '700+ Bahasa Daerah', description: 'Dengan lebih dari 700 bahasa daerah yang masih aktif digunakan hingga saat ini, Indonesia menempati peringkat kedua setelah Papua Nugini dalam hal keragaman bahasa di dunia. Bahasa Jawa menjadi yang paling banyak digunakan dengan sekitar 80 juta penutur, diikuti Bahasa Sunda dan Bahasa Melayu. Sayangnya, UNESCO mencatat bahwa puluhan bahasa daerah di Indonesia terancam punah karena semakin sedikit penutur aslinya.', icon: Icons.language_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: 'Garis Pantai Terpanjang', description: 'Indonesia memiliki garis pantai terpanjang keempat di dunia setelah Kanada, Norwegia, dan Rusia, yaitu sekitar 99.083 kilometer. Panjangnya garis pantai ini membuat Indonesia kaya akan ekosistem pesisir seperti terumbu karang, hutan mangrove, dan padang lamun. Potensi kelautan Indonesia sangat besar, namun sayangnya masih banyak yang belum dimanfaatkan secara optimal.', icon: Icons.waves_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: 'Cincin Api Pasifik', description: 'Indonesia terletak di kawasan Cincin Api Pasifik (Ring of Fire), yaitu jalur gunung berapi aktif yang mengelilingi Samudra Pasifik. Negara kita memiliki lebih dari 130 gunung berapi aktif, terbanyak di dunia. Letusan dahsyat seperti Gunung Tambora (1815) dan Gunung Krakatau (1883) tercatat dalam sejarah dunia. Meskipun rawan bencana, tanah vulkanik membuat pertanian di Indonesia sangat subur.', icon: Icons.volcano_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: 'Hutan Mangrove Terluas', description: 'Indonesia memiliki hutan mangrove terluas di dunia, mencakup sekitar 23% dari total mangrove dunia atau sekitar 3,3 juta hektar. Hutan mangrove berfungsi sebagai pelindung alami dari abrasi pantai dan tsunami, serta menjadi habitat bagi berbagai biota laut seperti udang, ikan, dan kepiting. Sayangnya, luas mangrove Indonesia terus menyusut akibat konversi lahan tambak dan pembangunan.', icon: Icons.forest_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: 'Zona Waktu Terbanyak', description: 'Indonesia membentang sepanjang 3.977 mil dari barat ke timur, sehingga wilayahnya dibagi menjadi tiga zona waktu: WIB (Waktu Indonesia Barat), WITA (Waktu Indonesia Tengah), dan WIT (Waktu Indonesia Timur). Pembagian ini sudah diterapkan sejak tahun 1964 berdasarkan Keputusan Presiden. Perbedaan waktu antara Sabang (Aceh) dan Merauke (Papua) mencapai sekitar 3 jam.', icon: Icons.schedule_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: 'Segitiga Terumbu Karang', description: 'Indonesia berada di pusat Segitiga Terumbu Karang Dunia (Coral Triangle), bersama dengan Malaysia, Filipina, Papua Nugini, Timor Leste, dan Kepulauan Solomon. Wilayah ini memiliki keanekaragaman hayati laut tertinggi di dunia, dengan lebih dari 500 spesies karang dan 2.000 spesies ikan. Raja Ampat di Papua Barat menjadi destinasi menyelam kelas dunia karena keindahan terumbu karangnya.', icon: Icons.travel_explore_rounded, color: Color(0xFF2E7D32)),
      EduFact(title: 'Danau Vulkanik Terbesar', description: 'Danau Toba di Sumatera Utara adalah danau vulkanik terbesar di dunia, terbentuk dari letusan supervulkanik sekitar 74.000 tahun yang lalu. Letusan tersebut adalah yang terbesar dalam 25 juta tahun terakhir dan menyebabkan musim dingin global selama bertahun-tahun. Di tengah Danau Toba terdapat Pulau Samosir yang luasnya hampir sebesar Singapura. Kini Danau Toba menjadi salah satu destinasi wisata super prioritas Indonesia.', icon: Icons.water_rounded, color: Color(0xFF2E7D32)),
    ],
  },
  {
    'name': 'Budaya',
    'icon': Icons.groups_rounded,
    'color': const Color(0xFFE65100),
    'facts': [
      EduFact(title: 'Wayang Kulit', description: 'Wayang kulit telah diakui UNESCO sebagai Masterpiece of Oral and Intangible Heritage of Humanity sejak tahun 2003. Kesenian tradisional ini menggunakan boneka kulit yang dimainkan oleh seorang dalang di balik layar dengan penerangan lampu minyak. Pertunjukan wayang biasanya mengangkat cerita dari epik Ramayana dan Mahabharata yang sudah diadaptasi dengan nilai-nilai lokal Indonesia. Wayang tidak hanya hiburan, tetapi juga sarana pendidikan moral dan spiritual.', icon: Icons.theater_comedy_rounded, color: Color(0xFFE65100)),
      EduFact(title: 'Batik Warisan Dunia', description: 'Batik Indonesia diakui UNESCO sebagai Warisan Budaya Takbenda (Intangible Cultural Heritage) pada tanggal 2 Oktober 2009, yang kini diperingati sebagai Hari Batik Nasional. Setiap motif batik memiliki filosofi mendalam, seperti motif Parang yang melambangkan semangat tidak pernah menyerah, dan motif Kawung yang melambangkan keadilan. Indonesia memiliki ribuan motif batik dari berbagai daerah seperti Pekalongan, Solo, Yogyakarta, Cirebon, dan Madura.', icon: Icons.palette_rounded, color: Color(0xFFE65100)),
      EduFact(title: 'Rumah Adat Beragam', description: 'Indonesia memiliki puluhan rumah adat yang tersebar dari Sabang hingga Merauke, masing-masing dengan arsitektur unik yang mencerminkan kearifan lokal. Rumah Gadang dari Sumatera Barat memiliki atap gonjong yang melambangkan tanduk kerbau. Rumah Honai dari Papua berbentuk bundar dengan atap jerami untuk menahan dinginnya pegunungan. Rumah Betang dari Kalimantan adalah rumah panggung panjang yang bisa dihuni puluhan keluarga sekaligus.', icon: Icons.home_rounded, color: Color(0xFFE65100)),
      EduFact(title: 'Tari Tradisional', description: 'Indonesia memiliki lebih dari 300 tarian tradisional yang masing-masing memiliki gerakan, kostum, dan makna filosofis tersendiri. Tari Kecak dari Bali dimainkan puluhan penari laki-laki dengan suara "cak cak cak" yang memukau wisatawan dunia. Tari Saman dari Aceh dikenal dengan gerakan tangan yang cepat dan kompak, sehingga dinobatkan sebagai tarian tercepat di dunia. Tari Pendet dari Bali awalnya adalah tarian sakral untuk menyambut para dewa di pura.', icon: Icons.music_note_rounded, color: Color(0xFFE65100)),
      EduFact(title: 'Upacara Adat Unik', description: 'Setiap daerah di Indonesia memiliki upacara adat yang sarat makna dan nilai filosofis. Rambu Solo di Tana Toraja adalah upacara pemakaman megah yang bisa berlangsung berhari-hari dengan biaya hingga miliaran rupiah. Ngaben di Bali adalah upacara kremasi yang dipercaya membebaskan roh dari ikatan duniawi. Sekaten di Yogyakarta diadakan setiap tahun untuk memperingati Maulid Nabi, lengkap dengan pasar malam dan gunungan hasil bumi.', icon: Icons.celebration_rounded, color: Color(0xFFE65100)),
      EduFact(title: 'Alat Musik Tradisional', description: 'Indonesia kaya akan alat musik tradisional yang beragam bentuk dan bunyinya. Angklung dari Jawa Barat terbuat dari bambu dan dimainkan dengan digoyangkan, telah diakui UNESCO sebagai warisan dunia. Gamelan dari Jawa dan Bali adalah ensambel musik yang terdiri dari berbagai instrumen perkusi seperti gong, kenong, dan saron. Sasando dari NTT adalah alat musik petik unik yang terbuat dari daun lontar, dan Tifa dari Papua mirip dengan gendang.', icon: Icons.music_note_rounded, color: Color(0xFFE65100)),
      EduFact(title: 'Pencak Silat', description: 'Pencak Silat adalah seni bela diri tradisional Indonesia yang telah diakui UNESCO sebagai Warisan Budaya Takbenda pada tahun 2019. Setiap daerah memiliki aliran silat khasnya sendiri, seperti Silat Cimande dari Jawa Barat, Silat Minangkabau dari Sumatera Barat, dan Silat Betawi dari Jakarta. Silat tidak hanya mengajarkan teknik bertarung, tetapi juga nilai-nilai spiritual, etika, dan filosofi kehidupan. Kini silat mulai dipertandingkan di kancah internasional.', icon: Icons.sports_martial_arts_rounded, color: Color(0xFFE65100)),
    ],
  },
  {
    'name': 'Sejarah',
    'icon': Icons.history_rounded,
    'color': const Color(0xFF1565C0),
    'facts': [
      EduFact(title: 'Kerajaan Majapahit', description: 'Majapahit adalah kerajaan Hindu-Buddha terbesar di Nusantara yang mencapai puncak kejayaan pada abad ke-14 di bawah pemerintahan Hayam Wuruk (1350-1389) dengan Patih Gajah Mada sebagai panglima perangnya. Sumpah Palapa yang diucapkan Gajah Mada menjadi bukti tekad menyatukan Nusantara. Wilayah kekuasaan Majapahit membentang dari Sumatera hingga Papua, menjadikannya salah satu kerajaan terbesar dalam sejarah Asia Tenggara. Kerajaan ini runtuh pada awal abad ke-16 karena berbagai faktor internal dan eksternal.', icon: Icons.account_balance_rounded, color: Color(0xFF1565C0)),
      EduFact(title: 'Sumpah Pemuda 1928', description: 'Sumpah Pemuda yang dicetuskan pada 28 Oktober 1928 menjadi tonggak sejarah penting dalam pergerakan kemerdekaan Indonesia. Dalam Kongres Pemuda II yang digelar di Jakarta, para pemuda dari berbagai organisasi daerah mengikrarkan satu tanah air, satu bangsa, dan satu bahasa: Indonesia. Momen ini menjadi bukti bahwa meskipun berasal dari latar belakang suku dan daerah yang berbeda, para pemuda mampu bersatu demi cita-cita kemerdekaan. Setiap tahun, tanggal 28 Oktober diperingati sebagai Hari Sumpah Pemuda.', icon: Icons.flag_rounded, color: Color(0xFF1565C0)),
      EduFact(title: 'Proklamasi 1945', description: 'Proklamasi kemerdekaan Indonesia dibacakan oleh Soekarno dan didampingi Mohammad Hatta pada tanggal 17 Agustus 1945 pukul 10.00 WIB di Jalan Pegangsaan Timur No. 56, Jakarta. Naskah proklamasi diketik oleh Sayuti Melik menggunakan mesin tik yang dipinjam dari kantor perwakilan Jerman. Peristiwa bersejarah ini terjadi setelah kekalahan Jepang dalam Perang Dunia II dan desakan para pemuda untuk segera memproklamasikan kemerdekaan, yang dikenal dengan peristiwa Rengasdengklok.', icon: Icons.auto_stories_rounded, color: Color(0xFF1565C0)),
      EduFact(title: 'Candi Borobudur', description: 'Candi Borobudur di Magelang, Jawa Tengah, adalah candi Buddha terbesar di dunia yang dibangun pada abad ke-9 oleh Dinasti Syailendra. Struktur candi terdiri dari 10 tingkat yang melambangkan tahapan menuju pencerahan dalam ajaran Buddha. Dinding candi dihiasi 2.672 panel relief yang jika disusun berjajar mencapai panjang 6 km. Candi ini sempat terkubur abu vulkanik selama berabad-abad hingga ditemukan kembali oleh Sir Thomas Stamford Raffles pada tahun 1814 dan kini menjadi situs warisan dunia UNESCO.', icon: Icons.temple_buddhist_rounded, color: Color(0xFF1565C0)),
      EduFact(title: 'Candi Prambanan', description: 'Candi Prambanan adalah kompleks candi Hindu terbesar di Indonesia yang dibangun pada abad ke-9 oleh Raja Rakai Pikatan dari Dinasti Sanjaya. Kompleks candi ini didedikasikan untuk Trimurti, tiga dewa utama Hindu: Brahma (pencipta), Wisnu (pemelihara), dan Siwa (pelebur). Candi utama setinggi 47 meter dipersembahkan untuk Siwa dan di dalamnya terdapat patung Siwa setinggi 3 meter. Relief cerita Ramayana dipahatkan pada pagar langkan di sekeliling candi.', icon: Icons.temple_hindu_rounded, color: Color(0xFF1565C0)),
      EduFact(title: 'Pahlawan Nasional', description: 'Indonesia memiliki banyak pahlawan nasional yang berjuang demi kemerdekaan dan kemajuan bangsa. Cut Nyak Dhien dari Aceh adalah pahlawan wanita yang memimpin perang gerilya melawan Belanda selama 30 tahun. Pattimura dari Maluku memimpin perlawanan rakyat Maluku melawan penjajahan Belanda pada tahun 1817. Pangeran Diponegoro dari Yogyakarta memimpin Perang Jawa (1825-1830) yang menjadi salah satu perlawanan terbesar terhadap Belanda. Ki Hajar Dewantara dikenal sebagai Bapak Pendidikan Indonesia dengan semboyannya "Tut Wuri Handayani".', icon: Icons.person_rounded, color: Color(0xFF1565C0)),
      EduFact(title: 'Reformasi 1998', description: 'Reformasi 1998 adalah gerakan sosial-politik besar yang menandai berakhirnya era Orde Baru di bawah kepemimpinan Presiden Soeharto setelah 32 tahun berkuasa. Gerakan ini dipicu oleh krisis moneter Asia 1997 yang menyebabkan harga kebutuhan pokok melambung tinggi dan pengangguran merajalela. Demonstrasi besar-besaran yang dilakukan mahasiswa dan masyarakat akhirnya memaksa Soeharto mundur pada 21 Mei 1998. Era reformasi membawa perubahan besar dalam sistem politik Indonesia, termasuk desentralisasi kekuasaan, kebebasan pers, dan pemilihan presiden langsung.', icon: Icons.change_circle_rounded, color: Color(0xFF1565C0)),
    ],
  },
  {
    'name': 'Kuliner',
    'icon': Icons.restaurant_rounded,
    'color': const Color(0xFFC62828),
    'facts': [
      EduFact(title: 'Rendang Juara Dunia', description: 'Rendang dari Sumatera Barat dinobatkan sebagai makanan terenak di dunia oleh CNN International pada tahun 2011 dan kembali pada tahun 2017. Hidangan berbahan dasar daging sapi ini dimasak perlahan dalam santan dan bumbu rempah selama berjam-jam hingga empuk dan kering. Proses memasak rendang mencerminkan filosofi masyarakat Minang: kesabaran, ketekunan, dan kebijaksanaan. Semakin lama dimasak, rendang semakin enak dan bisa bertahan hingga berminggu-minggu tanpa pengawet.', icon: Icons.set_meal_rounded, color: Color(0xFFC62828)),
      EduFact(title: 'Nasi Goreng Ikonik', description: 'Nasi goreng Indonesia dinobatkan sebagai hidangan terbaik kedua di dunia versi TasteAtlas tahun 2024. Hidangan sederhana ini dibuat dari nasi yang digoreng dengan bumbu dasar seperti bawang merah, bawang putih, kecap manis, dan cabai. Setiap daerah memiliki variasi nasi goreng yang unik, seperti Nasi Goreng Jawa yang menggunakan sambal terasi, Nasi Goreng Kambing khas Betawi, dan Nasi Goreng Hitam khas Makassar yang menggunakan tinta cumi. Nasi goreng juga menjadi salah satu menu favorit wisatawan mancanegara yang berkunjung ke Indonesia.', icon: Icons.rice_bowl_rounded, color: Color(0xFFC62828)),
      EduFact(title: 'Soto Beragam Variasi', description: 'Indonesia memiliki puluhan variasi soto yang tersebar di seluruh Nusantara, masing-masing dengan ciri khas tersendiri. Soto Betawi menggunakan santan dan susu dengan isian daging sapi dan jeroan. Soto Lamongan memiliki kuah kuning bening dengan taburan koya (kerupuk udang yang dihaluskan). Soto Banjar dari Kalimantan Selatan menggunakan ayam kampung dan disajikan dengan perkedel dan ketupat. Coto Makassar berbeda karena menggunakan kuah kacang yang kental. Setiap mangkuk soto mencerminkan kekayaan rempah dan budaya daerah asalnya.', icon: Icons.soup_kitchen_rounded, color: Color(0xFFC62828)),
      EduFact(title: 'Kopi Indonesia Mendunia', description: 'Indonesia adalah negara penghasil kopi terbesar keempat di dunia setelah Brasil, Vietnam, dan Kolombia. Kopi luwak asli Indonesia dikenal sebagai kopi termahal di dunia yang bisa mencapai harga jutaan rupiah per kilogram. Kopi arabika Gayo dari Aceh, Kopi Toraja dari Sulawesi, dan Kopi Kintamani dari Bali telah dikenal hingga mancanegara karena cita rasanya yang unik. Tradisi minum kopi di Indonesia juga beragam, dari kopi tubruk yang sederhana hingga kopi saring khas daerah.', icon: Icons.coffee_rounded, color: Color(0xFFC62828)),
      EduFact(title: 'Gudeg Yogya', description: 'Gudeg adalah makanan khas Yogyakarta yang terbuat dari nangka muda (gori) yang dimasak dengan santan dan gula aren selama 4-6 jam hingga menghasilkan warna cokelat kehitaman dan rasa manis yang khas. Proses memasak yang lama ini disebut "mbethek" dalam bahasa Jawa. Gudeg biasanya disajikan dengan nasi, ayam kampung, telur pindang, sambal goreng krecek, dan areh (kuah santan kental). Ada dua jenis gudeg: gudeg kering dari Yogya dan gudeg basah dari Solo yang lebih berkuah.', icon: Icons.restaurant_menu_rounded, color: Color(0xFFC62828)),
      EduFact(title: 'Sate Lengkap Nusantara', description: 'Sate adalah salah satu kuliner Indonesia yang paling dikenal di dunia, dengan berbagai variasi dari setiap daerah. Sate Madura menggunakan daging ayam atau kambing dengan bumbu kacang yang kental dan manis, disajikan dengan lontong dan acar. Sate Padang memiliki kuah kuning kental berbumbu kunyit dan disajikan dengan ketupat. Sate Lilit dari Bali unik karena daging ikan cincang dililitkan pada batang serai sebelum dibakar. Ada juga Sate Maranggi dari Purwakarta yang menggunakan daging sapi berbumbu kecap manis.', icon: Icons.flatware_rounded, color: Color(0xFFC62828)),
      EduFact(title: 'Jajanan Pasar Tradisional', description: 'Indonesia kaya akan jajanan pasar tradisional yang beragam warna, rasa, dan bentuk. Klepon adalah kue bulat dari tepung ketan berisi gula merah cair yang digulingkan di atas parutan kelapa. Kue lapis terdiri dari lapisan-lapisan berwarna-warni yang melambangkan kerukunan dalam keberagaman. Nagasari adalah kue berbungkus daun pisang berisi pisang di tengah adonan tepung beras dan santan. Getuk dari Jawa Tengah dibuat dari singkong rebus yang ditumbuk dan dicampur gula kelapa, kemudian dipotong-potong dan diberi taburan kelapa parut.', icon: Icons.cake_rounded, color: Color(0xFFC62828)),
    ],
  },
  {
    'name': 'Flora & Fauna',
    'icon': Icons.park_rounded,
    'color': const Color(0xFF00695C),
    'facts': [
      EduFact(title: 'Komodo Sang Naga Purba', description: 'Komodo (Varanus komodoensis) adalah spesies kadal terbesar di dunia yang hanya ditemukan di Indonesia, tepatnya di Pulau Komodo, Rinca, Flores, Gili Motang, dan Gili Dasami di Nusa Tenggara Timur. Komodo bisa mencapai panjang hingga 3 meter dengan berat mencapai 90 kilogram. Air liur komodo mengandung bakteri mematikan yang dapat menyebabkan sepsis pada mangsanya. Komodo termasuk hewan purba yang telah ada sejak jutaan tahun lalu dan kini dilindungi di Taman Nasional Komodo yang menjadi situs warisan dunia UNESCO.', icon: Icons.catching_pokemon_rounded, color: Color(0xFF00695C)),
      EduFact(title: 'Rafflesia Arnoldii', description: 'Bunga Rafflesia arnoldii adalah bunga tunggal terbesar di dunia dengan diameter mencapai 1 meter dan berat hingga 11 kilogram. Bunga ini hanya ditemukan di hutan hujan Sumatera dan Kalimantan. Uniknya, Rafflesia tidak memiliki daun, batang, atau akar sejati karena hidup sebagai parasit pada tumbuhan inangnya. Bunga ini mengeluarkan bau busuk seperti daging membusuk untuk menarik lalat dan kumbang sebagai penyerbuknya. Rafflesia hanya mekar selama 5-7 hari sebelum layu dan mati, sehingga momen melihatnya mekar sangat langka.', icon: Icons.local_florist_rounded, color: Color(0xFF00695C)),
      EduFact(title: 'Orang Utan', description: 'Orang utan (Pongo pygmaeus) adalah primata besar endemik Indonesia yang hanya ditemukan di hutan hujan tropis Pulau Sumatera dan Kalimantan. Nama "orang utan" berasal dari bahasa Melayu yang berarti "manusia hutan". Orang utan memiliki lengan yang sangat panjang hingga mencapai 2 meter dan dapat hidup hingga 45 tahun di alam liar. Sayangnya, populasi orang utan terus menurun drastis akibat deforestasi dan perburuan liar, sehingga statusnya kini terancam punah (critically endangered).', icon: Icons.cruelty_free_rounded, color: Color(0xFF00695C)),
      EduFact(title: 'Burung Cendrawasih', description: 'Burung cendrawasih atau bird of paradise dikenal sebagai burung tercantik di dunia dengan bulu yang indah dan warna-warni yang memukau. Burung ini endemik di Papua dan pulau-pulau sekitarnya. Cendrawasih jantan memiliki bulu hias yang spektakuler dan melakukan tarian khas yang rumit untuk menarik betina. Terdapat sekitar 30 spesies cendrawasih di Indonesia dan beberapa di antaranya terancam punah karena perburuan bulu yang berlebihan pada masa lalu. Kini cendrawasih dilindungi undang-undang dan menjadi simbol keindahan alam Indonesia.', icon: Icons.shutter_speed_rounded, color: Color(0xFF00695C)),
      EduFact(title: 'Anggrek Hitam Langka', description: 'Anggrek hitam (Coelogyne pandurata) adalah bunga langka khas Kalimantan Timur yang memiliki keunikan pada lidah bunganya yang berwarna hitam dengan garis-garis hijau. Anggrek ini tumbuh menempel di batang pohon di hutan hujan tropis pada ketinggian 500-1.000 meter di atas permukaan laut. Populasi anggrek hitam semakin menurun akibat perambahan hutan dan perdagangan ilegal, sehingga kini termasuk flora yang dilindungi di Indonesia. Bunga ini menjadi maskot flora Provinsi Kalimantan Timur.', icon: Icons.energy_savings_leaf_rounded, color: Color(0xFF00695C)),
      EduFact(title: 'Harimau Sumatera', description: 'Harimau Sumatera (Panthera tigris sumatrae) adalah subspesies harimau yang hanya ditemukan di Pulau Sumatera, Indonesia. Harimau ini merupakan subspesies harimau terkecil dibandingkan harimau lainnya, dengan berat jantan sekitar 100-140 kilogram. Populasi harimau Sumatera kini diperkirakan kurang dari 400 ekor di alam liar, menjadikannya sebagai spesies kritis (critically endangered). Ancaman utama harimau Sumatera adalah deforestasi dan perburuan liar untuk diambil kulit dan bagian tubuhnya yang dipercaya memiliki khasiat pengobatan tradisional.', icon: Icons.pets_rounded, color: Color(0xFF00695C)),
      EduFact(title: 'Bunga Bangkai Raksasa', description: 'Bunga bangkai raksasa (Amorphophallus titanum) adalah tanaman dengan perbungaan tertinggi di dunia yang bisa mencapai 3 meter. Tanaman ini endemik di Sumatera Barat dan pertama kali ditemukan oleh ilmuwan Italia, Odoardo Beccari, pada tahun 1878. Bunga bangkai mekar hanya sekali dalam beberapa tahun dan bunganya bertahan hanya 1-2 hari. Namanya diambil dari bau busuk yang dikeluarkan saat mekar untuk menarik kumbang dan lalat penyerbuk. Bunga bangkai sering dikira sama dengan Rafflesia, padahal keduanya berbeda jenis.', icon: Icons.yard_rounded, color: Color(0xFF00695C)),
    ],
  },
  {
    'name': 'Pahlawan',
    'icon': Icons.person_rounded,
    'color': const Color(0xFF6A1B9A),
    'facts': [
      EduFact(title: 'Soekarno-Proklamator', description: 'Ir. Soekarno adalah Proklamator Kemerdekaan Indonesia sekaligus Presiden pertama Republik Indonesia yang menjabat dari tahun 1945 hingga 1967. Beliau adalah orator ulung yang mampu membangkitkan semangat nasionalisme rakyat Indonesia melalui pidato-pidatonya yang berapi-api. Soekarno bersama Mohammad Hatta, Ki Hajar Dewantara, dan tokoh lainnya merumuskan Pancasila sebagai dasar negara. Beliau juga menjadi penggagas Konferensi Asia Afrika pada tahun 1955 yang melahirkan Gerakan Non-Blok. Soekarno wafat pada 21 Juni 1970 dan dimakamkan di Blitar, Jawa Timur.', icon: Icons.person_rounded, color: Color(0xFF6A1B9A)),
      EduFact(title: 'Cut Nyak Dhien', description: 'Cut Nyak Dhien adalah pahlawan nasional wanita dari Aceh yang lahir pada tahun 1848 dan wafat pada tahun 1908. Setelah suaminya, Teuku Umar, gugur dalam pertempuran, Cut Nyak Dhien mengambil alih kepemimpinan perlawanan rakyat Aceh melawan Belanda. Meskipun usianya sudah lanjut dan menderita penyakit, beliau terus memimpin perang gerilya di hutan-hutan Aceh selama 30 tahun. Akhirnya beliau ditangkap dan diasingkan ke Sumedang, Jawa Barat, hingga wafatnya. Semangat juang Cut Nyak Dhien menjadi inspirasi bagi perempuan Indonesia.', icon: Icons.female_rounded, color: Color(0xFF6A1B9A)),
      EduFact(title: 'Pangeran Diponegoro', description: 'Pangeran Diponegoro adalah pahlawan nasional yang memimpin Perang Jawa (1825-1830), salah satu perlawanan terbesar terhadap penjajahan Belanda dalam sejarah Indonesia. Perang ini disebabkan oleh campur tangan Belanda dalam urusan kerajaan dan pemasangan patok-patok jalan yang melintasi makam leluhurnya. Strategi perang gerilya yang diterapkan Pangeran Diponegoro sangat efektif dan membuat Belanda kewalahan selama lima tahun. Namun beliau akhirnya ditangkap melalui tipu muslihat saat perundingan di Magelang, kemudian diasingkan ke Manado dan akhirnya ke Makassar hingga wafatnya.', icon: Icons.masks_rounded, color: Color(0xFF6A1B9A)),
      EduFact(title: 'RA Kartini', description: 'Raden Ajeng Kartini adalah pahlawan nasional yang dikenal sebagai pelopor kebangkitan perempuan Indonesia. Lahir pada 21 April 1879 di Jepara, Jawa Tengah, Kartini memperjuangkan hak-hak perempuan untuk mendapatkan pendidikan yang setara dengan laki-laki. Pemikiran-pemikirannya tertuang dalam buku "Habis Gelap Terbitlah Terang" (Door Duisternis Tot Licht) yang merupakan kumpulan surat-suratnya. Tanggal lahir Kartini, 21 April, diperingati sebagai Hari Kartini setiap tahunnya. Meskipun beliau wafat muda pada usia 25 tahun, perjuangannya menjadi fondasi emansipasi perempuan di Indonesia.', icon: Icons.woman_rounded, color: Color(0xFF6A1B9A)),
      EduFact(title: 'Jendral Sudirman', description: 'Jendral Besar Soedirman adalah panglima besar Tentara Nasional Indonesia (TNI) pertama sekaligus pahlawan nasional yang sangat dihormati. Meskipun menderita penyakit paru-paru yang parah, beliau memimpin perang gerilya melawan Belanda dalam Agresi Militer Belanda II tahun 1948 saat kondisi tubuhnya digotong dengan tandu. Perang gerilya yang dipimpinnya berhasil mempertahankan kemerdekaan Indonesia dan menjadi bukti bahwa semangat juang lebih kuat dari keterbatasan fisik. Beliau wafat pada 29 Januari 1950 dan dimakamkan di Taman Makam Pahlawan, Yogyakarta. Tanggal wafatnya diperingati sebagai Hari Gerilya.', icon: Icons.shield_rounded, color: Color(0xFF6A1B9A)),
      EduFact(title: 'Bung Tomo', description: 'Sutomo, yang dikenal dengan nama Bung Tomo, adalah pahlawan nasional yang menjadi tokoh kunci dalam Pertempuran 10 November 1945 di Surabaya, yang kini diperingati sebagai Hari Pahlawan. Melalui siaran radio yang berapi-api, Bung Tomo membangkitkan semangat arek-arek Suroboyo untuk melawan tentara Sekutu yang ingin menjajah kembali Indonesia. Pertempuran Surabaya menjadi salah satu pertempuran terbesar dan tersengit dalam sejarah perjuangan kemerdekaan Indonesia, dengan korban jiwa puluhan ribu dari pihak Indonesia. Bung Tomo wafat pada 7 Oktober 1981 di Padang Arafah, Arab Saudi.', icon: Icons.record_voice_over_rounded, color: Color(0xFF6A1B9A)),
    ],
  },
  {
    'name': 'Pariwisata',
    'icon': Icons.flight_rounded,
    'color': const Color(0xFF00838F),
    'facts': [
      EduFact(title: 'Bali Pulau Dewata', description: 'Bali adalah destinasi wisata terpopuler di Indonesia yang telah mendunia, terkenal dengan pantainya yang indah, sawah terasering di Ubud, dan budaya Hindu yang kental. Pulau ini dikunjungi oleh jutaan wisatawan mancanegara setiap tahunnya, bahkan sebelum pandemi pernah mencapai 6,3 juta wisatawan pada tahun 2019. Beberapa destinasi ikonik di Bali meliputi Pantai Kuta, Tanah Lot, Pura Uluwatu, Tegalalang Rice Terrace, dan Gunung Batur. Keunikan budaya Bali seperti upacara Ngaben, tari Kecak, dan Ogoh-ogoh saat Nyepi menjadi daya tarik tersendiri bagi wisatawan dunia.', icon: Icons.beach_access_rounded, color: Color(0xFF00838F)),
      EduFact(title: 'Raja Ampat', description: 'Kepulauan Raja Ampat di Papua Barat adalah salah satu destinasi menyelam terbaik di dunia dengan keindahan bawah laut yang tak tertandingi. Terletak di jantung Segitiga Terumbu Karang Dunia, Raja Ampat memiliki lebih dari 75% spesies karang dunia dan 1.500 spesies ikan. Nama "Raja Ampat" berasal dari legenda tentang seorang raja yang memiliki empat putra. Keindahan gugusan karst, laguna biru jernih, dan pantai pasir putih membuat Raja Ampat sering disebut sebagai "surga dunia" yang wajib dikunjungi para pecinta alam dan fotografer.', icon: Icons.travel_explore_rounded, color: Color(0xFF00838F)),
      EduFact(title: 'Danau Toba', description: 'Danau Toba di Sumatera Utara adalah danau vulkanik terbesar di dunia yang menjadi salah satu destinasi wisata super prioritas Indonesia. Dengan luas sekitar 1.130 km², danau ini terbentuk dari letusan supervulkanik dahsyat sekitar 74.000 tahun lalu. Di tengah danau terdapat Pulau Samosir yang menjadi pusat wisata, tempat pengunjung bisa menikmati budaya Batak, pemandian air panas alami, dan berbagai olahraga air. Kini akses menuju Danau Toba semakin mudah dengan adanya Bandara Internasional Silangit dan tol laut.', icon: Icons.water_rounded, color: Color(0xFF00838F)),
      EduFact(title: 'Candi Prambanan & Borobudur', description: 'Kompleks Candi Prambanan dan Candi Borobudur di Jawa Tengah dan Yogyakarta adalah dua situs warisan dunia UNESCO yang menjadi kebanggaan Indonesia. Borobudur sebagai candi Buddha terbesar di dunia, dan Prambanan sebagai candi Hindu terbesar di Indonesia, keduanya dibangun pada abad ke-9. Kedua candi ini menjadi destinasi wisata budaya paling populer di Indonesia setelah Bali, dengan jutaan wisatawan domestik dan mancanegara setiap tahunnya. Daylight ceremony saat matahari terbit di Borobudur dan pertunjukan Sendratari Ramayana di Prambanan menjadi atraksi yang sangat diminati.', icon: Icons.account_balance_rounded, color: Color(0xFF00838F)),
      EduFact(title: 'Labuan Bajo', description: 'Labuan Bajo di Nusa Tenggara Timur adalah pintu gerbang menuju Taman Nasional Komodo yang spektakuler. Kota kecil ini berkembang pesat menjadi destinasi wisata premium dengan pemandangan perbukitan savana, laut biru jernih, dan matahari terbenam yang memukau dari Bukit Cinta. Daya tarik utama Labuan Bajo adalah Pulau Komodo tempat hidup komodo purba, serta gugusan pulau-pulau eksotis seperti Pulau Padar dengan pemandangan teluk tiga warna yang ikonik. Spot snorkeling di Pink Beach dengan pasir pantai berwarna merah muda menjadi pengalaman yang tak terlupakan.', icon: Icons.directions_boat_rounded, color: Color(0xFF00838F)),
      EduFact(title: 'Lombok Mandalika', description: 'Pulau Lombok di Nusa Tenggara Barat semakin dikenal dunia setelah menjadi tuan rumah MotoGP di Sirkuit Mandalika mulai tahun 2022. Pantai-pantai di Lombok seperti Pantai Kuta Mandalika, Pantai Tanjung Aan, dan Pantai Selong Belanak menyajikan pasir putih dan ombak yang cocok untuk berselancar. Gunung Rinjani yang megah menjadi tujuan favorit para pendaki dengan pemandangan kawah dan danau Segara Anak yang indah. Sirkuit Mandalika yang terletak di kawasan Ekonomi Khusus Mandalika kini menjadi ikon pariwisata dan olahraga otomotif Indonesia.', icon: Icons.flight_takeoff_rounded, color: Color(0xFF00838F)),
      EduFact(title: 'Bunaken & Wakatobi', description: 'Taman Nasional Bunaken di Sulawesi Utara dan Taman Nasional Wakatobi di Sulawesi Tenggara adalah dua destinasi penyelaman kelas dunia di Indonesia. Bunaken memiliki dinding karang vertikal (drop-off) yang spektakuler dengan kedalaman mencapai 1.500 meter dan keanekaragaman hayati laut yang luar biasa. Wakatobi, singkatan dari Wangi-Wangi, Kaledupa, Tomia, dan Binongko, berada di pusat Segitiga Terumbu Karang Dunia dengan lebih dari 590 spesies karang dan 942 spesies ikan. Kedua taman nasional ini menjadi surga bagi pecinta diving dan snorkeling dari seluruh dunia.', icon: Icons.water_drop_rounded, color: Color(0xFF00838F)),
    ],
  },
  {
    'name': 'Teknologi',
    'icon': Icons.precision_manufacturing_rounded,
    'color': const Color(0xFF37474F),
    'facts': [
      EduFact(title: 'Perkembangan Startup', description: 'Indonesia menjadi salah satu negara dengan pertumbuhan startup (perusahaan rintisan) tercepat di Asia Tenggara. Ekosistem startup Indonesia telah melahirkan banyak unicorn seperti Gojek, Tokopedia, Traveloka, Bukalapak, dan OVO. Pada tahun 2021, Gojek dan Tokopedia bergabung membentuk GoTo, menjadikannya perusahaan teknologi terbesar di Indonesia. Selain itu, perusahaan rintisan seperti Ruangguru, Halodoc, dan Ajaib juga berkembang pesat di bidang pendidikan, kesehatan, dan investasi. Pertumbuhan ini didukung oleh populasi muda yang melek teknologi dan penetrasi internet yang semakin meluas.', icon: Icons.rocket_launch_rounded, color: Color(0xFF37474F)),
      EduFact(title: 'Internet Semakin Meluas', description: 'Penetrasi internet di Indonesia terus meningkat dari tahun ke tahun, mencapai lebih dari 200 juta pengguna pada tahun 2024. Pemerintah terus membangun infrastruktur digital melalui program Palapa Ring yang menghubungkan seluruh wilayah Indonesia dengan jaringan fiber optik sepanjang lebih dari 12.000 kilometer. Proyek Satria (Satelit Republik Indonesia) yang diluncurkan pada tahun 2023 menyediakan akses internet gratis di 150.000 titik layanan publik, terutama di daerah terdepan, terluar, dan tertinggal (3T). Perkembangan ini membuka peluang besar bagi ekonomi digital Indonesia.', icon: Icons.wifi_rounded, color: Color(0xFF37474F)),
      EduFact(title: 'Industri Dirgantara', description: 'Indonesia adalah salah satu dari sedikit negara di dunia yang memiliki industri pesawat terbang sendiri melalui PT Dirgantara Indonesia (PTDI) di Bandung. Pesawat N-250 Gatotkaca yang dikembangkan oleh BJ Habibie pada era 1990-an menjadi kebanggaan bangsa, meskipun akhirnya terhenti karena krisis moneter 1998. Saat ini PTDI terus memproduksi pesawat jenis CN-235 dan NC-212 yang telah diekspor ke berbagai negara. Selain itu, Indonesia juga aktif dalam pengembangan satelit dan roket melalui Lembaga Penerbangan dan Antariksa Nasional (LAPAN) yang kini bergabung menjadi BRIN.', icon: Icons.flight_rounded, color: Color(0xFF37474F)),
      EduFact(title: 'Inovasi Transportasi', description: 'Indonesia terus mengembangkan inovasi transportasi massal untuk mengatasi kemacetan di kota-kota besar. MRT Jakarta yang mulai beroperasi pada tahun 2019 menjadi moda transportasi modern pertama di Indonesia yang menggunakan sistem kereta bawah tanah. LRT Jabodebek yang melayani rute Jakarta-Bogor-Depok-Bekasi mulai beroperasi pada tahun 2023. Kereta Cepat Jakarta-Bandung (Whoosh) yang mulai beroperasi pada tahun 2023 menjadi kereta cepat pertama di Asia Tenggara dengan kecepatan hingga 350 km/jam. Proyek-proyek ini menjadi bukti kemajuan infrastruktur dan teknologi transportasi Indonesia.', icon: Icons.directions_railway_rounded, color: Color(0xFF37474F)),
      EduFact(title: 'Vaksin Merah Putih', description: 'Indonesia memiliki kemampuan untuk mengembangkan vaksin secara mandiri melalui program Vaksin Merah Putih yang digagas oleh Kementerian Riset dan Teknologi. Vaksin ini dikembangkan oleh lembaga penelitian dan universitas dalam negeri seperti Universitas Airlangga, Universitas Indonesia, dan Lembaga Biologi Molekuler Eijkman. Meskipun pengembangan vaksin sempat tertinggal dibanding negara maju, Indonesia terus membangun kemandirian di bidang farmasi dan bioteknologi. Keberhasilan Indonesia memproduksi vaksin polio dan vaksin COVID-19 menjadi bukti kapabilitas riset dan teknologi bangsa.', icon: Icons.biotech_rounded, color: Color(0xFF37474F)),
      EduFact(title: 'Digitalisasi UMKM', description: 'Pemerintah Indonesia gencar mendorong digitalisasi Usaha Mikro, Kecil, dan Menengah (UMKM) yang jumlahnya mencapai lebih dari 64 juta unit usaha. Program seperti Bangga Buatan Indonesia, Gerakan Nasional Bangga Buatan Indonesia (Gernas BBI), dan pelatihan pemasaran digital telah membantu UMKM naik kelas. Platform e-commerce seperti Tokopedia, Shopee, dan Bukalapak menjadi sarana utama bagi UMKM untuk menjual produknya secara online. Digitalisasi UMKM juga didukung oleh sistem pembayaran digital seperti QRIS (Quick Response Code Indonesian Standard) yang terstandarisasi di seluruh Indonesia.', icon: Icons.storefront_rounded, color: Color(0xFF37474F)),
    ],
  },
];

class EducationInfoScreen extends StatefulWidget {
  const EducationInfoScreen({super.key});

  @override
  State<EducationInfoScreen> createState() => _EducationInfoScreenState();
}

class _EducationInfoScreenState extends State<EducationInfoScreen> {
  final Set<int> _expandedCategories = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Info Edukasi', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: _eduCategories.length,
        itemBuilder: (context, index) {
          final cat = _eduCategories[index];
          final name = cat['name'] as String;
          final icon = cat['icon'] as IconData;
          final color = cat['color'] as Color;
          final facts = cat['facts'] as List<EduFact>;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                childrenPadding: EdgeInsets.zero,
                onExpansionChanged: (expanded) {
                  setState(() {
                    if (expanded) {
                      _expandedCategories.add(index);
                    } else {
                      _expandedCategories.remove(index);
                    }
                  });
                },
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: color, size: 26),
                ),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                subtitle: Text('${facts.length} fakta', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                children: [
                  const Divider(height: 1),
                  ...facts.asMap().entries.map((entry) {
                    final i = entry.key;
                    final fact = entry.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: i < facts.length - 1 ? Colors.grey.shade100 : Colors.transparent)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 28, height: 28,
                            decoration: BoxDecoration(color: fact.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                            child: Icon(fact.icon, color: fact.color, size: 16),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(fact.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B))),
                                const SizedBox(height: 4),
                                Text(fact.description, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 1: KUIS WRAPPER & SELECTION
// -----------------------------------------------------------------------------
class QuizMainWrapper extends StatelessWidget {
  const QuizMainWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, provider, child) {
        if (!provider.quizStarted) {
          return const CategorySelectionScreen();
        }
        return const QuizScreen();
      },
    );
  }
}

class CategorySelectionScreen extends StatelessWidget {
  const CategorySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = Provider.of<QuizProvider>(context);
    final categoriesData = LocalQuizData.getCategoryData();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Kategori Kuis', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.timer_rounded),
            tooltip: 'Atur Timer',
            onSelected: (value) => quiz.setTimerDuration(value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 10, child: Text('10 Detik (Cepat)')),
              const PopupMenuItem(value: 15, child: Text('15 Detik (Normal)')),
              const PopupMenuItem(value: 30, child: Text('30 Detik (Santai)')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)),
            child: Row(
              children: [
                Icon(Icons.timer_rounded, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 8),
                Text('Timer: ${quiz.timerDuration} detik per soal', style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w600, fontSize: 13)),
                const Spacer(),
                Text('Bonus cepat: +10 / +5 / +2', style: TextStyle(color: Colors.blue.shade600, fontSize: 11)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: categoriesData.length,
              itemBuilder: (context, index) {
                int categoryId = index + 1;
                final item = categoriesData[categoryId]!;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(item['icon'], color: item['color'], size: 28),
                    ),
                    title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(item['desc'], style: const TextStyle(fontSize: 12)),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 16),
                    onTap: () => Provider.of<QuizProvider>(context, listen: false).startQuiz(categoryId),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// GAME SOAL KUIS
// -----------------------------------------------------------------------------
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  late AnimationController _timerController;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _elapsedSeconds = 0;
    final quiz = Provider.of<QuizProvider>(context, listen: false);
    _timerController = AnimationController(
      vsync: this,
      duration: Duration(seconds: quiz.timerDuration),
    );

    _timerController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        final provider = Provider.of<QuizProvider>(context, listen: false);
        provider.answer('', context, elapsedSeconds: quiz.timerDuration);
        if (!provider.finished) _resetTimer();
      }
    });

    _timerController.addListener(() {
      _elapsedSeconds = (quiz.timerDuration * _timerController.value).floor();
    });

    _timerController.forward();
  }

  void _resetTimer() {
    final quiz = Provider.of<QuizProvider>(context, listen: false);
    _elapsedSeconds = 0;
    _timerController.duration = Duration(seconds: quiz.timerDuration);
    _timerController.reset();
    _timerController.forward();
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, provider, child) {
        if (provider.finished) {
          return const ResultScreen();
        }

        final currentQuestion = provider.questions[provider.currentIndex];
        final totalDuration = provider.timerDuration;

        return Scaffold(
          appBar: AppBar(
            title: Text('Soal ${provider.currentIndex + 1} / ${provider.questions.length}'),
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => provider.backToCategories(),
            ),
            actions: [
              if (provider.currentStreak >= 2)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_fire_department_rounded, color: Colors.orange.shade400, size: 20),
                      const SizedBox(width: 4),
                      Text('${provider.currentStreak}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade400)),
                    ],
                  ),
                ),
            ],
          ),
          body: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 600),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedBuilder(
                    animation: _timerController,
                    builder: (context, child) {
                      final remaining = totalDuration - (totalDuration * _timerController.value).floor();
                      final timerColor = remaining <= 5 ? Colors.red : remaining <= 10 ? Colors.orange : const Color(0xFFE53935);

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Sisa Waktu', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
                              Row(
                                children: [
                                  Text('$remaining detik', style: TextStyle(fontWeight: FontWeight.bold, color: timerColor, fontSize: 16)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: 1.0 - _timerController.value,
                              color: timerColor,
                              backgroundColor: Colors.grey.shade200,
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(Icons.bolt_rounded, size: 14, color: Colors.amber.shade600),
                              Text(' Bonus cepat: +10/+5/+2', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                    ),
                    child: Text(
                      currentQuestion.question,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.4, color: Color(0xFF1E293B)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView.builder(
                      itemCount: currentQuestion.options.length,
                      itemBuilder: (context, index) {
                        final option = currentQuestion.options[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF1E293B),
                              elevation: 1,
                              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              provider.answer(option, context, elapsedSeconds: _elapsedSeconds);
                              if (!provider.finished) _resetTimer();
                            },
                            child: Text(
                              option,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// HASIL KUIS + KARTU NILAI + TOMBOL REVIEW JAWABAN
// -----------------------------------------------------------------------------
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final score = provider.score;
    final grade = provider.grade;
    final xpEarned = score;
    final isHighScore = score >= 260 ? '🎉 Rekor Baru!' : '';

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.amber.shade50, shape: BoxShape.circle, border: Border.all(color: Colors.amber.shade300, width: 3)),
                  child: const Icon(Icons.stars_rounded, size: 70, color: Colors.amber),
                ),
                const SizedBox(height: 12),
                Text('Kuis Selesai! $isHighScore', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Kategori: ${provider.currentCategoryName}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    children: [
                      const Text('Total Skor Kamu:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text('$score', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                      if (provider.timeBonus > 0)
                        Text('(termasuk bonus waktu: +${provider.timeBonus})', style: const TextStyle(fontSize: 12, color: Colors.orange)),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatCol('Benar', '${provider.correctCount}', Colors.green),
                          _buildStatCol('Salah', '${provider.wrongCount}', Colors.red),
                          _buildStatCol('Nilai', grade, const Color(0xFFE53935)),
                          if (provider.bestStreak >= 2) _buildStatCol('Streak', '${provider.bestStreak}', Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.blue, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                               Text('XP +$xpEarned', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
                              if (xpEarned > 0) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_upward_rounded, color: Colors.blue, size: 16),
                              ],
                            ],
                          ),
                          Text('Level ${auth.level}  |  ${auth.xp} / ${auth.level * 150} XP', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const AnswerReviewScreen()));
                    },
                    icon: const Icon(Icons.assignment_turned_in_rounded),
                    label: const Text('Lihat Pembahasan Jawaban', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => provider.backToCategories(),
                        child: const Text('Menu Utama'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => provider.restart(),
                        child: const Text('Coba Lagi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// HALAMAN PEMBAHASAN JAWABAN (REVIEW BENAR / SALAH)
// -----------------------------------------------------------------------------
class AnswerReviewScreen extends StatelessWidget {
  const AnswerReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final userAnswers = provider.userAnswers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembahasan Jawaban', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: userAnswers.length,
        itemBuilder: (context, index) {
          final item = userAnswers[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: item.isCorrect ? Colors.green.shade300 : Colors.red.shade300,
                width: 1.5,
              ),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: item.isCorrect ? Colors.green : Colors.red,
                      child: Icon(
                        item.isCorrect ? Icons.check : Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Soal ${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: item.isCorrect ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.question.question,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                ),
                const Divider(height: 20),
                Text(
                  'Jawaban Kamu: ${item.selectedAnswer.isEmpty ? "(Tidak Menjawab)" : item.selectedAnswer}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: item.isCorrect ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
                if (!item.isCorrect) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Jawaban Benar: ${item.question.correctAnswer}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 2: LEADERBOARD SCREEN
// -----------------------------------------------------------------------------
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final leaderboard = auth.leaderboard;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏆 Papan Peringkat', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          if (leaderboard.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (leaderboard.length > 1) _buildPodium(leaderboard[1], '🥈', 100, Colors.grey.shade400),
                  const SizedBox(width: 16),
                  _buildPodium(leaderboard[0], '🥇', 130, Colors.amber),
                  const SizedBox(width: 16),
                  if (leaderboard.length > 2) _buildPodium(leaderboard[2], '🥉', 90, Colors.brown.shade300),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: leaderboard.length,
              itemBuilder: (context, index) {
                final user = leaderboard[index];
                final isMe = user.email.trim().toLowerCase() == auth.currentUser?.email.trim().toLowerCase();

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isMe ? Colors.red.shade50 : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isMe ? const Color(0xFFE53935) : Colors.grey.shade200),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey.shade200,
                      child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                    title: Text(
                      user.name + (isMe ? ' (Kamu)' : ''),
                      style: TextStyle(fontWeight: isMe ? FontWeight.bold : FontWeight.normal),
                    ),
                    subtitle: Text(user.email, style: const TextStyle(fontSize: 12)),
                    trailing: Text(
                      '${user.highScore} Poin',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFE53935)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(UserModel user, String badge, double height, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(badge, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text('${user.highScore} Poin', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 6),
        Container(
          width: 80,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 3: PROFIL AKUN & HISTORI
// -----------------------------------------------------------------------------
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final xpProgress = auth.xpProgress;
    final xpNeeded = auth.xpForNextLevel - ((auth.level - 1) * 150);
    final progressRatio = (xpProgress / xpNeeded).clamp(0.0, 1.0);
    final achievements = auth.achievements.where((a) => a['unlocked'] == true).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
                if (picked != null) {
                  final bytes = await picked.readAsBytes();
                  if (context.mounted) auth.updateProfileImageBytes(bytes);
                }
              },
              child: Stack(
                children: [
                  SizedBox(
                    width: 88, height: 88,
                    child: ClipOval(
                      child: user?.profileImageBase64 != null
                          ? Image.memory(
                              base64Decode(user!.profileImageBase64!),
                              fit: BoxFit.cover,
                              width: 88, height: 88,
                              errorBuilder: (_, __, ___) => Container(color: Colors.red.shade100, child: const Icon(Icons.person, size: 50, color: Color(0xFFE53935))),
                            )
                          : Container(color: Colors.red.shade100, child: const Icon(Icons.person, size: 50, color: Color(0xFFE53935))),
                    ),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: const Color(0xFFE53935), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(user?.name ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(user?.email ?? '', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFFF6F00)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${auth.level}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Level ${auth.level}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progressRatio, minHeight: 8,
                                backgroundColor: Colors.grey.shade200, color: const Color(0xFFE53935),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('$xpProgress / $xpNeeded XP', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.amber.shade50, shape: BoxShape.circle),
                    child: const Icon(Icons.emoji_events, color: Colors.amber, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Rekor Skor Tertinggi', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('${user?.highScore ?? 0} Poin', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    children: [
                      Text('${auth.totalQuizzesPlayed}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                      const Text('Kuis', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Align(alignment: Alignment.centerLeft, child: Text('Tampilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)))),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  _themeOption(auth, 0, 'Putih', Icons.light_mode_rounded, Colors.grey),
                  _themeOption(auth, 1, 'Gelap', Icons.dark_mode_rounded, const Color(0xFF1E293B)),
                  _themeOption(auth, 2, 'Biru', Icons.palette_rounded, const Color(0xFF1565C0)),
                  _themeOption(auth, 3, 'Oren', Icons.palette_rounded, const Color(0xFFE65100)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (achievements.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Prestasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  Text('${achievements.length} / ${auth.achievements.length}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Wrap(
                  spacing: 12, runSpacing: 12,
                  children: auth.achievements.map((a) {
                    final unlocked = a['unlocked'] == true;
                    return Tooltip(
                      message: unlocked ? '${a['name']}: ${a['desc']}' : 'Terkunci',
                      child: Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: unlocked ? (a['color'] as Color).withValues(alpha: 0.15) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                          border: unlocked ? Border.all(color: (a['color'] as Color).withValues(alpha: 0.4)) : null,
                        ),
                        child: Icon(
                          a['icon'] as IconData,
                          color: unlocked ? a['color'] as Color : Colors.grey.shade400,
                          size: 26,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Histori Pengerjaan Kuis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ),
            const SizedBox(height: 8),

            user?.history.isEmpty ?? true
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.history_edu_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text('Belum ada riwayat kuis.', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        const Text('Yuk, mulai mainkan kuis sekarang!', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                : Column(
                    children: user!.history.map((item) {
                      final formattedDate = '${item.date.day}/${item.date.month}/${item.date.year} ${item.date.hour.toString().padLeft(2, '0')}:${item.date.minute.toString().padLeft(2, '0')}';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(12)),
                              child: Center(child: Text(item.grade, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.categoryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                                  Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${item.score}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFE53935))),
                                const Text('Poin', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => auth.logout(),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('KELUAR DARI AKUN', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _themeOption(AuthProvider auth, int index, String label, IconData icon, Color color) {
    final selected = auth.themeIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => auth.setThemeIndex(index),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: selected ? Border.all(color: color.withValues(alpha: 0.4)) : null,
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? color : Colors.grey, size: 22),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal, color: selected ? color : Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}