import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Provider/quiz_provider.dart';
import '../models/quiz_model.dart';

class ManageQuestionsScreen extends StatelessWidget {
  const ManageQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = Provider.of<QuizProvider>(context);
    final allCategories = quiz.allCategories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Soal & Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddCategoryDialog(context),
          ),
        ],
      ),
      body: allCategories.isEmpty
          ? const Center(child: Text('Belum ada kategori'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: allCategories.length,
              itemBuilder: (context, index) {
                final entry = allCategories.entries.elementAt(index);
                final catId = entry.key;
                final catData = entry.value;
                final questions = catData['questions'] as List<QuizModel>;
                final isCustom = quiz.customCategories.containsKey(catId);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: ExpansionTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (catData['color'] as Color? ?? Colors.blue).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(catData['icon'] as IconData? ?? Icons.quiz, color: catData['color'] as Color? ?? Colors.blue, size: 24),
                    ),
                    title: Text(catData['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    subtitle: Text('${questions.length} soal', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    trailing: isCustom
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, size: 20),
                                onPressed: () => _showEditCategoryDialog(context, catId, catData),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_rounded, size: 20, color: Colors.red),
                                onPressed: () => _confirmDeleteCategory(context, catId),
                              ),
                            ],
                          )
                        : const Icon(Icons.arrow_drop_down_rounded),
                    children: [
                      if (questions.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Belum ada soal', style: TextStyle(color: Colors.grey)),
                        )
                      else
                        ...questions.asMap().entries.map((qe) {
                          final qIdx = qe.key;
                          final q = qe.value;
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            leading: CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.grey.shade100,
                              child: Text('${qIdx + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(q.question, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text('Benar: ${q.correctAnswer}', style: const TextStyle(fontSize: 11, color: Colors.green)),
                            trailing: isCustom
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_rounded, size: 18),
                                        onPressed: () => _showEditQuestionDialog(context, catId, qIdx, q),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_rounded, size: 18, color: Colors.red),
                                        onPressed: () => _confirmDeleteQuestion(context, catId, qIdx),
                                      ),
                                    ],
                                  )
                                : null,
                          );
                        }),
                      if (isCustom)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: TextButton.icon(
                            onPressed: () => _showAddQuestionDialog(context, catId),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Tambah Soal'),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    Color selectedColor = Colors.blue;
    IconData selectedIcon = Icons.quiz_rounded;

    final colors = [
      Colors.blue, Colors.red, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.pink, Colors.brown,
    ];
    final icons = [
      Icons.quiz_rounded, Icons.history_edu, Icons.map_rounded,
      Icons.restaurant_menu_rounded, Icons.music_note_rounded,
      Icons.home_rounded, Icons.pets_rounded, Icons.theater_comedy_rounded,
      Icons.sports_soccer_rounded, Icons.star_rounded,
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Tambah Kategori Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Kategori',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                const Align(alignment: Alignment.centerLeft, child: Text('Warna:', style: TextStyle(fontWeight: FontWeight.bold))),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: colors.map((c) => GestureDetector(
                    onTap: () => setState(() => selectedColor = c),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: selectedColor == c ? Border.all(color: Colors.black, width: 3) : null,
                      ),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 16),
                const Align(alignment: Alignment.centerLeft, child: Text('Ikon:', style: TextStyle(fontWeight: FontWeight.bold))),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: icons.map((i) => GestureDetector(
                    onTap: () => setState(() => selectedIcon = i),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: selectedIcon == i ? selectedColor.withOpacity(0.2) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: selectedIcon == i ? Border.all(color: selectedColor, width: 2) : null,
                      ),
                      child: Icon(i, color: selectedIcon == i ? selectedColor : Colors.grey, size: 22),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), foregroundColor: Colors.white),
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  Provider.of<QuizProvider>(context, listen: false)
                      .addCategory(nameCtrl.text.trim(), descCtrl.text.trim(), selectedIcon, selectedColor);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, int catId, Map<String, dynamic> catData) {
    final nameCtrl = TextEditingController(text: catData['name']);
    final descCtrl = TextEditingController(text: catData['desc']);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Kategori'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Kategori')),
            const SizedBox(height: 12),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Deskripsi')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Provider.of<QuizProvider>(context, listen: false)
                  .updateCategory(catId, nameCtrl.text.trim(), descCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteCategory(BuildContext context, int catId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: const Text('Semua soal dalam kategori ini akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Provider.of<QuizProvider>(context, listen: false).deleteCategory(catId);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showAddQuestionDialog(BuildContext context, int catId) {
    final qCtrl = TextEditingController();
    final optCtrl = [TextEditingController(), TextEditingController(), TextEditingController(), TextEditingController()];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Soal Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Pertanyaan',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: optCtrl[i],
                    decoration: InputDecoration(
                      labelText: i == 0 ? 'Jawaban Benar' : 'Pilihan Jawaban $i',
                      prefixText: i == 0 ? '✓ ' : '',
                      prefixIconColor: i == 0 ? Colors.green : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), foregroundColor: Colors.white),
            onPressed: () {
              if (qCtrl.text.trim().isNotEmpty && optCtrl[0].text.trim().isNotEmpty) {
                final options = optCtrl.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
                if (options.length >= 2) {
                  Provider.of<QuizProvider>(context, listen: false)
                      .addQuestion(catId, qCtrl.text.trim(), options[0], options);
                  Navigator.pop(ctx);
                }
              }
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  void _showEditQuestionDialog(BuildContext context, int catId, int qIdx, QuizModel q) {
    final qCtrl = TextEditingController(text: q.question);
    final optCtrl = List.generate(4, (i) => TextEditingController(
      text: i < q.options.length ? q.options[i] : '',
    ));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Soal'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Pertanyaan'),
              ),
              const SizedBox(height: 12),
              const Align(alignment: Alignment.centerLeft, child: Text('Pilihan (indeks 0 = jawaban benar):', style: TextStyle(fontSize: 12))),
              const SizedBox(height: 8),
              for (int i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: optCtrl[i],
                    decoration: InputDecoration(
                      labelText: i == 0 ? 'Jawaban Benar (indeks 0)' : 'Pilihan $i',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final options = optCtrl.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
              if (qCtrl.text.trim().isNotEmpty && options.length >= 2) {
                Provider.of<QuizProvider>(context, listen: false)
                    .updateQuestion(catId, qIdx, qCtrl.text.trim(), options[0], options);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteQuestion(BuildContext context, int catId, int qIdx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Soal?'),
        content: const Text('Soal ini akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Provider.of<QuizProvider>(context, listen: false).deleteQuestion(catId, qIdx);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
