import 'dart:async';
import 'package:flutter/material.dart';
import 'models.dart';
import 'question_bank.dart';
import 'visual_widgets.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final ProgressManager progress;
  final int questionCount;
  final String? filterTopicId;
  final bool isExam;
  final int? examDurationSeconds;
  final bool isDailyGeneral;

  const QuizScreen({
    super.key,
    required this.title,
    required this.progress,
    required this.questionCount,
    this.filterTopicId,
    this.isExam = false,
    this.examDurationSeconds,
    this.isDailyGeneral = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<BilsemQuestion> _questions;
  final List<AnswerRecord> _records = [];
  int _index = 0;
  int? _selected;
  int _memoryLeft = 0;
  int _examLeft = 0;
  int _qElapsed = 0;
  bool _advancing = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _questions = QuestionBank.generate(
      count: widget.questionCount,
      filterTopicId: widget.filterTopicId,
      excludeIds: widget.progress.seenQuestionIds,
    );
    widget.progress.markQuestionsSeen(_questions.map((q) => q.id));
    _examLeft = widget.examDurationSeconds ?? 0;
    _setupQuestion();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _setupQuestion() {
    _selected = null;
    _advancing = false;
    _qElapsed = 0;
    final q = _questions[_index];
    _memoryLeft = q.isMemoryQuestion ? 5 : 0;
  }

  void _onTick() {
    if (!mounted) return;
    setState(() {
      _qElapsed++;
      if (_memoryLeft > 0) _memoryLeft--;
      if (widget.isExam && widget.examDurationSeconds != null) {
        if (_examLeft > 0) {
          _examLeft--;
        } else {
          _finishAll();
        }
      }
    });
  }

  void _selectOption(int optIdx) {
    if (_advancing) return;
    final q = _questions[_index];
    if (q.isMemoryQuestion && _memoryLeft > 0) return;

    setState(() {
      _selected = optIdx;
      _advancing = true;
    });

    _records.add(
      AnswerRecord(
        index: _index + 1,
        topicId: q.topicId,
        prompt: q.prompt,
        explanation: q.explanation,
        selectedIndex: optIdx,
        correctIndex: q.correctIndex,
        elapsedSeconds: _qElapsed,
      ),
    );

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      if (_index + 1 < _questions.length) {
        setState(() {
          _index++;
          _setupQuestion();
        });
      } else {
        _finishAll();
      }
    });
  }

  Future<void> _finishAll() async {
    _ticker?.cancel();
    while (_records.length < _questions.length) {
      final i = _records.length;
      final q = _questions[i];
      _records.add(
        AnswerRecord(
          index: i + 1,
          topicId: q.topicId,
          prompt: q.prompt,
          explanation: q.explanation,
          selectedIndex: null,
          correctIndex: q.correctIndex,
          elapsedSeconds: 0,
        ),
      );
    }

    await widget.progress.recordSessionResult(
      title: widget.title,
      records: _records,
      isExam: widget.isExam,
      isDailyGeneral: widget.isDailyGeneral,
    );

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultSummaryScreen(
          title: widget.title,
          records: _records,
          progress: widget.progress,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _fmtTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final hideOptions = q.isMemoryQuestion && _memoryLeft > 0;
    final hideMemoryTop = q.isMemoryQuestion && _memoryLeft == 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        title: Text('${widget.title} (${_index + 1}/${_questions.length})', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        actions: [
          if (widget.isExam && widget.examDurationSeconds != null)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                  child: Text('⏱ ${_fmtTime(_examLeft)}', style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            backgroundColor: const Color(0xFFDDD6FE),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF7C3AED)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFDDD6FE), width: 2),
            ),
            child: Column(
              children: [
                Text(
                  q.prompt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF3B0764)),
                ),
                const SizedBox(height: 14),
                QuestionVisualCard(question: q, hideMemoryContent: hideMemoryTop),
                if (hideOptions) ...[
                  const SizedBox(height: 10),
                  Text('Şıklar $_memoryLeft sn sonra açılacak...', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF7C3AED))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!hideOptions)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemCount: 4,
              itemBuilder: (_, i) {
                Color border = const Color(0xFFDDD6FE);
                Color bg = Colors.white;
                if (_selected != null) {
                  if (i == q.correctIndex) {
                    border = const Color(0xFF16A34A);
                    bg = const Color(0xFFDCFCE7);
                  } else if (i == _selected) {
                    border = const Color(0xFFDC2626);
                    bg = const Color(0xFFFEE2E2);
                  }
                }
                return InkWell(
                  onTap: () => _selectOption(i),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border, width: 2.5),
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(q.optionLabels[i], style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                        ),
                        Expanded(child: Center(child: OptionVisualContent(question: q, index: i))),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class ResultSummaryScreen extends StatelessWidget {
  final String title;
  final List<AnswerRecord> records;
  final ProgressManager progress;

  const ResultSummaryScreen({
    super.key,
    required this.title,
    required this.records,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final correct = records.where((r) => r.isCorrect).length;
    final total = records.length;
    final pct = total == 0 ? 0 : (correct * 100 ~/ total);
    final stars = pct >= 85 ? 3 : (pct >= 60 ? 2 : 1);
    final xp = correct * 15 + (pct >= 70 ? 40 : 10);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const Spacer(),
              const Text('🏆', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(color: Color(0xFF6D28D9), fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                pct >= 70 ? 'Harika gidiyorsun!' : 'Güzel antrenman!',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF2E1065)),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Icon(
                    Icons.star_rounded,
                    size: 40,
                    color: i < stars ? const Color(0xFFFACC15) : const Color(0xFFCBD5E1),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(child: _StatBox(title: 'Doğru', value: '$correct/$total', icon: '✅')),
                  const SizedBox(width: 12),
                  Expanded(child: _StatBox(title: 'Başarı', value: '%$pct', icon: '📈')),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(18)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text('Kazanılan XP: +$xp', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                    Text('Toplam Kupa: ${progress.trophies}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => QuestionAnalysisScreen(title: title, records: records)),
                  ),
                  child: const Text('Cevaplarıma Bak', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4C1D95),
                    side: const BorderSide(color: Color(0xFFC4B5FD), width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                  child: const Text('Ana Sayfaya Dön', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final String icon;
  const _StatBox({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF3B0764))),
          Text(title, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class QuestionAnalysisScreen extends StatelessWidget {
  final String title;
  final List<AnswerRecord> records;

  const QuestionAnalysisScreen({super.key, required this.title, required this.records});

  @override
  Widget build(BuildContext context) {
    final correct = records.where((r) => r.isCorrect).length;
    final wrong = records.where((r) => !r.isCorrect && !r.isBlank).length;
    final blank = records.where((r) => r.isBlank).length;
    final pct = records.isEmpty ? 0 : (correct * 100 ~/ records.length);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        title: Text('$title • Sonuç Analizi', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('%$pct', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF16A34A))),
                Text('✅ $correct', style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('❌ $wrong', style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('➖ $blank', style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...records.map((r) {
            final color = r.isCorrect
                ? const Color(0xFF16A34A)
                : (r.isBlank ? const Color(0xFFD97706) : const Color(0xFFDC2626));
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Soru ${r.index}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF3B0764))),
                      const Spacer(),
                      Text(
                        r.isCorrect ? 'DOĞRU' : (r.isBlank ? 'BOŞ' : 'YANLIŞ'),
                        style: TextStyle(fontWeight: FontWeight.w900, color: color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text('Cevabın: ${r.selectedLetter}', style: const TextStyle(fontWeight: FontWeight.w700))),
                      Expanded(child: Text('Doğru: ${r.correctLetter}', style: const TextStyle(fontWeight: FontWeight.w700))),
                      TextButton(
                        onPressed: () => showModalBottomSheet(
                          context: context,
                          builder: (_) => Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Soru ${r.index} Çözümü', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 8),
                                Text(r.explanation),
                              ],
                            ),
                          ),
                        ),
                        child: const Text('💡 Çözüm'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
