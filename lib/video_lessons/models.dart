import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        correctIndex: json['correct_index'] as int,
        explanation: json['explanation'] as String,
      );
}

class Lesson {
  final String id;
  final String title;
  final String videoAsset;
  final String explainSimply;
  final List<QuizQuestion> quiz;

  const Lesson({
    required this.id,
    required this.title,
    required this.videoAsset,
    required this.explainSimply,
    required this.quiz,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
        id: json['id'] as String,
        title: json['title'] as String,
        videoAsset: json['video'] as String,
        explainSimply: (json['explain_simply'] as String?) ?? '',
        quiz: (json['quiz'] as List)
            .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
      );
}

/// One page in the vertical feed: either a video or a quiz.
abstract class FeedItem {
  const FeedItem();
}

class VideoItem extends FeedItem {
  final Lesson lesson;
  final int position; // 1-based position inside its group of 7
  final int groupSize;
  const VideoItem(this.lesson, this.position, this.groupSize);
}

class QuizItem extends FeedItem {
  final String quizId;
  final List<QuizQuestion> questions;
  const QuizItem(this.quizId, this.questions);
}

Future<List<Lesson>> loadLessons() async {
  final raw = await rootBundle.loadString('assets/video_lessons/lessons.json');
  final data = jsonDecode(raw) as Map<String, dynamic>;
  return (data['lessons'] as List)
      .map((l) => Lesson.fromJson(l as Map<String, dynamic>))
      .toList();
}

/// Videos in groups of [groupSize], each group followed by one quiz slide.
List<FeedItem> buildFeed(List<Lesson> lessons, {int groupSize = 7}) {
  final items = <FeedItem>[];
  for (var start = 0; start < lessons.length; start += groupSize) {
    final end = min(start + groupSize, lessons.length);
    final group = lessons.sublist(start, end);
    for (var i = 0; i < group.length; i++) {
      items.add(VideoItem(group[i], i + 1, group.length));
    }
    items.add(QuizItem(
      'quiz_${start ~/ groupSize + 1}',
      group.expand((l) => l.quiz).toList(),
    ));
  }
  return items;
}