import 'dart:async';
import 'package:flutter/material.dart';
import 'models.dart';
import 'question_bank.dart';
import 'sound_manager.dart';
import 'visual_widgets.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final ProgressManager progress;
  final int questionCount;
  final String? filterTopicId;
  final Difficulty? fixedDifficulty;
  final bool isExam;
  final int? examDurationSeconds;
  final bool isDailyGeneral;

  const QuizScreen({
    super.key,
    required this.title,
    required this.progress,
    required this.questionCount,
    this.filterTopicId,
    this.fixedDifficulty,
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
      fixedDifficulty: widget.fixedDifficulty,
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
      if (_memoryLeft > 0) {
        _memoryLeft--;
        if (_memoryLeft <= 3 && _memoryLeft > 0) {
          SoundManager.instance.playTick();
        }
      }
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

    if (optIdx == q.correctIndex) {
      SoundManager.instance.playCorrect();
    } else {
      SoundManager.instance.playWrong();
    }

    _records.add(
      AnswerRecord(
        index: _index + 1,
        topicId: q.topicId,
        prompt: q.prompt,
        explanation: q.explanation,
        selectedIndex: optIdx,
        correctIndex: q.correctIndex,
        elapsedSeconds: _qElapsed,
        question: q,
      ),
    );

    Future.delayed(const Duration(milliseconds: 650), () {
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
          question: q,
        ),
      );
    }

    await widget.progress.recordSessionResult(
      title: widget.title,
      records: _records,
      isExam: widget.isExam,
      isDailyGeneral: widget.isDailyGeneral,
    );

    SoundManager.instance.playWin();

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
        title: Text('${widget.title} (${_index + 1}/${_questions.length})', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        actions: [
          AnimatedBuilder(
            animation: SoundManager.instance,
            builder: (_, __) => IconButton(
              icon: Icon(
                SoundManager.instance.isMuted
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
              ),
              onPressed: () => SoundManager.instance.toggleMute(),
            ),
          ),
          if (widget.isExam && widget.examDurationSeconds != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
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
                if (q.isMemoryQuestion)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: hideOptions ? const Color(0xFFFFEDD5) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '👁 AKLINDA TUT ${hideOptions ? "($_memoryLeft sn)" : ""}',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: hideOptions ? const Color(0xFFEA580C) : Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: !hideOptions ? const Color(0xFFEDE9FE) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '❓ SORU',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: !hideOptions ? const Color(0xFF6D28D9) : Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  q.prompt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF3B0764)),
                ),
                const SizedBox(height: 14),
                QuestionVisualCard(question: q, hideMemoryContent: hideMemoryTop),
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
    final wrongCount = records.where((r) => !r.isCorrect).length;
    final total = records.length;
    final pct = total == 0 ? 0 : (correct * 100 ~/ total);
    final stars = pct >= 85 ? 3 : (pct >= 60 ? 2 : 1);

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
                  (i) => Icon(Icons.star_rounded, size: 40, color: i < stars ? const Color(0xFFFACC15) : const Color(0xFFCBD5E1)),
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
                    MaterialPageRoute(
                      builder: (_) => QuestionAnalysisScreen(
                        title: title,
                        records: records,
                        initialOnlyWrong: wrongCount > 0,
                      ),
                    ),
                  ),
                  child: Text(
                    wrongCount > 0 ? 'Yanlışlarımı İncele ($wrongCount Soru)' : 'Tüm Cevaplara Bak',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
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

class QuestionAnalysisScreen extends StatefulWidget {
  final String title;
  final List<AnswerRecord> records;
  final bool initialOnlyWrong;

  const QuestionAnalysisScreen({
    super.key,
    required this.title,
    required this.records,
    this.initialOnlyWrong = true,
  });

  @override
  State<QuestionAnalysisScreen> createState() => _QuestionAnalysisScreenState();
}

class _QuestionAnalysisScreenState extends State<QuestionAnalysisScreen> {
  late bool _onlyWrong;

  @override
  void initState() {
    super.initState();
    _onlyWrong = widget.initialOnlyWrong;
  }

  @override
  Widget build(BuildContext context) {
    final correct = widget.records.where((r) => r.isCorrect).length;
    final wrong = widget.records.where((r) => !r.isCorrect && !r.isBlank).length;
    final blank = widget.records.where((r) => r.isBlank).length;
    final shown = _onlyWrong ? widget.records.where((r) => !r.isCorrect).toList() : widget.records;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        title: Text('${widget.title} • Değerlendirme', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text('Yanlış & Boş (${wrong + blank})')),
                  selected: _onlyWrong,
                  onSelected: (_) => setState(() => _onlyWrong = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text('Tümü (${widget.records.length}) • ✅$correct')),
                  selected: !_onlyWrong,
                  onSelected: (_) => setState(() => _onlyWrong = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: const Text(
                'Tebrikler! Hiç yanlışın yok 🎉',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF16A34A)),
              ),
            ),
          ...shown.map((r) {
            final statusColor = r.isCorrect
                ? const Color(0xFF16A34A)
                : (r.isBlank ? const Color(0xFFD97706) : const Color(0xFFDC2626));
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.5), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Soru ${r.index}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF3B0764))),
                      const Spacer(),
                      Text(
                        r.isCorrect ? 'DOĞRU' : (r.isBlank ? 'BOŞ' : 'YANLIŞ'),
                        style: TextStyle(fontWeight: FontWeight.w900, color: statusColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(r.prompt, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  if (r.question != null) ...[
                    const SizedBox(height: 10),
                    Center(child: QuestionVisualCard(question: r.question!, hideMemoryContent: false)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Text('Senin Cevabın (${r.selectedLetter})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFFB91C1C))),
                                const SizedBox(height: 6),
                                r.selectedIndex != null
                                    ? OptionVisualContent(question: r.question!, index: r.selectedIndex!)
                                    : const Text('Boş', style: TextStyle(fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Text('Doğru Cevap (${r.correctLetter})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
                                const SizedBox(height: 6),
                                OptionVisualContent(question: r.question!, index: r.correctIndex),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '💡 ${r.explanation}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF4C1D95)),
                    ),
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
