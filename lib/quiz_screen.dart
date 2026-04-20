import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../quiz_data.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int _currentQuestion = 0;
  final List<int> _answers = [];
  int? _selectedOption;

  late AnimationController _questionController;
  late AnimationController _progressController;
  late AnimationController _bgController;
  late Animation<double> _questionFade;
  late Animation<Offset> _questionSlide;

  final List<Color> _questionColors = [
    const Color(0xFF6C63FF),
    const Color(0xFFFF6B6B),
    const Color(0xFFFFBE0B),
    const Color(0xFF06D6A0),
    const Color(0xFF118AB2),
    const Color(0xFFEF476F),
    const Color(0xFF26C6DA),
    const Color(0xFFAB47BC),
    const Color(0xFF42A5F5),
    const Color(0xFFFF7043),
  ];

  Color get _currentColor => _questionColors[_currentQuestion % _questionColors.length];

  @override
  void initState() {
    super.initState();

    _questionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _questionFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _questionController, curve: Curves.easeOut),
    );

    _questionSlide = Tween<Offset>(
      begin: const Offset(0.08, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _questionController, curve: Curves.easeOutCubic),
    );

    _questionController.forward();
    _progressController.forward();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _progressController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  void _selectOption(int index) {
    setState(() => _selectedOption = index);
  }

  void _nextQuestion() {
    if (_selectedOption == null) return;

    _answers.add(_selectedOption!);
    _questionController.reverse().then((_) {
      if (_currentQuestion < quizQuestions.length - 1) {
        setState(() {
          _currentQuestion++;
          _selectedOption = null;
        });
        _questionController.forward();
        _progressController.animateTo(
          (_currentQuestion + 1) / quizQuestions.length,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
        );
      } else {
        // Calculate result
        final counts = [0, 0, 0, 0];
        for (final a in _answers) counts[a]++;
        int maxIdx = 0;
        for (int i = 1; i < 4; i++) {
          if (counts[i] > counts[maxIdx]) maxIdx = i;
        }
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 700),
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: ResultScreen(
                resultKey: maxIdx,
                answerCounts: counts,
              ),
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = quizQuestions[_currentQuestion];
    final progress = (_currentQuestion + 1) / quizQuestions.length;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF0F0C29),
                  Color.lerp(
                    const Color(0xFF302B63),
                    _currentColor.withOpacity(0.4),
                    0.3,
                  )!,
                  const Color(0xFF24243E),
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 18),
                      ),
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        '${_currentQuestion + 1} / ${quizQuestions.length}',
                        key: ValueKey(_currentQuestion),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Progress bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: Colors.white.withOpacity(0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(_currentColor),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Question
              Expanded(
                child: FadeTransition(
                  opacity: _questionFade,
                  child: SlideTransition(
                    position: _questionSlide,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Question number badge
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: _currentColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _currentColor.withOpacity(0.4),
                              ),
                            ),
                            child: Text(
                              'Question ${_currentQuestion + 1}',
                              style: TextStyle(
                                color: _currentColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            question.question,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                              letterSpacing: -0.3,
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Options
                          Expanded(
                            child: ListView.separated(
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: question.options.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return _OptionCard(
                                  index: index,
                                  text: question.options[index],
                                  isSelected: _selectedOption == index,
                                  accentColor: _currentColor,
                                  onTap: () => _selectOption(index),
                                  animationDelay:
                                      Duration(milliseconds: index * 80),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Next button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: AnimatedOpacity(
                  opacity: _selectedOption != null ? 1.0 : 0.4,
                  duration: const Duration(milliseconds: 300),
                  child: GestureDetector(
                    onTap: _selectedOption != null ? _nextQuestion : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: double.infinity,
                      height: 58,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          colors: _selectedOption != null
                              ? [_currentColor, _currentColor.withOpacity(0.7)]
                              : [Colors.grey.shade700, Colors.grey.shade800],
                        ),
                        boxShadow: _selectedOption != null
                            ? [
                                BoxShadow(
                                  color: _currentColor.withOpacity(0.4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          _currentQuestion == quizQuestions.length - 1
                              ? 'See My Result  ✨'
                              : 'Next Question  →',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatefulWidget {
  final int index;
  final String text;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;
  final Duration animationDelay;

  const _OptionCard({
    required this.index,
    required this.text,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
    required this.animationDelay,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideIn;
  bool _pressed = false;

  static const _labels = ['A', 'B', 'C', 'D'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideIn = Tween<Offset>(
      begin: const Offset(0.1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(widget.animationDelay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeIn,
      child: SlideTransition(
        position: _slideIn,
        child: ScaleTransition(
          scale: _scale,
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onTap();
            },
            onTapCancel: () => setState(() => _pressed = false),
            child: AnimatedScale(
              scale: _pressed ? 0.97 : 1.0,
              duration: const Duration(milliseconds: 100),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: widget.isSelected
                      ? widget.accentColor.withOpacity(0.18)
                      : Colors.white.withOpacity(0.06),
                  border: Border.all(
                    color: widget.isSelected
                        ? widget.accentColor
                        : Colors.white.withOpacity(0.12),
                    width: widget.isSelected ? 2 : 1,
                  ),
                  boxShadow: widget.isSelected
                      ? [
                          BoxShadow(
                            color: widget.accentColor.withOpacity(0.25),
                            blurRadius: 16,
                            spreadRadius: 0,
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isSelected
                            ? widget.accentColor
                            : Colors.white.withOpacity(0.1),
                        border: Border.all(
                          color: widget.isSelected
                              ? widget.accentColor
                              : Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Center(
                        child: widget.isSelected
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 18)
                            : Text(
                                _labels[widget.index],
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        widget.text,
                        style: TextStyle(
                          color: widget.isSelected
                              ? Colors.white
                              : Colors.white.withOpacity(0.75),
                          fontSize: 15,
                          fontWeight: widget.isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
