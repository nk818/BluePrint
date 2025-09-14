import 'package:flutter/material.dart';
import 'package:app/services/document_service.dart';
import 'package:app/services/document_quiz_service.dart';

class QuizUploadPage extends StatefulWidget {
  const QuizUploadPage({super.key});

  @override
  State<QuizUploadPage> createState() => _QuizUploadPageState();
}

class _QuizUploadPageState extends State<QuizUploadPage> {
  List<Map<String, dynamic>> _documents = [];
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _selectedDocument;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await DocumentService.getUserDocuments();
      
      if (result['success']) {
        setState(() {
          _documents = List<Map<String, dynamic>>.from(
            result['data']['results'] ?? []
          );
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = result['error'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading documents: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _generateQuiz() async {
    if (_selectedDocument == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a document first'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      // Simulate quiz generation API call
      // In a real implementation, you would call your quiz generation service
      await Future.delayed(const Duration(seconds: 2));

      // Mock quiz data based on the provided example
      final mockQuizData = {
        "metadata": {
          "generated_at": DateTime.now().toIso8601String(),
          "num_questions": 3,
          "text_length": 656,
          "word_count": 81
        },
        "quiz": {
          "created_at": DateTime.now().toIso8601String(),
          "questions": [
            {
              "correct_answer": "User authentication",
              "options": [
                "User authentication",
                "Weather forecasting", 
                "Music streaming",
                "Food delivery"
              ],
              "question": "What are some of the features included in the platform?",
              "question_number": 1
            },
            {
              "correct_answer": "Notes and flashcards",
              "options": [
                "Cats and dogs",
                "Notes and flashcards",
                "Bird watching",
                "Car racing"
              ],
              "question": "What are some of the learning objects available on the platform?",
              "question_number": 2
            },
            {
              "correct_answer": "Through Q&A and study groups",
              "options": [
                "Through cooking recipes",
                "Through Q&A and study groups",
                "Through gardening tips",
                "Through fashion advice"
              ],
              "question": "How does the platform support collaboration among users?",
              "question_number": 3
            }
          ],
          "topic": "Educational Platform Features",
          "total_questions": 3
        },
        "success": true
      };

      // Create the quiz in the backend
      final result = await DocumentQuizService.createQuiz(
        documentId: _selectedDocument!['id'],
        filename: _selectedDocument!['filename'] ?? 'Unknown Document',
        topic: (mockQuizData['quiz'] as Map<String, dynamic>?)?['topic'] ?? 'Generated Quiz',
        totalQuestions: (mockQuizData['quiz'] as Map<String, dynamic>?)?['total_questions'] ?? 0,
        textLength: (mockQuizData['metadata'] as Map<String, dynamic>?)?['text_length'] ?? 0,
        wordCount: (mockQuizData['metadata'] as Map<String, dynamic>?)?['word_count'] ?? 0,
        quizData: mockQuizData,
      );

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Quiz generated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create quiz: ${result['error']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating quiz: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Generate Quiz'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          if (_selectedDocument != null && !_isGenerating)
            TextButton(
              onPressed: _generateQuiz,
              child: const Text(
                'Generate',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Document',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose a document to generate a quiz from',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading documents...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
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
              'Error loading documents',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDocuments,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_documents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No documents found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Upload some documents first to generate quizzes',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _documents.length,
      itemBuilder: (context, index) {
        final document = _documents[index];
        final isSelected = _selectedDocument?['id'] == document['id'];
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue[50] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.description,
                color: isSelected ? Colors.blue[700] : Colors.grey[600],
                size: 24,
              ),
            ),
            title: Text(
              document['filename'] ?? 'Unknown Document',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.blue[700] : Colors.black87,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (document['topic'] != null)
                  Text(
                    'Topic: ${document['topic']}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  'Uploaded: ${_formatDate(document['created_at'] ?? '')}',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            trailing: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Colors.blue[700],
                    size: 24,
                  )
                : const Icon(
                    Icons.radio_button_unchecked,
                    color: Colors.grey,
                    size: 24,
                  ),
            onTap: () {
              setState(() {
                _selectedDocument = document;
              });
            },
          ),
        );
      },
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}
