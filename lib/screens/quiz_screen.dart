import 'package:flutter/material.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:rank_rusher/models.dart';
import 'package:rank_rusher/services/firebase_service.dart';

class QuizScreen extends StatefulWidget {
  final String subjectId;
  final String chapterId;
  final String quizId;

  const QuizScreen({
    super.key,
    required this.subjectId,
    required this.chapterId,
    required this.quizId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  Timer? _timer;
  int _timeLeft = 30;
  List<Question> _questions = [];
  bool _isLoading = true;
  String? _selectedOption;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    final questions = await FirebaseService.getQuestions(widget.quizId);
    if (mounted) {
      setState(() {
        _questions = questions;
        _isLoading = false;
        if (_questions.isNotEmpty) {
          startTimer();
        }
      });
    }
  }

  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_timeLeft > 0) {
            _timeLeft--;
          } else {
            _nextQuestion();
          }
        });
      }
    });
  }

  void _answerQuestion(String selectedOption) {
    setState(() {
      _selectedOption = selectedOption;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (_questions[_currentIndex].answer == selectedOption) {
        _score++;
      }
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _timeLeft = 30; // Reset timer for next question
        _selectedOption = null;
        startTimer();
      });
    } else {
      _navigateToResult();
    }
  }

  void _navigateToResult() {
    _timer?.cancel();
    context.go(
      '/result/${widget.subjectId}/${widget.chapterId}/${widget.quizId}?score=$_score&totalQuestions=${_questions.length}',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(
          child: Text('No questions available for this quiz yet.'),
        ),
      );
    }

    final currentQuestion = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(
                begin: 0,
                end: (_currentIndex + 1) / _questions.length),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, child) => LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.surface.withAlpha(230),
              Theme.of(context).colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Question ${_currentIndex + 1}/${_questions.length}',
                      style: Theme.of(context).textTheme.titleMedium),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 20,
                          color: _timeLeft <= 10 ? Colors.red : null),
                      const SizedBox(width: 4),
                      Text('$_timeLeft sec',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: _timeLeft <= 10 ? Colors.red : null,
                              )),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                currentQuestion.question,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ...currentQuestion.options.map((option) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ElevatedButton(
                    onPressed:
                        _selectedOption == null ? () => _answerQuestion(option) : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      textStyle: Theme.of(context).textTheme.titleMedium,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: _getOptionColor(option),
                    ),
                    child: Text(option),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Color? _getOptionColor(String option) {
    if (_selectedOption == null) {
      return null; // Default color
    }
    if (option == _questions[_currentIndex].answer) {
      return Colors.green.withAlpha(179);
    }
    if (option == _selectedOption) {
      return Colors.red.withAlpha(179);
    }
    return Colors.grey.withAlpha(128);
  }
}
