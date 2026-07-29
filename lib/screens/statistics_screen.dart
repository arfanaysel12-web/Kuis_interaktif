import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Provider/quiz_provider.dart';
import '../models/quiz_model.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final quiz = Provider.of<QuizProvider>(context);
    final user = auth.currentUser;

    final history = user?.history ?? [];
    final totalQuizzes = history.length;
    final avgScore = totalQuizzes > 0
        ? (history.fold<int>(0, (sum, h) => sum + h.score) / totalQuizzes).round()
        : 0;
    final bestScore = quiz.bestScoreAllTime;
    final totalCorrect = history.fold<int>(0, (sum, h) => sum + h.correctAnswers);
    final totalAll = totalQuizzes * 15;
    final accuracy = totalAll > 0 ? ((totalCorrect / totalAll) * 100).round() : 0;

    final categoryStats = <String, List<int>>{};
    for (var h in history) {
      if (!categoryStats.containsKey(h.categoryName)) {
        categoryStats[h.categoryName] = [0, 0];
      }
      categoryStats[h.categoryName]![0]++;
      categoryStats[h.categoryName]![1] += h.score;
    }

    final recentHistory = history.take(10).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik & Grafik', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCards(totalQuizzes, avgScore, bestScore, accuracy),
            const SizedBox(height: 24),

            _buildSectionTitle('Akurasi Jawaban'),
            const SizedBox(height: 12),
            _buildAccuracyBar(accuracy),
            const SizedBox(height: 24),

            _buildSectionTitle('Riwayat Skor Terakhir'),
            const SizedBox(height: 12),
            if (recentHistory.isEmpty)
              _buildEmptyCard('Belum ada riwayat kuis')
            else
              _buildScoreChart(recentHistory),
            const SizedBox(height: 24),

            _buildSectionTitle('Performa per Kategori'),
            const SizedBox(height: 12),
            if (categoryStats.isEmpty)
              _buildEmptyCard('Belum ada data kategori')
            else
              _buildCategoryPerformance(categoryStats),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(int total, int avg, int best, int accuracy) {
    return Row(
      children: [
        _buildStatCard('Total Kuis', '$total', Icons.quiz_rounded, Colors.blue),
        const SizedBox(width: 12),
        _buildStatCard('Rata-rata', '$avg', Icons.analytics_rounded, Colors.orange),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
    );
  }

  Widget _buildAccuracyBar(int accuracy) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Akurasi Keseluruhan', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('$accuracy%', style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: accuracy >= 70 ? Colors.green : accuracy >= 40 ? Colors.orange : Colors.red,
              )),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: accuracy / 100,
              minHeight: 14,
              backgroundColor: Colors.grey.shade200,
              color: accuracy >= 70 ? Colors.green : accuracy >= 40 ? Colors.orange : Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0%', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              Text('100%', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoreChart(List<QuizHistoryModel> history) {
    final maxScore = history.fold<int>(0, (max, h) => h.score > max ? h.score : max);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: history.reversed.map((h) {
                final ratio = maxScore > 0 ? h.score / maxScore : 0.0;
                final barColor = h.score >= 260
                    ? Colors.green
                    : h.score >= 200
                        ? Colors.blue
                        : h.score >= 140
                            ? Colors.orange
                            : Colors.red;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${h.score}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Container(
                          height: (ratio * 120).clamp(8.0, 120.0),
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${h.date.day}/${h.date.month}',
                          style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPerformance(Map<String, List<int>> stats) {
    return Column(
      children: stats.entries.map((e) {
        final total = e.value[0];
        final avgScore = e.value[0] > 0 ? (e.value[1] / e.value[0]).round() : 0;
        final ratio = 300 > 0 ? avgScore / 300 : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  Text('$total kali', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(width: 8),
                  Text('Avg: $avgScore', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  color: const Color(0xFFE53935),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.bar_chart_rounded, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
