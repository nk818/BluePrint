import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:app/services/document_service.dart';
import 'package:app/screens/summary/document_detail_page.dart';

class SummaryPage extends StatefulWidget {
  final Map<String, dynamic> classData;

  const SummaryPage({super.key, required this.classData});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _noteController = TextEditingController();
  final List<Map<String, dynamic>> _uploads = [];
  final List<Map<String, dynamic>> _notes = [];
  List<Map<String, dynamic>> _documents = [];
  bool _isLoadingDocuments = true;
  String? _error;
  String? _debugInfo;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoadingDocuments = true;
      _error = null;
    });

    try {
      print('🔍 Making GET request to api/documents...');
      final result = await DocumentService.getUserDocuments();
      
      print('📥 API Response received:');
      print('Success: ${result['success']}');
      print('Data: ${result['data']}');
      print('Error: ${result['error']}');
      
      // Store debug info for UI display
      _debugInfo = 'Success: ${result['success']}\nData: ${result['data']}\nError: ${result['error']}';
      
      if (result['success']) {
        final documents = List<Map<String, dynamic>>.from(
          result['data']['results'] ?? []
        );
        
        print('📄 Documents found: ${documents.length}');
        for (int i = 0; i < documents.length; i++) {
          print('Document $i: ${documents[i]}');
        }
        
        setState(() {
          _documents = documents;
          _isLoadingDocuments = false;
        });
      } else {
        print('❌ API Error: ${result['error']}');
        setState(() {
          _error = result['error'];
          _isLoadingDocuments = false;
        });
      }
    } catch (e) {
      print('💥 Exception caught: $e');
      setState(() {
        _error = 'Error loading documents: ${e.toString()}';
        _isLoadingDocuments = false;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _uploads.add({
            'type': 'image',
            'path': image.path,
            'name': image.name,
            'timestamp': DateTime.now(),
          });
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _takePicture() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _uploads.add({
            'type': 'image',
            'path': image.path,
            'name': image.name,
            'timestamp': DateTime.now(),
          });
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo captured successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error taking picture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );

      if (result != null) {
        setState(() {
          _uploads.add({
            'type': 'file',
            'path': result.files.single.path!,
            'name': result.files.single.name,
            'timestamp': DateTime.now(),
          });
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _addTextNote() {
    if (_noteController.text.trim().isNotEmpty) {
      setState(() {
        _notes.add({
          'type': 'text',
          'text': _noteController.text.trim(),
          'timestamp': DateTime.now(),
        });
      });
      
      _noteController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _deleteUpload(int index) {
    setState(() {
      _uploads.removeAt(index);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('File deleted'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _deleteNote(int index) {
    setState(() {
      _notes.removeAt(index);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Note deleted'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                          'Notes & Documents',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                          'Take notes and view document summaries',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: _loadDocuments,
                      icon: Icon(
                        Icons.refresh,
                        color: Colors.blue[700],
                      ),
                      tooltip: 'Refresh documents',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Text Input Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    hintText: 'Write your notes here...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _addTextNote,
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                
                // Upload Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildUploadButton(
                      icon: Icons.add,
                      label: 'Upload',
                      color: Colors.blue[700]!,
                      onTap: _pickFile,
                    ),
                    _buildUploadButton(
                      icon: Icons.camera_alt,
                      label: 'Camera',
                      color: Colors.green[700]!,
                      onTap: _takePicture,
                    ),
                    _buildUploadButton(
                      icon: Icons.image,
                      label: 'Gallery',
                      color: Colors.purple[700]!,
                      onTap: _pickImage,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Debug Info Section (only show if there's debug info)
          if (_debugInfo != null)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bug_report, color: Colors.orange[700], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Debug Info',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _debugInfo = null;
                          });
                        },
                        icon: const Icon(Icons.close, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      _debugInfo!,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: Colors.grey[700],
                      ),
                    ),
                ),
              ],
            ),
          ),

          // Content List
          Expanded(
            child: _buildContentList(),
          ),
        ],
      ),
    );
  }

  Widget _buildContentList() {
    if (_isLoadingDocuments) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading document summaries...'),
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
              'Error loading summaries',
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

    if (_documents.isEmpty && _uploads.isEmpty && _notes.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
                    padding: const EdgeInsets.all(16),
      itemCount: _documents.length + _uploads.length + _notes.length,
                    itemBuilder: (context, index) {
        if (index < _documents.length) {
          final document = _documents[index];
          return _buildDocumentSummaryItem(document, index);
        } else if (index < _documents.length + _notes.length) {
          final noteIndex = index - _documents.length;
          final note = _notes[noteIndex];
          return _buildNoteItem(note, noteIndex);
                      } else {
          final uploadIndex = index - _documents.length - _notes.length;
                        final upload = _uploads[uploadIndex];
                        return _buildUploadItem(upload, uploadIndex);
                      }
                    },
    );
  }

  Widget _buildDocumentSummaryItem(Map<String, dynamic> document, int index) {
    final filename = document['filename'] ?? 'Unknown Document';
    final keyPoints = List<String>.from(document['extracted_key_points'] ?? []);
    final summaryData = document['summary_data'] ?? {};
    final originalText = summaryData['original_text'] ?? '';
    final isProcessed = document['is_processed'] ?? false;
    final isSuccessful = document['is_successful'] ?? false;
    final learnMethod = document['learn_method'] ?? 'summary';
    final createdAt = document['created_at'] ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DocumentDetailPage(document: document),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with gradient and icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getMethodColor(learnMethod).withOpacity(0.9),
                    _getMethodColor(learnMethod).withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getDocumentIcon(learnMethod),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getDisplayTitle(filename),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(createdAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(isProcessed, isSuccessful),
                ],
              ),
            ),

            // Content Preview
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key Points Preview
                  if (keyPoints.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 18,
                          color: _getMethodColor(learnMethod),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Key Points (${keyPoints.length})',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _getMethodColor(learnMethod),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...keyPoints.take(2).map((point) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getMethodColor(learnMethod).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _getMethodColor(learnMethod).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: _getMethodColor(learnMethod),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              point,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    )),
                    if (keyPoints.length > 2)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+${keyPoints.length - 2} more key points',
                          style: TextStyle(
                            fontSize: 13,
                            color: _getMethodColor(learnMethod),
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                  ],

                  // Summary Preview
                  if (originalText.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.summarize_outlined,
                          size: 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Summary',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Text(
                        originalText.length > 150 
                            ? '${originalText.substring(0, 150)}...'
                            : originalText,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap to view full summary and all key points',
                      style: TextStyle(
                        fontSize: 12,
                        color: _getMethodColor(learnMethod),
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],

                  // Portfolio info if available
                  if (document['portfolio'] != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.school_outlined,
                            size: 16,
                            color: Colors.blue[600],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'From: ${document['portfolio']?['professor'] ?? 'Unknown'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[800],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(bool isProcessed, bool isSuccessful) {
    String label;
    Color color;
    
    if (!isProcessed) {
      label = 'Processing';
      color = Colors.orange;
    } else if (isSuccessful) {
      label = 'Ready';
      color = Colors.green;
    } else {
      label = 'Failed';
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  IconData _getDocumentIcon(String learnMethod) {
    switch (learnMethod) {
      case 'summary':
        return Icons.summarize_outlined;
      case 'extract':
        return Icons.content_cut_outlined;
      case 'analyze':
        return Icons.analytics_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  Color _getMethodColor(String learnMethod) {
    switch (learnMethod) {
      case 'summary':
        return const Color(0xFF6366F1); // Indigo
      case 'extract':
        return const Color(0xFF10B981); // Emerald
      case 'analyze':
        return const Color(0xFFF59E0B); // Amber
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  String _getDisplayTitle(String filename) {
    final nameWithoutExt = filename.split('.').first;
    return nameWithoutExt.replaceAll('_', ' ').replaceAll('-', ' ');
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

  Widget _buildUploadButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      child: Container(
        height: 300,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.summarize_outlined,
              size: 60,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No content yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start writing notes or upload files\nto create your first summary',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteItem(Map<String, dynamic> note, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.text_fields,
                  color: Colors.blue[700],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Note',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDateTime(note['timestamp']),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteNote(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              note['text'],
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadItem(Map<String, dynamic> upload, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: upload['type'] == 'image' ? Colors.blue[100] : Colors.orange[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            upload['type'] == 'image' ? Icons.image : Icons.description,
            color: upload['type'] == 'image' ? Colors.blue[700] : Colors.orange[700],
          ),
        ),
        title: Text(
          upload['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${upload['type'].toUpperCase()} • ${_formatDateTime(upload['timestamp'])}',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility, color: Colors.blue),
              onPressed: () {
                // Preview functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Preview coming soon!')),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteUpload(index),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
