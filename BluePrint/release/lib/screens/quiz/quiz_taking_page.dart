import 'dart:math';
import 'package:flutter/material.dart';

class QuizTakingPage extends StatefulWidget {
  final Map<String, dynamic> quizData;

  const QuizTakingPage({super.key, required this.quizData});

  @override
  State<QuizTakingPage> createState() => _QuizTakingPageState();
}

class _QuizTakingPageState extends State<QuizTakingPage>
    with TickerProviderStateMixin {
  late List<Map<String, dynamic>> _questions;
  late List<Map<String, dynamic>> _shuffledQuestions;
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isAnswered = false;
  String? _selectedAnswer;
  String? _correctAnswer;
  bool _showResult = false;
  late AnimationController _questionController;
  late AnimationController _answerController;
  late Animation<double> _questionAnimation;
  late Animation<double> _answerAnimation;

  @override
  void initState() {
    super.initState();
    _initializeQuiz();
    _setupAnimations();
  }

  void _initializeQuiz() {
    final quizData = widget.quizData['quiz_data']?['quiz'] ?? {};
    _questions = List<Map<String, dynamic>>.from(
      quizData['questions'] ?? []
    );
    
    // Shuffle questions for random order
    _shuffledQuestions = List.from(_questions);
    _shuffledQuestions.shuffle(Random());
    
    _loadCurrentQuestion();
  }

  void _setupAnimations() {
    _questionController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _answerController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _questionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _questionController,
      curve: Curves.easeOutBack,
    ));

    _answerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _answerController,
      curve: Curves.easeOut,
    ));

    _questionController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _answerController.forward();
    });
  }

  void _loadCurrentQuestion() {
    if (_currentQuestionIndex < _shuffledQuestions.length) {
      final question = _shuffledQuestions[_currentQuestionIndex];
      _correctAnswer = question['correct_answer'];
      
      // Shuffle answer options
      final options = List<String>.from(question['options'] ?? []);
      options.shuffle(Random());
      
      _shuffledQuestions[_currentQuestionIndex] = {
        ...question,
        'shuffled_options': options,
      };
      
      setState(() {
        _isAnswered = false;
        _selectedAnswer = null;
        _showResult = false;
      });
    }
  }

  void _selectAnswer(String answer) {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
      _showResult = true;
    });

    // Check if answer is correct
    if (answer == _correctAnswer) {
      _score++;
    }

    // Show result for 2 seconds, then move to next question
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _shuffledQuestions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      
      _questionController.reset();
      _answerController.reset();
      
      _loadCurrentQuestion();
      
      _questionController.forward();
      Future.delayed(const Duration(milliseconds: 200), () {
        _answerController.forward();
      });
    } else {
      _showQuizResults();
    }
  }

  void _showQuizResults() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizResultsPage(
          score: _score,
          totalQuestions: _shuffledQuestions.length,
          quizData: widget.quizData,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_shuffledQuestions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No questions available',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = _shuffledQuestions[_currentQuestionIndex];
    final shuffledOptions = currentQuestion['shuffled_options'] as List<String>? ?? [];

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${_currentQuestionIndex + 1} of ${_shuffledQuestions.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Score: $_score',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (_currentQuestionIndex + 1) / _shuffledQuestions.length,
                    backgroundColor: Colors.grey[700],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 8,
                  ),
                ],
              ),
            ),

            // Question
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Question Card
                    AnimatedBuilder(
                      animation: _questionAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _questionAnimation.value,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.quiz,
                                  size: 48,
                                  color: Colors.blue[700],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  currentQuestion['question'] ?? 'No question available',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 40),

                    // Answer Options
                    AnimatedBuilder(
                      animation: _answerAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _answerAnimation.value,
                          child: Column(
                            children: shuffledOptions.asMap().entries.map((entry) {
                              final index = entry.key;
                              final option = entry.value;
                              final isSelected = _selectedAnswer == option;
                              final isCorrect = option == _correctAnswer;
                              
                              Color backgroundColor;
                              Color textColor = Colors.white;
                              IconData? icon;
                              
                              if (_showResult) {
                                if (isCorrect) {
                                  backgroundColor = Colors.green;
                                  icon = Icons.check;
                                } else if (isSelected && !isCorrect) {
                                  backgroundColor = Colors.red;
                                  icon = Icons.close;
                                } else {
                                  backgroundColor = Colors.grey[600]!;
                                }
                              } else {
                                backgroundColor = _getAnswerColor(index);
                                if (isSelected) {
                                  backgroundColor = backgroundColor.withOpacity(0.8);
                                }
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => _selectAnswer(option),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: backgroundColor,
                                        borderRadius: BorderRadius.circular(16),
                                        border: isSelected && !_showResult
                                            ? Border.all(color: Colors.white, width: 3)
                                            : null,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                String.fromCharCode(65 + index), // A, B, C, D
                                                style: TextStyle(
                                                  color: textColor,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Text(
                                              option,
                                              style: TextStyle(
                                                color: textColor,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          if (icon != null)
                                            Icon(
                                              icon,
                                              color: textColor,
                                              size: 24,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAnswerColor(int index) {
    const colors = [
      Color(0xFF6366F1), // Purple
      Color(0xFF10B981), // Green
      Color(0xFFF59E0B), // Orange
      Color(0xFFEF4444), // Red
    ];
    return colors[index % colors.length];
  }
}

class QuizResultsPage extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final Map<String, dynamic> quizData;

  const QuizResultsPage({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.quizData,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (score / totalQuestions * 100).round();
    final isPassing = percentage >= 70;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Results Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: isPassing ? Colors.green : Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPassing ? Icons.celebration : Icons.sentiment_dissatisfied,
                  size: 60,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 32),

              // Score
              Text(
                '$score / $totalQuestions',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              Text(
                'Correct Answers',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[400],
                ),
              ),

              const SizedBox(height: 24),

              // Percentage
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: isPassing ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Message
              Text(
                isPassing ? 'Great job! 🎉' : 'Keep practicing! 💪',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                isPassing
                    ? 'You have a good understanding of this topic!'
                    : 'Don\'t worry, practice makes perfect!',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[400],
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Back to Quizzes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Restart quiz
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QuizTakingPage(quizData: quizData),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Retake Quiz',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
