import 'package:flutter/material.dart';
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

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuis Nusantara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          primary: const Color(0xFFE53935),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        useMaterial3: true,
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (!auth.isLoggedIn) {
            return const AuthScreen();
          }
          return const MainNavigationScreen();
        },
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
  List<QuizHistoryModel> history;

  UserModel({
    required this.name,
    required this.email,
    required this.password,
    this.highScore = 0,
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

  bool get isLoggedIn => _currentUser != null;
  UserModel? get currentUser => _currentUser;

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
      notifyListeners();
    }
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
  bool _quizStarted = false;
  int _selectedCategory = 0;
  String _currentCategoryName = '';

  List<QuizModel> get questions => _questions;
  List<UserAnswerModel> get userAnswers => _userAnswers;
  int get currentIndex => _currentIndex;
  int get score => _score;
  bool get quizStarted => _quizStarted;
  String get currentCategoryName => _currentCategoryName;
  bool get finished => _quizStarted && _currentIndex >= _questions.length;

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
    _currentIndex = 0;
    _userAnswers = [];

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

  void answer(String selectedAnswer, BuildContext context) {
    if (finished || _questions.isEmpty) return;

    QuizModel currentQ = _questions[_currentIndex];
    bool isCorrect = selectedAnswer == currentQ.correctAnswer;

    if (isCorrect) {
      _score += 20; // 15 Soal x 20 Poin = Max 300 Poin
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

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis Nusantara 🇮🇩', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang, ${user?.name ?? 'Pemain'}! 👋',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Jelajahi wawasan Nusantara melalui kuis interaktif menarik!',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFE53935),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => onNavigateTab(1),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Mulai Kuis Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Text(
              'Akses Cepat Menu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 16),

            // Grid Navigasi Menu
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.3,
              children: [
                _buildMenuCard(
                  title: 'Kuis Nusantara',
                  subtitle: '10 Kategori',
                  icon: Icons.quiz_rounded,
                  color: Colors.orange,
                  onTap: () => onNavigateTab(1),
                ),
                _buildMenuCard(
                  title: 'Leaderboard',
                  subtitle: 'Peringkat Terbaik',
                  icon: Icons.emoji_events_rounded,
                  color: Colors.amber.shade700,
                  onTap: () => onNavigateTab(2),
                ),
                _buildMenuCard(
                  title: 'Info Edukasi',
                  subtitle: 'Fakta Unik RI',
                  icon: Icons.menu_book_rounded,
                  color: Colors.blue,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (ctx) => const EducationInfoSheet(),
                    );
                  },
                ),
                _buildMenuCard(
                  title: 'Profil Saya',
                  subtitle: 'Riwayat Kuis',
                  icon: Icons.person_rounded,
                  color: Colors.purple,
                  onTap: () => onNavigateTab(3),
                ),
              ],
            ),
          ],
        ),
      ),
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
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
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
class EducationInfoSheet extends StatelessWidget {
  const EducationInfoSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.menu_book_rounded, color: Color(0xFFE53935)),
              SizedBox(width: 8),
              Text('Fakta Unik Indonesia 🇮🇩', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('• Indonesia memiliki lebih dari 17.000 pulau dan 700+ bahasa daerah.'),
          const SizedBox(height: 8),
          const Text('• Bunga Rafflesia Arnoldii merupakan bunga tunggal terbesar di dunia.'),
          const SizedBox(height: 8),
          const Text('• Komodo adalah spesies kadal terbesar purba yang hanya hidup di Indonesia.'),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          )
        ],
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
    final categoriesData = LocalQuizData.getCategoryData();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Kategori Kuis', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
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
                  color: (item['color'] as Color).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item['icon'], color: item['color'], size: 28),
              ),
              title: Text(
                item['name'],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(item['desc'], style: const TextStyle(fontSize: 12)),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 16),
              onTap: () {
                Provider.of<QuizProvider>(context, listen: false).startQuiz(categoryId);
              },
            ),
          );
        },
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

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );

    _timerController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        final provider = Provider.of<QuizProvider>(context, listen: false);
        provider.answer('', context); // Tidak menjawab = salah
        _resetTimer();
      }
    });
  }

  void _resetTimer() {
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

        if (!_timerController.isAnimating) {
          _timerController.reset();
          _timerController.forward();
        }

        final currentQuestion = provider.questions[provider.currentIndex];

        return Scaffold(
          appBar: AppBar(
            title: Text('Soal ${provider.currentIndex + 1} / ${provider.questions.length}'),
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => provider.backToCategories(),
            ),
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
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Sisa Waktu', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
                              Text(
                                '${(15 * (1 - _timerController.value)).ceil()} detik',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE53935)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: 1.0 - _timerController.value,
                              color: const Color(0xFFE53935),
                              backgroundColor: Colors.grey.shade200,
                              minHeight: 10,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),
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
                              _resetTimer();
                              provider.answer(option, context);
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
    final score = provider.score;
    final grade = provider.grade;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.stars_rounded, size: 90, color: Colors.amber),
                const SizedBox(height: 12),
                const Text('Kuis Selesai! 🎉', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Kategori: ${provider.currentCategoryName}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 20),

                // Card Nilai Akhir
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
                      Text(
                        '$score / 300',
                        style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Color(0xFFE53935)),
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text('Benar', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              Text('${provider.correctCount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green)),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Salah', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              Text('${provider.wrongCount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red)),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Nilai', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              Text(grade, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFE53935))),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Review Pembahasan Jawaban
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AnswerReviewScreen()),
                      );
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.red.shade100,
                child: const Icon(Icons.person, size: 45, color: Color(0xFFE53935)),
              ),
              const SizedBox(height: 10),
              Text(
                user?.name ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                user?.email ?? '',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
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
                        Text(
                          '${user?.highScore ?? 0} Poin',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE53935)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '📜 Histori Pengerjaan Kuis',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: user?.history.isEmpty ?? true
                    ? Center(
                        child: Text(
                          'Belum ada riwayat kuis.',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      )
                    : ListView.builder(
                        itemCount: user!.history.length,
                        itemBuilder: (context, index) {
                          final item = user.history[index];
                          final formattedDate =
                              '${item.date.day}/${item.date.month}/${item.date.year} ${item.date.hour.toString().padLeft(2, '0')}:${item.date.minute.toString().padLeft(2, '0')}';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            elevation: 1,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFE53935),
                                child: Text(
                                  item.grade,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(item.categoryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              subtitle: Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              trailing: Text(
                                '${item.score} Poin',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFFE53935)),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout, size: 20),
                  label: const Text('KELUAR DARI AKUN', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}