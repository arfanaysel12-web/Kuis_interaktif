import 'package:flutter/material.dart';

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

class QuizHistoryModel {
  final String categoryName;
  final int score;
  final int correctAnswers;
  final String grade;
  final DateTime date;

  QuizHistoryModel({
    required this.categoryName,
    required this.score,
    this.correctAnswers = 0,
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
