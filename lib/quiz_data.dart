import 'package:flutter/material.dart';
class QuizQuestion {
  final String question;
  final List<String> options;

  const QuizQuestion({required this.question, required this.options});
}

class PersonalityResult {
  final String type;
  final String emoji;
  final String description;
  final String strength;
  final Color color;
  final Color secondaryColor;
  final List<String> traits;

  const PersonalityResult({
    required this.type,
    required this.emoji,
    required this.description,
    required this.strength,
    required this.color,
    required this.secondaryColor,
    required this.traits,
  });
}

// import 'package:flutter/material.dart';

const List<QuizQuestion> quizQuestions = [
  QuizQuestion(
    question: 'How do you prefer to spend your free time?',
    options: [
      'Reading, thinking, or doing something alone',
      'Hanging out with friends or family',
      'Trying something new or adventurous',
      'Planning goals or organizing tasks',
    ],
  ),
  QuizQuestion(
    question: 'When faced with a problem, you:',
    options: [
      'Think deeply before acting',
      'Ask others for advice',
      'Jump in and try things out',
      'Make a structured plan',
    ],
  ),
  QuizQuestion(
    question: 'In a group project, you are usually:',
    options: [
      'The quiet thinker',
      'The communicator',
      'The energetic contributor',
      'The leader/organizer',
    ],
  ),
  QuizQuestion(
    question: 'What motivates you most?',
    options: [
      'Knowledge and understanding',
      'Relationships and connection',
      'Excitement and experiences',
      'Achievement and success',
    ],
  ),
  QuizQuestion(
    question: 'How do you make decisions?',
    options: [
      'Carefully and logically',
      'Based on feelings and people',
      'Quickly and instinctively',
      'Strategically and practically',
    ],
  ),
  QuizQuestion(
    question: 'Your ideal weekend is:',
    options: [
      'Calm and peaceful',
      'Social and fun',
      'Adventurous and spontaneous',
      'Productive and planned',
    ],
  ),
  QuizQuestion(
    question: 'How do you handle stress?',
    options: [
      'Withdraw and reflect',
      'Talk it out with someone',
      'Distract yourself with activities',
      'Tackle it step-by-step',
    ],
  ),
  QuizQuestion(
    question: 'Which describes you best?',
    options: [
      'Thoughtful',
      'Friendly',
      'Energetic',
      'Organized',
    ],
  ),
  QuizQuestion(
    question: 'What role do you play among friends?',
    options: [
      'The listener',
      'The supporter',
      'The entertainer',
      'The planner',
    ],
  ),
  QuizQuestion(
    question: 'Your biggest strength is:',
    options: [
      'Intelligence',
      'Empathy',
      'Courage',
      'Discipline',
    ],
  ),
];

const Map<int, PersonalityResult> personalityResults = {
  0: PersonalityResult(
    type: 'The Thinker',
    emoji: '🧠',
    description:
        'You are a deep, reflective soul who finds meaning in ideas and solitude. Your analytical mind allows you to understand the world in ways others often miss.',
    strength: 'Intelligence & Wisdom',
    color: Color(0xFF6C63FF),
    secondaryColor: Color(0xFF9B8FFF),
    traits: ['Analytical', 'Reflective', 'Thoughtful', 'Introspective', 'Curious'],
  ),
  1: PersonalityResult(
    type: 'The Connector',
    emoji: '💛',
    description:
        'You thrive on human connection and are the emotional glue that holds groups together. Your empathy and warmth make people feel seen and valued.',
    strength: 'Empathy & Relationships',
    color: Color(0xFFFF6B6B),
    secondaryColor: Color(0xFFFF9A9E),
    traits: ['Empathetic', 'Warm', 'Social', 'Supportive', 'Friendly'],
  ),
  2: PersonalityResult(
    type: 'The Adventurer',
    emoji: '🌟',
    description:
        'You are full of energy, excitement, and a hunger for new experiences. Life is your playground and you embrace every challenge with enthusiasm.',
    strength: 'Courage & Spontaneity',
    color: Color(0xFFFFBE0B),
    secondaryColor: Color(0xFFFFD166),
    traits: ['Bold', 'Energetic', 'Spontaneous', 'Brave', 'Enthusiastic'],
  ),
  3: PersonalityResult(
    type: 'The Leader',
    emoji: '👑',
    description:
        'You are driven, disciplined, and naturally take charge. Your strategic mind and strong work ethic inspire others to achieve their best.',
    strength: 'Discipline & Vision',
    color: Color(0xFF06D6A0),
    secondaryColor: Color(0xFF4ECDC4),
    traits: ['Decisive', 'Organized', 'Strategic', 'Ambitious', 'Disciplined'],
  ),
};
