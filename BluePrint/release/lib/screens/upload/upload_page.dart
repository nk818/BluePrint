import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app/services/document_service.dart';

class UploadPage extends StatefulWidget {
  final Map<String, dynamic> classData;

  const UploadPage({super.key, required this.classData});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;
  List<String> _keyPoints = [];
  bool _showKeyPoints = false;
  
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
      _showErrorSnackBar('Error picking image: $e');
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
      _showErrorSnackBar('Error taking picture: $e');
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
      _showErrorSnackBar('Error picking file: $e');
    }
  }

  Future<void> _uploadFile(String filePath, String fileName, String type, String category) async {
    print('🚀 [UPLOAD] Starting file upload process...');
    print('📁 [UPLOAD] File Path: $filePath');
    print('📄 [UPLOAD] File Name: $fileName');
    print('📂 [UPLOAD] File Type: $type');
    print('🏷️ [UPLOAD] Category: $category');
    
    setState(() {
      _isUploading = true;
      _showKeyPoints = false; // Clear previous key points
      _keyPoints.clear();
    });

    try {
      print('📖 [UPLOAD] Reading file bytes...');
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      print('✅ [UPLOAD] File read successfully. Size: ${bytes.length} bytes');
      
      // Create multipart request
      print('🌐 [UPLOAD] Creating multipart request...');
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));
      print('🔗 [UPLOAD] Upload URL: $_uploadUrl');
      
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
        print('📝 [UPLOAD] Server response length: ${serverResponse.length} characters');
        print('📝 [UPLOAD] Full server response:');
        print('=' * 80);
        print(serverResponse);
        print('=' * 80);
        
        // Parse the response to extract useful information
        try {
          final responseData = await _parseServerResponse(serverResponse);
          print('📊 [UPLOAD] Parsed response data: $responseData');
          
          // Show detailed success message
          final filename = responseData['filename'] ?? fileName;
          final fileId = responseData['fileId'] ?? 'N/A';
          final learnMethod = responseData['learnMethod'] ?? 'summary';
          
          _showSuccessSnackBar('File: $filename\nFile ID: $fileId\nMethod: $learnMethod');
          
          // Show additional details in console
          print('📋 [UPLOAD] Upload Details:');
          print('   📄 Filename: $filename');
          print('   🆔 File ID: $fileId');
          print('   📁 Bucket: ${responseData['bucket'] ?? 'N/A'}');
          print('   📂 Folder: ${responseData['folder'] ?? 'N/A'}');
          print('   🔗 Download URL: ${responseData['downloadURL'] ?? 'N/A'}');
          print('   🎯 Learn Method: $learnMethod');
          
          // Check if learning result is available and extract key points
          final learningResult = responseData['learningResult'];
          if (learningResult != null) {
            print('🧠 [UPLOAD] Learning Result:');
            print('   ✅ Success: ${learningResult['success'] ?? 'N/A'}');
            if (learningResult['summary_data'] != null) {
              final summaryData = learningResult['summary_data'];
              print('   📝 Key Points: ${summaryData['key_points']?.length ?? 0} points');
              print('   📅 Created: ${summaryData['created_at'] ?? 'N/A'}');
              
              // Extract key points for display
              if (summaryData['key_points'] != null) {
                setState(() {
                  _keyPoints = List<String>.from(summaryData['key_points']);
                  _showKeyPoints = true;
                });
                print('📋 [UPLOAD] Extracted ${_keyPoints.length} key points for display');
              }
            }
          }
          
          // Submit to backend
          await _submitToBackend(responseData);
        } catch (e) {
          print('⚠️ [UPLOAD] Could not parse response: $e');
          _showSuccessSnackBar('File uploaded successfully!');
        }
        
        print('✅ [UPLOAD] Document uploaded successfully');
        print('🎉 [UPLOAD] Upload process completed successfully!');
      } else {
        print('❌ [UPLOAD] Upload failed with status: ${response.statusCode}');
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 [UPLOAD] Error occurred during upload: $e');
      print('🔍 [UPLOAD] Error type: ${e.runtimeType}');
      _showErrorSnackBar('Upload failed: $e');
    } finally {
      print('🏁 [UPLOAD] Upload process finished. Setting _isUploading to false');
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _parseServerResponse(String response) async {
    try {
      final Map<String, dynamic> jsonResponse = json.decode(response);
      print('🔍 [UPLOAD] Parsing JSON response...');
      
      // Extract useful information from the response
      final data = jsonResponse['data'];
      if (data != null) {
        return {
          'fileId': data['fileId'],
          'filename': data['filename'],
          'downloadURL': data['downloadURL'],
          'bucket': data['bucket'],
          'folder': data['folder'],
          'learnMethod': data['learnMethod'],
          'learningResult': data['learningResult'],
        };
      }
      return jsonResponse;
    } catch (e) {
      print('❌ [UPLOAD] Error parsing JSON: $e');
      throw Exception('Failed to parse server response: $e');
    }
  }

  Future<void> _submitToBackend(Map<String, dynamic> responseData) async {
    try {
      print('📤 [BACKEND] Submitting document to backend...');
      
      // Extract data from response
      final fileId = responseData['fileId'] ?? '';
      final filename = responseData['filename'] ?? '';
      final downloadUrl = responseData['downloadURL'] ?? '';
      final bucket = responseData['bucket'] ?? '';
      final folder = responseData['folder'] ?? '';
      final learnMethod = responseData['learnMethod'] ?? 'summary';
      final learningResult = responseData['learningResult'] ?? {};
      
      // Extract key points from learning result
      final keyPoints = <String>[];
      if (learningResult['summary_data'] != null && 
          learningResult['summary_data']['key_points'] != null) {
        keyPoints.addAll(List<String>.from(learningResult['summary_data']['key_points']));
      }
      
      print('📋 [BACKEND] Backend submission data:');
      print('   🆔 File ID: $fileId');
      print('   📄 Filename: $filename');
      print('   🔗 Download URL: $downloadUrl');
      print('   📁 Bucket: $bucket');
      print('   📂 Folder: $folder');
      print('   🎯 Learn Method: $learnMethod');
      print('   📝 Key Points: ${keyPoints.length} points');
      print('   🧠 Learning Result: $learningResult');
      
      // Submit to backend using DocumentService
      final result = await DocumentService.uploadDocument(
        fileId: fileId,
        filename: filename,
        downloadUrl: downloadUrl,
        bucket: bucket,
        folder: folder,
        learnMethod: learnMethod,
        learningResult: learningResult,
        keyPoints: keyPoints,
        portfolioId: widget.classData['id'], // Use class ID as portfolio ID
      );
      
      print('📥 [BACKEND] Backend response:');
      print('   ✅ Success: ${result['success']}');
      print('   📊 Data: ${result['data']}');
      print('   ❌ Error: ${result['error']}');
      
      if (result['success']) {
        print('✅ [BACKEND] Document successfully submitted to backend!');
        _showSuccessSnackBar('File uploaded and saved to backend successfully!');
      } else {
        print('❌ [BACKEND] Backend submission failed: ${result['error']}');
        _showErrorSnackBar('Upload successful but backend save failed: ${result['error']}');
      }
    } catch (e) {
      print('💥 [BACKEND] Error submitting to backend: $e');
      _showErrorSnackBar('Upload successful but backend save failed: $e');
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

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  'Upload Successful!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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
                  'Upload Files',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload images, PDFs, and documents to your class',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Key Points Section (if available)
          if (_showKeyPoints && _keyPoints.isNotEmpty) ...[
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: Colors.amber[700],
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Key Points Extracted (${_keyPoints.length})',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 200, // Fixed height for scrollable area
                    child: SingleChildScrollView(
                      child: Column(
                        children: _keyPoints.asMap().entries.map((entry) {
                          final index = entry.key;
                          final point = entry.value;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber[200]!),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.amber[700],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    point,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[800],
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Upload Actions
          Expanded(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  if (_isUploading) ...[
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(
                            width: 60,
                            height: 60,
                            child: CircularProgressIndicator(
                              strokeWidth: 4,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Uploading file...',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please wait while we process your file',
                            style: TextStyle(
                              color: Colors.blue[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ] else ...[
                    // Upload Options
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildUploadOption(
                          icon: Icons.upload_file_rounded,
                          label: 'Upload File',
                          color: Colors.blue[700]!,
                          onTap: _pickFile,
                        ),
                        _buildUploadOption(
                          icon: Icons.camera_alt_rounded,
                          label: 'Take Photo',
                          color: Colors.green[700]!,
                          onTap: _takePicture,
                        ),
                        _buildUploadOption(
                          icon: Icons.image_rounded,
                          label: 'From Gallery',
                          color: Colors.purple[700]!,
                          onTap: _pickImage,
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    
                    // Instructions
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 32,
                            color: Colors.blue[600],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Supported File Types',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Images: JPG, PNG\nDocuments: PDF, DOC, DOCX\nPresentations: PPT, PPTX\nSpreadsheets: XLS, XLSX\nText: TXT',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 120,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
