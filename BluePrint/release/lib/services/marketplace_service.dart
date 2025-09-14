import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:app/auth/login_page.dart';

class MarketplaceService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  /// Get all public portfolios for marketplace
  static Future<Map<String, dynamic>> getMarketplacePortfolios({
    String? search,
    String? professor,
    String? semester,
    int? year,
  }) async {
    try {
      // Use the public endpoint that doesn't require authentication
      String url = '$baseUrl/portfolios/public/';
      List<String> queryParams = [];
      
      if (search != null && search.isNotEmpty) {
        queryParams.add('search=${Uri.encodeComponent(search)}');
      }
      if (professor != null && professor.isNotEmpty) {
        queryParams.add('professor=${Uri.encodeComponent(professor)}');
      }
      if (semester != null && semester.isNotEmpty) {
        queryParams.add('semester=${Uri.encodeComponent(semester)}');
      }
      if (year != null) {
        queryParams.add('year=$year');
      }
      
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to fetch portfolios'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Get marketplace listings
  static Future<Map<String, dynamic>> getMarketplaceListings({
    String? search,
    String? category,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      String url = '$baseUrl/marketplace/';
      List<String> queryParams = [];
      
      if (search != null && search.isNotEmpty) {
        queryParams.add('search=${Uri.encodeComponent(search)}');
      }
      if (category != null && category.isNotEmpty) {
        queryParams.add('category=${Uri.encodeComponent(category)}');
      }
      if (minPrice != null) {
        queryParams.add('min_price=$minPrice');
      }
      if (maxPrice != null) {
        queryParams.add('max_price=$maxPrice');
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
        return {'success': false, 'error': error['error'] ?? 'Failed to fetch marketplace listings'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Purchase a portfolio
  static Future<Map<String, dynamic>> purchasePortfolio(int portfolioId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/marketplace/purchase/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'portfolio_id': portfolioId,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to purchase portfolio'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Get user's purchased portfolios
  static Future<Map<String, dynamic>> getPurchasedPortfolios() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/marketplace/purchased/'),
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
        return {'success': false, 'error': error['error'] ?? 'Failed to fetch purchased portfolios'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Update a portfolio
  static Future<Map<String, dynamic>> updatePortfolio({
    required int portfolioId,
    required String professor,
    required String course,
    required String semester,
    required int year,
    required double price,
    required bool isPublic,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'error': 'No authentication token found'};
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/portfolios/$portfolioId/update/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'professor': professor,
          'course': course,
          'semester': semester,
          'year': year,
          'price': price,
          'is_public': isPublic,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['error'] ?? 'Failed to update portfolio'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }
}
