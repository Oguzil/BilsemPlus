import 'dart:async';
import 'package:flutter/material.dart';
import 'generator.dart';
import 'models.dart';
import 'visuals.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final ProgressManager progress;
  final int questionCount;
  final String? filterTopicId;
  final MainGroup? filterGroup;
  final bool isDailyMission;
  final bool isDailyExam;
  final bool isMistakeReview;
  final bool isSpeedMode;

  const QuizScreen({
    super.key,
    required this.title,
    required this.progress,
    required this.questionCount,
    this.filterTopicId,
    this.filterGroup,
    this.isDailyMission = false,
    this.isDailyExam = false,
    this.isMistakeReview = false,
    this.isSpeedMode = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int? _selected;
  int _correctCount = 0;
  bool _hideMemory = false;
  bool _drawMode = false;
  final List<List<Offset>> _strokes = [];
  Timer? _memoryTimer;
  Timer? _speedTimer;
  int _secondsLeft = 60;

  @override
  void initState() {
    super.initState();
    _questions = QuestionGenerator().generateSet(
      count: widget.questionCount,
      userLevel: widget.progress.level,
      grade: widget.progress.grade,
      specificTopicId: widget.filterTopicId,
      specificGroup: widget.filterGroup,
      mistakeTopics: widget.isMistakeReview ? widget.progress.mistakeTopicIds : null,
    );
    _checkMemoryTimer();
    if (widget.isSpeedMode) {
      _speedTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_secondsLeft <= 1) {
          t.cancel();
          _finishQuiz();
        } else {
          setState(() => _secondsLeft--);
        }
      });
    }
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    _speedTimer?.cancel();
    super.dispose();
  }

  void _checkMemoryTimer() {
    _memoryTimer?.cancel();
    _hideMemory = false;
    if (_questions[_index].isMemory) {
      _memoryTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _hideMemory = true);
      });
    }
  }

  Future<void> _selectOption(int i) async {
    if (_selected != null) return;
    final q = _questions[_index];
    final isCorrect = i == q.correctIndex;
    setState(() {
      _selected = i;
      if (isCorrect) _correctCount++;
    });

    await widget.progress.recordAnswer(
      topicId: q.topicId,
      group: q.group,
      isCorrect: isCorrect,
      isDailyMission: widget.isDailyMission,
      isMistakeReview: widget.isMistakeReview,
    );

    if (widget.isSpeedMode) {
      await Future.delayed(const Duration(milliseconds: 350));
      if (mounted) _next();
    }
  }

  Future<void> _finishQuiz() async {
    _speedTimer?.cancel();
    if (widget.isDailyExam) await widget.progress.markDailyExamDone();
    if (widget.isSpeedMode) await widget.progress.updateSpeedScore(_correctCount);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Harika İş!'),
        content: Text('Doğru sayın: $_correctCount\nSeviye: ${widget.progress.level}'),
        actions: [
          FilledButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: const Text('Ana Sayfaya Dön'),
          ),
        ],
      ),
    );
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _finishQuiz();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _strokes.clear();
      _drawMode = false;
    });
    _checkMemoryTimer();
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final diffLabel = q.difficulty == 1 ? 'Kolay' : (q.difficulty == 2 ? 'Orta' : 'Zor');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSpeedMode ? '⏱ $_secondsLeft sn' : widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Kalemle Çiz',
            icon: Icon(_drawMode ? Icons.edit_off_rounded : Icons.draw_rounded, color: _drawMode ? Colors.red : null),
            onPressed: () => setState(() => _drawMode = !_drawMode),
          ),
          if (_strokes.isNotEmpty)
            IconButton(
              tooltip: 'Çizimi Temizle',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => setState(() => _strokes.clear()),
            ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (_index + 1) / _questions.length, minHeight: 8))),
                  const SizedBox(width: 10),
                  Chip(label: Text('$diffLabel • ${_index + 1}/${_questions.length}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)), visualDensity: VisualDensity.compact),
                ],
              ),
              const SizedBox(height: 14),
              Text(q.prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              if (q.questionVisual != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE2E8F0), width: 2)),
                    child: _hideMemory
                        ? const SizedBox(width: 210, height: 210, child: Center(child: Text('Süre doldu!\nDoğru tabloyu seç.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700))))
                        : VisualRenderer(spec: q.questionVisual!, size: 210),
                  ),
                ),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: q.options.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.15),
                itemBuilder: (context, i) {
                  Color border = const Color(0xFFE2E8F0);
                  Color bg = Colors.white;
                  if (_selected != null) {
                    if (i == q.correctIndex) { border = const Color(0xFF16A34A); bg = const Color(0xFFF0FDF4); }
                    else if (i == _selected) { border = const Color(0xFFEF4444); bg = const Color(0xFFFEF2F2); }
                  }
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _selectOption(i),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border, width: 2.5)),
                      child: Center(child: VisualRenderer(spec: q.options[i], size: 115)),
                    ),
                  );
                },
              ),
              if (_selected != null && !widget.isSpeedMode) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(14)),
                  child: Text(q.explanation, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: Text(_index + 1 >= _questions.length ? 'Testi Bitir' : 'Sonraki Soru'),
                ),
              ],
            ],
          ),
          if (_drawMode)
            Positioned.fill(
              child: GestureDetector(
                onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
                onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
                child: CustomPaint(painter: ScratchpadPainter(_strokes)),
              ),
            ),
        ],
      ),
    );
  }
}
