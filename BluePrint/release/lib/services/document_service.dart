import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:app/auth/login_page.dart';

class DocumentService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  /// Upload document details to backend after successful processing
  static Future<Map<String, dynamic>> uploadDocument({
    required String fileId,
    required String filename,
    required String downloadUrl,
    required String bucket,
    required String folder,
    required String learnMethod,
    required Map<String, dynamic> learningResult,
    required List<String> keyPoints,
    int? portfolioId,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/documents/create/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'file_id': fileId,
          'filename': filename,
          'download_url': downloadUrl,
          'bucket': bucket,
          'folder': folder,
          'learn_method': learnMethod,
          'learning_result': learningResult,
          'key_points': keyPoints,
          'portfolio_id': portfolioId,
          'is_processed': true,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Document upload failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Get user's documents
  static Future<Map<String, dynamic>> getUserDocuments({
    String? search,
    int? portfolioId,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      String url = '$baseUrl/documents/user/';
      List<String> queryParams = [];
      
      if (search != null && search.isNotEmpty) {
        queryParams.add('search=${Uri.encodeComponent(search)}');
      }
      if (portfolioId != null) {
        queryParams.add('portfolio=$portfolioId');
      }
      
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to fetch documents'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Update document processing status
  static Future<Map<String, dynamic>> updateDocumentProcessing({
    required int documentId,
    required bool isProcessed,
    required Map<String, dynamic> learningResult,
    required List<String> keyPoints,
    String? processingError,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/documents/$documentId/processing/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'is_processed': isProcessed,
          'learning_result': learningResult,
          'key_points': keyPoints,
          'processing_error': processingError,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to update document'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Get document analytics
  static Future<Map<String, dynamic>> getDocumentAnalytics() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/documents/analytics/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to fetch analytics'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Delete a document
  static Future<Map<String, dynamic>> deleteDocument(int documentId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/documents/$documentId/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 204) {
        return {'success': true};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to delete document'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }
}
