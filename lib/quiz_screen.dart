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
  late List<int?> _answers;
  int _index = 0;
  int? _pendingPick;
  int _correctCount = 0;
  bool _checked = false;
  bool _showHint = false;
  bool _showBubble = false;
  bool _hideMemory = false;
  bool _drawMode = false;
  final List<List<Offset>> _strokes = [];
  Timer? _memoryTimer;
  Timer? _speedTimer;
  Timer? _autoNextTimer;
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
    _answers = List<int?>.filled(_questions.length, null);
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
    _autoNextTimer?.cancel();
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

  Future<void> _checkAnswer() async {
    final pick = _pendingPick ?? _answers[_index];
    if (pick == null || _checked) return;

    final q = _questions[_index];
    final isCorrect = pick == q.correctIndex;
    _answers[_index] = pick;

    setState(() {
      _checked = true;
      _showBubble = !widget.isSpeedMode;
      if (isCorrect) _correctCount++;
    });

    await widget.progress.recordAnswer(
      topicId: q.topicId,
      group: q.group,
      isCorrect: isCorrect,
      isDailyMission: widget.isDailyMission,
      isMistakeReview: widget.isMistakeReview,
    );

    if (!widget.allowStepNav) {
      final delay = widget.isSpeedMode
          ? const Duration(milliseconds: 350)
          : (isCorrect ? const Duration(milliseconds: 1150) : const Duration(milliseconds: 1900));
      _autoNextTimer?.cancel();
      _autoNextTimer = Timer(delay, () {
        if (mounted) _goTo(_index + 1);
      });
    }
  }

  Future<void> _finishQuiz() async {
    _speedTimer?.cancel();
    _autoNextTimer?.cancel();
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
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _goTo(int nextIndex) {
    _autoNextTimer?.cancel();
    if (nextIndex >= _questions.length) {
      _finishQuiz();
      return;
    }
    if (nextIndex < 0) return;
    setState(() {
      _index = nextIndex;
      _pendingPick = _answers[_index];
      _checked = _answers[_index] != null;
      _showHint = false;
      _showBubble = false;
      _strokes.clear();
      _drawMode = false;
    });
    _checkMemoryTimer();
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final activePick = _pendingPick ?? _answers[_index];
    final isCorrect = activePick == q.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSpeedMode ? '⏱ $_secondsLeft sn' : widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: Icon(_drawMode ? Icons.edit_off_rounded : Icons.draw_rounded, color: _drawMode ? Colors.red : null),
            onPressed: () => setState(() => _drawMode = !_drawMode),
          ),
          if (_strokes.isNotEmpty)
            IconButton(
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
              LinearProgressIndicator(value: (_index + 1) / _questions.length, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 12),
              Text('Soru ${_index + 1} / ${_questions.length}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF475569))),
              const SizedBox(height: 6),
              Text(q.prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              if (q.questionVisual != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE2E8F0), width: 2)),
                    child: _hideMemory
                        ? const SizedBox(width: 210, height: 210, child: Center(child: Text('Süre doldu!')))
                        : VisualRenderer(spec: q.questionVisual!, size: 210),
                  ),
                ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: q.options.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.15),
                itemBuilder: (context, i) {
                  Color border = i == activePick ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0);
                  Color bg = i == activePick ? const Color(0xFFEFF6FF) : Colors.white;
                  if (_checked) {
                    if (i == q.correctIndex) {
                      border = const Color(0xFF16A34A);
                      bg = const Color(0xFFF0FDF4);
                    } else if (i == activePick) {
                      border = const Color(0xFFEF4444);
                      bg = const Color(0xFFFEF2F2);
                    }
                  }
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _checked ? null : () => setState(() => _pendingPick = i),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border, width: 2.5)),
                      child: Center(child: VisualRenderer(spec: q.options[i], size: 115)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              if (_showHint)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEF9C3), borderRadius: BorderRadius.circular(14)),
                  child: Text('İpucu: ${q.explanation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _showHint = true),
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: const Text('İpucu'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: activePick == null
                          ? null
                          : (_checked
                              ? (widget.allowStepNav ? () => _goTo(_index + 1) : null)
                              : _checkAnswer),
                      child: Text(
                        _checked
                            ? (widget.allowStepNav ? 'Sonraki →' : 'Geçiliyor...')
                            : 'Cevabı Kontrol Et',
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.allowStepNav) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(onPressed: _index > 0 ? () => _goTo(_index - 1) : null, icon: const Icon(Icons.arrow_back), label: const Text('Önceki')),
                    TextButton(onPressed: _finishQuiz, child: const Text('Sınavı Bitir')),
                  ],
                ),
              ],
            ],
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            right: _showBubble ? 14 : -340,
            bottom: 78,
            child: IgnorePointer(
              ignoring: !_showBubble,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isCorrect ? const Color(0xFF14532D) : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(18),
                ),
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
