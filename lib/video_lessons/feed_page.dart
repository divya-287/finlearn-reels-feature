import 'package:flutter/material.dart';

import 'models.dart';
import 'progress_store.dart';
import 'quiz_slide.dart';
import 'video_slide.dart';

class LessonFeedPage extends StatefulWidget {
  const LessonFeedPage({super.key});

  @override
  State<LessonFeedPage> createState() => _LessonFeedPageState();
}

class _LessonFeedPageState extends State<LessonFeedPage> {
  List<FeedItem>? _items;
  Set<String> _completed = {};
  String? _error;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lessons = await loadLessons();
      final done = await ProgressStore.loadCompleted();
      final scores = await ProgressStore.loadScores();
      debugPrint('Saved quiz scores: $scores'); // visible in the flutter run terminal
      if (!mounted) return;
      setState(() {
        _items = buildFeed(lessons);
        _completed = done;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _onVideoCompleted(String lessonId) async {
    await ProgressStore.markCompleted(lessonId);
    if (mounted) setState(() => _completed.add(lessonId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.black, body: _buildBody());
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load lessons:\n$_error',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
    final items = _items;
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final totalVideos = items.whereType<VideoItem>().length;
    return Stack(
      children: [
        PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: items.length,
          onPageChanged: (p) => setState(() => _page = p),
          itemBuilder: (context, i) {
            final item = items[i];
            if (item is VideoItem) {
              return VideoSlide(
                key: ValueKey(item.lesson.id),
                item: item,
                isActive: i == _page,
                onCompleted: () => _onVideoCompleted(item.lesson.id),
              );
            }
            final quiz = item as QuizItem;
            return QuizSlide(
              key: ValueKey(quiz.quizId),
              item: quiz,
              isLastItem: i == items.length - 1,
              onFinished: (score, total) =>
                  ProgressStore.saveScore(quiz.quizId, score, total),
            );
          },
        ),
        IgnorePointer(
          child: _TopBar(
            item: items[_page],
            done: _completed.length,
            total: totalVideos,
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final FeedItem item;
  final int done;
  final int total;
  const _TopBar({required this.item, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final it = item;
    String label = 'Quiz time';
    double progress = 1;
    if (it is VideoItem) {
      label = 'Video ${it.position} of ${it.groupSize}  ·  ${it.lesson.title}';
      progress = it.position / it.groupSize;
    }
    const style = TextStyle(
      color: Colors.white,
      fontSize: 14,
      shadows: [Shadow(blurRadius: 4)],
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: progress, minHeight: 4),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: Text(label, style: style)),
                Text('$done/$total watched', style: style),
              ],
            ),
          ],
        ),
      ),
    );
  }
}