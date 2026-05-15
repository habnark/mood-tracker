import 'package:flutter/material.dart';
import 'package:mood_tracker/constant/theme.dart';

enum MoodType { awful, sad, neutral, content, happy }

class MoodEntry {
  final String    id;
  final MoodType  mood;
  final DateTime  timestamp;

  MoodEntry({required this.mood, required this.timestamp})
      : id = '${timestamp.millisecondsSinceEpoch}';
}

abstract class MoodMeta {
  static String label(MoodType m) => const {
    MoodType.awful:   'Awful',
    MoodType.sad:     'Sad',
    MoodType.neutral: 'Neutral',
    MoodType.content: 'Content',
    MoodType.happy:   'Happy',
  }[m]!;

  static Color color(MoodType m) => const {
    MoodType.awful:   AppColors.mAwful,
    MoodType.sad:     AppColors.mSad,
    MoodType.neutral: AppColors.mNeutral,
    MoodType.content: AppColors.mContent,
    MoodType.happy:   AppColors.mHappy,
  }[m]!;

  static Color bgColor(MoodType m) => {
    MoodType.awful:   AppColors.mAwful.withOpacity(0.10),
    MoodType.sad:     AppColors.mSad.withOpacity(0.10),
    MoodType.neutral: AppColors.mNeutral.withOpacity(0.10),
    MoodType.content: AppColors.mContent.withOpacity(0.10),
    MoodType.happy:   AppColors.mHappy.withOpacity(0.10),
  }[m]!;

  static String emoji(MoodType m) => const {
    MoodType.awful:   '😣',
    MoodType.sad:     '😔',
    MoodType.neutral: '😐',
    MoodType.content: '🙂',
    MoodType.happy:   '😄',
  }[m]!;
}