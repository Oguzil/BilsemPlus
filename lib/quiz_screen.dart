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
  final bool allowStepNav;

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
    this.allowStepNav = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int? _selected;
  int _correctCount = 0;
  bool _showHint = false;
  bool _showBubble = false;
  bool _hideMemory = false;
  bool _drawMode = false;
  final List<List<Offset>> _strokes = [];
  Timer? _memoryTimer;
  Timer? _questionTimer;
  Timer? _autoNextTimer;
  int _secondsLeft = 45;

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
    _startTimersForQuestion();
  }

  @override
  void dispose() {
    _memoryTimer?.cancel();
    _questionTimer?.cancel();
    _autoNextTimer?.cancel();
    super.dispose();
  }

  void _startTimersForQuestion() {
    _memoryTimer?.cancel();
    _questionTimer?.cancel();
    _autoNextTimer?.cancel();
    _hideMemory = false;
    _secondsLeft = widget.isSpeedMode ? 60 : 45;

    if (_questions[_index].isMemory) {
      _memoryTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _hideMemory = true);
      });
    }

    _questionTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        if (_selected == null) _goNext();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _onTapOption(int i) async {
    if (_selected != null) return;
    _questionTimer?.cancel();

    final q = _questions[_index];
    final isCorrect = i == q.correctIndex;
    setState(() {
      _selected = i;
      _showBubble = true;
      if (isCorrect) _correctCount++;
    });

    await widget.progress.recordAnswer(
      topicId: q.topicId,
      group: q.group,
      isCorrect: isCorrect,
      isDailyMission: widget.isDailyMission,
      isMistakeReview: widget.isMistakeReview,
    );

    final delay = isCorrect ? const Duration(milliseconds: 1150) : const Duration(milliseconds: 1850);
    _autoNextTimer = Timer(delay, () {
      if (mounted) _goNext();
    });
  }

  void _goNext() {
    _autoNextTimer?.cancel();
    if (_index + 1 >= _questions.length) {
      _finishQuiz();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _showHint = false;
      _showBubble = false;
      _strokes.clear();
      _drawMode = false;
    });
    _startTimersForQuestion();
  }

  Future<void> _finishQuiz() async {
    _questionTimer?.cancel();
    _autoNextTimer?.cancel();
    if (widget.isDailyExam) await widget.progress.markDailyExamDone();
    if (widget.isSpeedMode) await widget.progress.updateSpeedScore(_correctCount);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Harika İş!'),
        content: Text('Doğru sayın: $_correctCount / ${_questions.length}\nSeviye: ${widget.progress.level}'),
        actions: [
          FilledButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Tamam')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final isCorrect = _selected == q.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _secondsLeft <= 10 ? const Color(0xFFFEE2E2) : const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('⏱ $_secondsLeft sn', style: TextStyle(fontWeight: FontWeight.w800, color: _secondsLeft <= 10 ? const Color(0xFFDC2626) : const Color(0xFF1D4ED8))),
            ),
          ),
          IconButton(icon: Icon(_drawMode ? Icons.edit_off_rounded : Icons.draw_rounded, color: _drawMode ? Colors.red : null), onPressed: () => setState(() => _drawMode = !_drawMode)),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              LinearProgressIndicator(value: (_index + 1) / _questions.length, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 10),
              Text('Soru ${_index + 1} / ${_questions.length}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF475569))),
              const SizedBox(height: 6),
              Text(q.prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              if (q.questionVisual != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE2E8F0), width: 2)),
                    child: _hideMemory ? const SizedBox(width: 210, height: 210, child: Center(child: Text('Süre doldu!\nHatırladığını seç.', textAlign: TextAlign.center))) : VisualRenderer(spec: q.questionVisual!, size: 210),
                  ),
                ),
              const SizedBox(height: 16),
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
                    onTap: () => _onTapOption(i),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border, width: 2.5)),
                      child: Center(child: VisualRenderer(spec: q.options[i], size: 115)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              if (_showHint)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEF9C3), borderRadius: BorderRadius.circular(14)),
                  child: Text('İpucu: ${q.explanation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(onPressed: () => setState(() => _showHint = true), icon: const Icon(Icons.lightbulb_outline_rounded), label: const Text('İpucu Göster')),
              ),
            ],
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 260),
            right: _showBubble ? 14 : -340,
            bottom: 24,
            child: IgnorePointer(
              ignoring: !_showBubble,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: isCorrect ? const Color(0xFF14532D) : const Color(0xFF1E293B), borderRadius: BorderRadius.circular(18)),
                child: Text(q.explanation, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
            ),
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
