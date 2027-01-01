import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/kyron_colors.dart';

class LocalTask {
  const LocalTask({required this.title, required this.done});
  final String title;
  final bool done;

  Map<String, Object?> toJson() => <String, Object?>{
        'title': title,
        'done': done,
      };

  factory LocalTask.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final done = json['done'];
    if (title is! String || done is! bool) {
      throw const FormatException('Invalid task record');
    }
    return LocalTask(title: title, done: done);
  }
}

class LocalTaskStore {
  static const _key = 'kyron.local.tasks.v1';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<List<LocalTask>> load() async {
    final rows = await _preferences.getStringList(_key) ?? <String>[];
    final result = <LocalTask>[];
    for (final row in rows) {
      try {
        final value = jsonDecode(row);
        if (value is Map<String, dynamic>) {
          result.add(LocalTask.fromJson(value));
        }
      } catch (_) {
        // Keep other valid task records.
      }
    }
    return result;
  }

  Future<void> save(List<LocalTask> tasks) => _preferences.setStringList(
        _key,
        tasks.map((task) => jsonEncode(task.toJson())).toList(),
      );

  Future<void> addTask(String title) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final tasks = await load();
    await save(<LocalTask>[...tasks, LocalTask(title: clean, done: false)]);
  }
}

class OfflineToolsScreen extends StatefulWidget {
  const OfflineToolsScreen({super.key});

  @override
  State<OfflineToolsScreen> createState() => _OfflineToolsScreenState();
}

class _OfflineToolsScreenState extends State<OfflineToolsScreen> {
  final _store = LocalTaskStore();
  final _input = TextEditingController();
  final _noteInput = TextEditingController();
  final _aInput = TextEditingController();
  final _bInput = TextEditingController();
  final _preferences = SharedPreferencesAsync();
  static const _notesKey = 'kyron.local.notes.v1';
  List<String> _notes = <String>[];
  String _operator = '+';
  String _calculationResult = '—';
  List<LocalTask> _tasks = <LocalTask>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await Future.wait<Object?>([
      _store.load(),
      _preferences.getStringList(_notesKey),
    ]);
    if (!mounted) return;
    setState(() {
      _tasks = values[0] as List<LocalTask>;
      _notes = (values[1] as List<String>?) ?? <String>[];
      _loading = false;
    });
  }

  Future<void> _addTask() async {
    final title = _input.text.trim();
    if (title.isEmpty) return;
    final next = <LocalTask>[
      ..._tasks,
      LocalTask(title: title, done: false),
    ];
    setState(() {
      _tasks = next;
      _input.clear();
    });
    await _store.save(next);
  }

  Future<void> _toggle(int index, bool done) async {
    final next = List<LocalTask>.of(_tasks);
    next[index] = LocalTask(title: next[index].title, done: done);
    setState(() => _tasks = next);
    await _store.save(next);
  }

  Future<void> _saveNote() async {
    final note = _noteInput.text.trim();
    if (note.isEmpty) return;
    final next = <String>[note, ..._notes];
    setState(() { _notes = next; _noteInput.clear(); });
    await _preferences.setStringList(_notesKey, next.take(100).toList());
  }

  Future<void> _deleteNote(int index) async {
    final next = List<String>.of(_notes)..removeAt(index);
    setState(() => _notes = next);
    await _preferences.setStringList(_notesKey, next);
  }

  void _calculate() {
    final a = double.tryParse(_aInput.text.trim());
    final b = double.tryParse(_bInput.text.trim());
    if (a == null || b == null) {
      setState(() => _calculationResult = 'Raqam kiriting');
      return;
    }
    if (_operator == '/' && b == 0) {
      setState(() => _calculationResult = 'Nolga bo‘lish mumkin emas');
      return;
    }
    final result = switch (_operator) {
      '+' => a + b,
      '−' => a - b,
      '×' => a * b,
      '/' => a / b,
      _ => 0.0,
    };
    setState(() => _calculationResult = result.toString());
  }

  Future<void> _delete(int index) async {
    final next = List<LocalTask>.of(_tasks)..removeAt(index);
    setState(() => _tasks = next);
    await _store.save(next);
  }

  @override
  void dispose() {
    _input.dispose();
    _noteInput.dispose();
    _aInput.dispose();
    _bInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(17),
        children: [
          const Text('Offline Tools',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text(
            'Internet va API talab qilmaydigan kundalik vositalar.',
            style: TextStyle(color: C.muted, fontSize: 11),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tezkor vazifalar',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      onSubmitted: (_) => _addTask(),
                      decoration: const InputDecoration(
                        hintText: 'Masalan: kitob o‘qish',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  IconButton.filled(
                    onPressed: _addTask,
                    icon: const Icon(Icons.add_rounded),
                    style: IconButton.styleFrom(backgroundColor: C.violet),
                  ),
                ]),
                const SizedBox(height: 9),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (_tasks.isEmpty)
                  const Text('Hali vazifa yo‘q. Birinchi vazifani qo‘shing.',
                      style: TextStyle(color: C.muted, fontSize: 10))
                else
                  for (var i = 0; i < _tasks.length; i++)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Checkbox(
                        value: _tasks[i].done,
                        onChanged: (value) => _toggle(i, value ?? false),
                      ),
                      title: Text(
                        _tasks[i].title,
                        style: TextStyle(
                          fontSize: 11,
                          decoration: _tasks[i].done
                              ? TextDecoration.lineThrough
                              : null,
                          color: _tasks[i].done ? C.muted : C.white,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Vazifani o‘chirish',
                        onPressed: () => _delete(i),
                        icon: const Icon(Icons.close_rounded, size: 17),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Kalkulyator', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: _aInput, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'A', border: OutlineInputBorder(), isDense: true))),
                const SizedBox(width: 7),
                DropdownButton<String>(value: _operator, items: const [
                  DropdownMenuItem(value: '+', child: Text('+')),
                  DropdownMenuItem(value: '−', child: Text('−')),
                  DropdownMenuItem(value: '×', child: Text('×')),
                  DropdownMenuItem(value: '/', child: Text('/')),
                ], onChanged: (value) => setState(() => _operator = value ?? '+')),
                const SizedBox(width: 7),
                Expanded(child: TextField(controller: _bInput, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'B', border: OutlineInputBorder(), isDense: true))),
                IconButton.filled(onPressed: _calculate, icon: const Icon(Icons.calculate_rounded), style: IconButton.styleFrom(backgroundColor: C.violet)),
              ]),
              const SizedBox(height: 8),
              Text('Natija: $_calculationResult', style: const TextStyle(color: Color(0xFFD5AFFF), fontSize: 12, fontWeight: FontWeight.w800)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Lokal eslatmalar', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: _noteInput, minLines: 1, maxLines: 3, onSubmitted: (_) => _saveNote(), decoration: const InputDecoration(hintText: 'Eslatmani yozing…', border: OutlineInputBorder(), isDense: true))),
                const SizedBox(width: 7),
                IconButton.filled(onPressed: _saveNote, icon: const Icon(Icons.save_outlined), style: IconButton.styleFrom(backgroundColor: C.violet)),
              ]),
              const SizedBox(height: 8),
              if (_notes.isEmpty) const Text('Saqlangan eslatmalar yo‘q.', style: TextStyle(color: C.muted, fontSize: 10)),
              for (var i = 0; i < _notes.length; i++)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(_notes[i], style: const TextStyle(fontSize: 10)),
                  trailing: IconButton(onPressed: () => _deleteNote(i), icon: const Icon(Icons.delete_outline_rounded, size: 17)),
                ),
            ]),
          ),
          const _OfflineToolTile(
            icon: Icons.apps_rounded,
            title: 'Ilova ichidagi buyruqlar',
            description: 'Chat, Voice Studio, Tasks va Settings bo‘limlariga tez o‘tish.',
            action: 'Navigatsiya tayyor',
          ),
          const SizedBox(height: 12),
          const Text(
            'Vazifalar SharedPreferences’da qurilmaning o‘zida saqlanadi. Ilovani qayta ochganda ham qoladi; bu maxfiy ma’lumotlar uchun mo‘ljallanmagan.',
            style: TextStyle(color: C.muted, fontSize: 9, height: 1.5),
          ),
        ],
      );
}

class _OfflineToolTile extends StatelessWidget {
  const _OfflineToolTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final String action;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.border),
        ),
        child: Row(children: [
          Icon(icon, color: const Color(0xFFD5AFFF), size: 21),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(description,
                    style: const TextStyle(
                        color: C.muted, fontSize: 9, height: 1.4)),
                const SizedBox(height: 4),
                Text(action,
                    style: const TextStyle(
                        color: Color(0xFFD5AFFF), fontSize: 8)),
              ],
            ),
          ),
        ]),
      );
}
