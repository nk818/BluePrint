import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:app/screens/documents/document_detail_page.dart';
import 'dart:io';
import 'package:http/http.dart' as http;

class DocumentsPage extends StatefulWidget {
  final Map<String, dynamic> classData;

  const DocumentsPage({super.key, required this.classData});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final List<Map<String, dynamic>> _documents = [];
  bool _isUploading = false;
  
  static const String _uploadUrl = 'https://us-central1-hack2025-165a9.cloudfunctions.net/file_processor';

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        await _uploadFile(image.path, image.name, 'image', 'Image');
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
        await _uploadFile(image.path, image.name, 'image', 'Photo');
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
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'ppt', 'pptx', 'xls', 'xlsx'],
      );

      if (result != null) {
        final file = result.files.single;
        await _uploadFile(file.path!, file.name, 'file', _getFileCategory(file.extension ?? ''));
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

    Future<void> _uploadFile(String filePath, String fileName, String type, String category) async {
    print('�� [UPLOAD] Starting file upload process...');
    print('�� [UPLOAD] File Path: $filePath');
    print('�� [UPLOAD] File Name: $fileName');
    print('📂 [UPLOAD] File Type: $type');
    print('🏷️ [UPLOAD] Category: $category');
    
    setState(() {
      _isUploading = true;
    });

    try {
      print('📖 [UPLOAD] Reading file bytes...');
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      print('✅ [UPLOAD] File read successfully. Size: ${bytes.length} bytes');
      
      // Create multipart request
      print('🌐 [UPLOAD] Creating multipart request...');
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));
      print('�� [UPLOAD] Upload URL: $_uploadUrl');
      
      // Add file
      print('📎 [UPLOAD] Adding file to request...');
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );
      
      // Add required parameters
      request.fields['learn_method'] = 'summary'; // Default to summary, can be changed
      print('⚙️ [UPLOAD] Added parameters: learn_method=summary');
      
      // Send request
      print('📤 [UPLOAD] Sending request to server...');
      final response = await request.send();
      print('📊 [UPLOAD] Response status code: ${response.statusCode}');
      print('📋 [UPLOAD] Response headers: ${response.headers}');
      
      if (response.statusCode == 200) {
        print('✅ [UPLOAD] Upload successful! Processing response...');
        // Get server response
        final serverResponse = await response.stream.bytesToString();
        print('📝 [UPLOAD] Server response: $serverResponse');
        
        // Add to local documents list
        print('💾 [UPLOAD] Adding document to local list...');
        setState(() {
          _documents.add({
            'type': type,
            'path': filePath,
            'name': fileName,
            'timestamp': DateTime.now(),
            'category': category,
            'uploaded': true,
            'serverResponse': serverResponse,
          });
        });
        print('✅ [UPLOAD] Document added to local list successfully');
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        print('🎉 [UPLOAD] Upload process completed successfully!');
      } else {
        print('❌ [UPLOAD] Upload failed with status: ${response.statusCode}');
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('�� [UPLOAD] Error occurred during upload: $e');
      print('🔍 [UPLOAD] Error type: ${e.runtimeType}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      print('🏁 [UPLOAD] Upload process finished. Setting _isUploading to false');
      setState(() {
        _isUploading = false;
      });
    }
  }

  String _getFileCategory(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'PDF Document';
      case 'doc':
      case 'docx':
        return 'Word Document';
      case 'ppt':
      case 'pptx':
        return 'Presentation';
      case 'xls':
      case 'xlsx':
        return 'Spreadsheet';
      case 'txt':
        return 'Text File';
      default:
        return 'Document';
    }
  }

  void _deleteDocument(int index) {
    setState(() {
      _documents.removeAt(index);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Document deleted'),
        backgroundColor: Colors.orange,
      ),
    );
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
                Text(
                  'Documents',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload and organize your class documents, PDFs, and files',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Upload Actions
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (_isUploading) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Uploading file...',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildUploadButton(
                      icon: Icons.upload_file,
                      label: 'Upload File',
                      color: Colors.blue[700]!,
                      onTap: _isUploading ? null : _pickFile,
                    ),
                    _buildUploadButton(
                      icon: Icons.camera_alt,
                      label: 'Take Photo',
                      color: Colors.green[700]!,
                      onTap: _isUploading ? null : _takePicture,
                    ),
                    _buildUploadButton(
                      icon: Icons.image,
                      label: 'From Gallery',
                      color: Colors.purple[700]!,
                      onTap: _isUploading ? null : _pickImage,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Documents List
          Expanded(
            child: _documents.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _documents.length,
                    itemBuilder: (context, index) {
                      final document = _documents[index];
                      return _buildDocumentItem(document, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    final isDisabled = onTap == null;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDisabled ? Colors.grey[400] : color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isDisabled ? null : [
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
            Icon(
              icon, 
              color: isDisabled ? Colors.grey[600] : Colors.white, 
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isDisabled ? Colors.grey[600] : Colors.white,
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No documents yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload PDFs, images, and other files\nto organize your class materials',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(Map<String, dynamic> document, int index) {
    return GestureDetector(
      onTap: () => _navigateToDocumentDetail(document, index),
      child: Container(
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
              color: _getDocumentColor(document['type']).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getDocumentIcon(document['type']),
              color: _getDocumentColor(document['type']),
              size: 24,
            ),
          ),
          title: Text(
            document['name'] ?? 'Document',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  document['category'],
                  style: TextStyle(
                    color: _getDocumentColor(document['type']),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (document['uploaded'] == true) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_done,
                          size: 12,
                          color: Colors.green[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Uploaded',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            Text(
              _formatDateTime(document['timestamp']),
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => _navigateToDocumentDetail(document, index),
              ),
              IconButton(
                icon: const Icon(Icons.download, color: Colors.green),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Download coming soon!')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteDocument(index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDocumentDetail(Map<String, dynamic> document, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentDetailPage(
          document: document,
          onDelete: () {
            Navigator.pop(context);
            _deleteDocument(index);
          },
        ),
      ),
    );
  }

  IconData _getDocumentIcon(String type) {
    if (type == 'image') {
      return Icons.image;
    } else {
      return Icons.description;
    }
  }

  Color _getDocumentColor(String type) {
    if (type == 'image') {
      return Colors.blue[700]!;
    } else {
      return Colors.orange[700]!;
    }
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
