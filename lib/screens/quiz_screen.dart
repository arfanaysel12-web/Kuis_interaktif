import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Provider/quiz_provider.dart';
import 'result_screen.dart';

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);

    String? error = isLogin
        ? await auth.login(_emailController.text, _passwordController.text)
        : await auth.register(_nameController.text, _emailController.text, _passwordController.text);

    if (error != null && mounted) {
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
                      'Kuis Nusantara',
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
    final categoriesData = quiz.allCategories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Kategori Kuis', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.timer_rounded),
            tooltip: 'Atur Timer',
            onSelected: (value) => quiz.setTimerDuration(value),
            itemBuilder: (context) {
              return [
                const PopupMenuItem(value: 10, child: Text('10 Detik (Cepat)')),
                const PopupMenuItem(value: 15, child: Text('15 Detik (Normal)')),
                const PopupMenuItem(value: 30, child: Text('30 Detik (Santai)')),
              ];
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.timer_rounded, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Timer: ${quiz.timerDuration} detik per soal',
                  style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const Spacer(),
                Text(
                  'Bonus cepat: +10 / +5 / +2',
                  style: TextStyle(color: Colors.blue.shade600, fontSize: 11),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: categoriesData.length,
              itemBuilder: (context, index) {
                final entry = categoriesData.entries.elementAt(index);
                final categoryId = entry.key;
                final item = entry.value;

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
                      quiz.startQuiz(categoryId);
                    },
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

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  late AnimationController _timerController;
  late int _elapsedSeconds;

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
        if (!provider.finished) {
          _resetTimer();
        }
      }
    });

    _timerController.addListener(() {
      final quiz = Provider.of<QuizProvider>(context, listen: false);
      final total = quiz.timerDuration;
      _elapsedSeconds = (total * _timerController.value).floor();
      quiz.setCurrentAnswerTime(_elapsedSeconds);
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
                              Text(
                                '$remaining detik',
                                style: TextStyle(fontWeight: FontWeight.bold, color: timerColor, fontSize: 16),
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
                              if (!provider.finished) {
                                _resetTimer();
                              }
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
