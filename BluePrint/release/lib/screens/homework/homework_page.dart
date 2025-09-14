import 'package:flutter/material.dart';

class HomeworkPage extends StatefulWidget {
  final Map<String, dynamic> classData;

  const HomeworkPage({super.key, required this.classData});

  @override
  State<HomeworkPage> createState() => _HomeworkPageState();
}

class _HomeworkPageState extends State<HomeworkPage> {
  final List<Map<String, dynamic>> _assignments = [
    {
      'id': 1,
      'title': 'Problem Set 1: Basic Concepts',
      'description': 'Solve problems 1-10 from Chapter 1',
      'dueDate': DateTime.now().add(const Duration(days: 3)),
      'points': 100,
      'status': 'Not Started',
      'priority': 'High',
      'type': 'Problem Set',
    },
    {
      'id': 2,
      'title': 'Research Paper: Topic Analysis',
      'description': 'Write a 5-page analysis on assigned topic',
      'dueDate': DateTime.now().add(const Duration(days: 7)),
      'points': 150,
      'status': 'In Progress',
      'priority': 'High',
      'type': 'Essay',
    },
    {
      'id': 3,
      'title': 'Lab Report: Experiment 3',
      'description': 'Complete lab report with data analysis',
      'dueDate': DateTime.now().add(const Duration(days: 2)),
      'points': 80,
      'status': 'Submitted',
      'priority': 'Medium',
      'type': 'Lab Report',
    },
    {
      'id': 4,
      'title': 'Group Project: Presentation',
      'description': 'Prepare 15-minute presentation with slides',
      'dueDate': DateTime.now().add(const Duration(days: 10)),
      'points': 200,
      'status': 'Not Started',
      'priority': 'Medium',
      'type': 'Presentation',
    },
    {
      'id': 5,
      'title': 'Reading Assignment: Chapter 5',
      'description': 'Read and summarize key concepts',
      'dueDate': DateTime.now().add(const Duration(days: 1)),
      'points': 50,
      'status': 'In Progress',
      'priority': 'Low',
      'type': 'Reading',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Homework & Assignments',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Track your assignments and deadlines',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Stats Cards
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Due Soon',
                    '2',
                    Colors.red,
                    Icons.schedule,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'In Progress',
                    '2',
                    Colors.orange,
                    Icons.work,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Completed',
                    '1',
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
          ),

          // Assignments List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _assignments.length,
              itemBuilder: (context, index) {
                final assignment = _assignments[index];
                return _buildAssignmentCard(assignment);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
    Color statusColor;
    IconData statusIcon;
    
    switch (assignment['status']) {
      case 'Submitted':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'In Progress':
        statusColor = Colors.orange;
        statusIcon = Icons.work;
        break;
      default:
        statusColor = Colors.blue;
        statusIcon = Icons.assignment;
    }

    final daysUntilDue = assignment['dueDate'].difference(DateTime.now()).inDays;
    final isOverdue = daysUntilDue < 0;
    final isDueSoon = daysUntilDue <= 1 && daysUntilDue >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isOverdue ? Border.all(color: Colors.red.withOpacity(0.3)) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: statusColor, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        assignment['status'],
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(assignment['priority']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    assignment['priority'],
                    style: TextStyle(
                      color: _getPriorityColor(assignment['priority']),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Title
            Text(
              assignment['title'],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Description
            Text(
              assignment['description'],
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Details
            Row(
              children: [
                _buildDetailChip(
                  Icons.assignment,
                  assignment['type'],
                  Colors.purple,
                ),
                const SizedBox(width: 8),
                _buildDetailChip(
                  Icons.stars,
                  '${assignment['points']} pts',
                  Colors.amber,
                ),
                const SizedBox(width: 8),
                _buildDetailChip(
                  Icons.schedule,
                  _formatDueDate(assignment['dueDate']),
                  isOverdue ? Colors.red : isDueSoon ? Colors.orange : Colors.blue,
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _openAssignment(assignment),
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _getButtonText(assignment['status']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    
    if (difference.inDays < 0) {
      return 'Overdue';
    } else if (difference.inDays == 0) {
      return 'Due today';
    } else if (difference.inDays == 1) {
      return 'Due tomorrow';
    } else {
      return 'Due in ${difference.inDays} days';
    }
  }

  String _getButtonText(String status) {
    switch (status) {
      case 'Submitted':
        return 'View Submission';
      case 'In Progress':
        return 'Continue Work';
      default:
        return 'Start Assignment';
    }
  }

  void _openAssignment(Map<String, dynamic> assignment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${assignment['title']}...'),
        backgroundColor: Colors.blue[700],
      ),
    );
    
    // TODO: Navigate to assignment detail page
  }
}
