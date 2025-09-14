import 'package:flutter/material.dart';
import 'package:app/services/document_service.dart';

class DocumentUploadPage extends StatefulWidget {
  final int? portfolioId;
  final String? portfolioName;

  const DocumentUploadPage({
    super.key,
    this.portfolioId,
    this.portfolioName,
  });

  @override
  State<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final _filenameController = TextEditingController();
  final _fileIdController = TextEditingController();
  final _downloadUrlController = TextEditingController();
  final _bucketController = TextEditingController();
  final _folderController = TextEditingController();
  
  String _selectedLearnMethod = 'summary';
  bool _isUploading = false;
  String? _error;
  Map<String, dynamic>? _uploadResult;
  String? _debugInfo;

  final List<String> _learnMethods = ['summary', 'extract', 'analyze'];

  @override
  void initState() {
    super.initState();
    // Pre-fill with sample data for testing
    _filenameController.text = 'sample_document.docx';
    _fileIdController.text = 'sample_file_id_123';
    _downloadUrlController.text = 'https://example.com/sample_document.docx';
    _bucketController.text = 'test-bucket';
    _folderController.text = 'uploads';
  }

  @override
  void dispose() {
    _filenameController.dispose();
    _fileIdController.dispose();
    _downloadUrlController.dispose();
    _bucketController.dispose();
    _folderController.dispose();
    super.dispose();
  }

  Future<void> _uploadDocument() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isUploading = true;
        _error = null;
        _uploadResult = null;
      });

      try {
        // Simulate document processing
        await Future.delayed(const Duration(seconds: 2));

        // Create mock learning result based on the terminal output format
        final learningResult = {
          'success': true,
          'summary_data': {
            'created_at': DateTime.now().toIso8601String(),
            'key_points': [
              'Document contains important academic information',
              'Key concepts and theories are well explained',
              'Practical examples and applications are provided',
            ],
            'original_text': 'Sample document content for processing...',
          }
        };

        final keyPoints = [
          'Document contains important academic information',
          'Key concepts and theories are well explained',
          'Practical examples and applications are provided',
        ];

        // Upload to backend
        print('📤 Uploading document to backend...');
        print('File ID: ${_fileIdController.text.trim()}');
        print('Filename: ${_filenameController.text.trim()}');
        print('Download URL: ${_downloadUrlController.text.trim()}');
        print('Bucket: ${_bucketController.text.trim()}');
        print('Folder: ${_folderController.text.trim()}');
        print('Learn Method: $_selectedLearnMethod');
        print('Portfolio ID: ${widget.portfolioId}');
        print('Learning Result: $learningResult');
        print('Key Points: $keyPoints');
        
        final result = await DocumentService.uploadDocument(
          fileId: _fileIdController.text.trim(),
          filename: _filenameController.text.trim(),
          downloadUrl: _downloadUrlController.text.trim(),
          bucket: _bucketController.text.trim(),
          folder: _folderController.text.trim(),
          learnMethod: _selectedLearnMethod,
          learningResult: learningResult,
          keyPoints: keyPoints,
          portfolioId: widget.portfolioId,
        );
        
        print('📥 Backend Response:');
        print('Success: ${result['success']}');
        print('Data: ${result['data']}');
        print('Error: ${result['error']}');
        
        // Store debug info for UI display
        _debugInfo = 'Success: ${result['success']}\nData: ${result['data']}\nError: ${result['error']}';

        if (result['success']) {
          setState(() {
            _uploadResult = result['data'];
            _isUploading = false;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Document uploaded and submitted to backend successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          setState(() {
            _error = result['error'];
            _isUploading = false;
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Upload failed: ${e.toString()}';
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Document'),
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Portfolio Info
              if (widget.portfolioName != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF6366F1).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.school_rounded,
                        color: Color(0xFF6366F1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Uploading to Portfolio:',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              widget.portfolioName!,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6366F1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 24),

              // File Information Section
              Text(
                'File Information',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6366F1),
                ),
              ),
              const SizedBox(height: 16),

              // Filename
              TextFormField(
                controller: _filenameController,
                decoration: const InputDecoration(
                  labelText: 'Filename *',
                  prefixIcon: Icon(Icons.description_outlined),
                  hintText: 'document.docx',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter filename';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // File ID
              TextFormField(
                controller: _fileIdController,
                decoration: const InputDecoration(
                  labelText: 'File ID *',
                  prefixIcon: Icon(Icons.fingerprint),
                  hintText: 'unique_file_id',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter file ID';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Download URL
              TextFormField(
                controller: _downloadUrlController,
                decoration: const InputDecoration(
                  labelText: 'Download URL *',
                  prefixIcon: Icon(Icons.link),
                  hintText: 'https://example.com/file.pdf',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter download URL';
                  }
                  final uri = Uri.tryParse(value);
                  if (uri == null || !uri.hasAbsolutePath) {
                    return 'Please enter a valid URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Bucket and Folder Row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bucketController,
                      decoration: const InputDecoration(
                        labelText: 'Bucket *',
                        prefixIcon: Icon(Icons.storage),
                        hintText: 'my-bucket',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _folderController,
                      decoration: const InputDecoration(
                        labelText: 'Folder *',
                        prefixIcon: Icon(Icons.folder_outlined),
                        hintText: 'uploads',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Processing Configuration
              Text(
                'Processing Configuration',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6366F1),
                ),
              ),
              const SizedBox(height: 16),

              // Learn Method
              DropdownButtonFormField<String>(
                value: _selectedLearnMethod,
                decoration: const InputDecoration(
                  labelText: 'Learning Method *',
                  prefixIcon: Icon(Icons.psychology_outlined),
                ),
                items: _learnMethods.map((String method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(method.toUpperCase()),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedLearnMethod = newValue;
                    });
                  }
                },
              ),
              const SizedBox(height: 32),

              // Error Display
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),

              if (_error != null) const SizedBox(height: 16),

              // Success Display
              if (_uploadResult != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle_outline, color: Colors.green),
                          SizedBox(width: 12),
                          Text(
                            'Document uploaded successfully!',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Document ID: ${_uploadResult!['id']}'),
                      Text('Status: ${_uploadResult!['is_processed'] ? 'Processed' : 'Pending'}'),
                    ],
                  ),
                ),

              if (_uploadResult != null) const SizedBox(height: 16),

              // Debug Info Section (only show if there's debug info)
              if (_debugInfo != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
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

              // Upload Button
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _uploadDocument,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isUploading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Uploading...',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Upload Document',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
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
