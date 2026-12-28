import 'package:flutter/material.dart';

import 'models.dart';

class QuizSlide extends StatefulWidget {
  final QuizItem item;
  final bool isLastItem;
  final void Function(int score, int total) onFinished;

  const QuizSlide({
    super.key,
    required this.item,
    required this.isLastItem,
    required this.onFinished,
  });

  @override
  State<QuizSlide> createState() => _QuizSlideState();
}

class _QuizSlideState extends State<QuizSlide> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _done = false;

  List<QuizQuestion> get _questions => widget.item.questions;
  QuizQuestion get _q => _questions[_index];

  void _choose(int i) {
    if (_selected != null) return; // answer is locked after the first tap
    setState(() {
      _selected = i;
      if (i == _q.correctIndex) _score++;
    });
  }

  void _next() {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selected = null;
      });
    } else {
      setState(() => _done = true);
      widget.onFinished(_score, _questions.length);
    }
  }

  void _retry() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _done = false;
    });
  }

  Color _optionColor(int i) {
    if (_selected == null) return Colors.white12;
    if (i == _q.correctIndex) return Colors.green.shade700;
    if (i == _selected) return Colors.red.shade700;
    return Colors.white12;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111827),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          child: _questions.isEmpty
              ? const Center(
                  child: Text('No questions yet', style: TextStyle(color: Colors.white)),
                )
              : (_done ? _buildResult() : _buildQuestion()),
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final answered = _selected != null;
    final correct = _selected == _q.correctIndex;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Question ${_index + 1} of ${_questions.length}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Text(
            _q.question,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < _q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FilledButton(
                onPressed: () => _choose(i),
                style: FilledButton.styleFrom(
                  backgroundColor: _optionColor(i),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                ),
                child: Text(
                  _q.options[i],
                  style: const TextStyle(color: Colors.white, fontSize: 17),
                ),
              ),
            ),
          if (answered) ...[
            const SizedBox(height: 8),
            Text(
              correct ? 'Correct!' : 'Not quite.',
              style: TextStyle(
                color: correct ? Colors.greenAccent : Colors.redAccent,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _q.explanation,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _next,
              child: Text(
                _index + 1 < _questions.length ? 'Next question' : 'See my score',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResult() {
    final total = _questions.length;
    final ratio = _score / total;
    final message = ratio >= 0.8
        ? 'Great work!'
        : ratio >= 0.5
            ? 'Good start. Rewatch the ones you missed.'
            : 'Rewatch the videos and try again.';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Your score',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 18),
        ),
        Text(
          '$_score / $total',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 64,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(height: 24),
        OutlinedButton(onPressed: _retry, child: const Text('Try again')),
        const SizedBox(height: 24),
        Text(
          widget.isLastItem ? 'You have finished all the lessons!' : 'Swipe up to continue',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        if (!widget.isLastItem)
          const Icon(Icons.keyboard_arrow_up, color: Colors.white70, size: 32),
      ],
    );
  }
}