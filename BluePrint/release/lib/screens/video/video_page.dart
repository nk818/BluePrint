import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/services/youtube_video_service.dart';

class VideoPage extends StatefulWidget {
  final Map<String, dynamic> classData;

  const VideoPage({super.key, required this.classData});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await YouTubeVideoService.getUserVideos();
      
      if (result['success']) {
        setState(() {
          _videos = List<Map<String, dynamic>>.from(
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
        _error = 'Error loading videos: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _addVideo() async {
    final url = _urlController.text.trim();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a video URL'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_isValidYouTubeUrl(url)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid YouTube URL'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final result = await YouTubeVideoService.createVideo(
        url: url,
        title: title.isNotEmpty ? title : null,
        description: description.isNotEmpty ? description : null,
      );

      Navigator.pop(context); // Close loading dialog

      if (result['success']) {
        _urlController.clear();
        _titleController.clear();
        _descriptionController.clear();
        _loadVideos(); // Refresh the video list
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Video added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add video: ${result['error']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding video: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _isValidUrl(String url) {
    return url.contains('youtube.com') || 
           url.contains('youtu.be') || 
           url.contains('vimeo.com') ||
           url.contains('dailymotion.com') ||
           url.startsWith('http');
  }

  bool _isValidYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  String _extractVideoTitle(String url) {
    if (url.contains('youtube.com') || url.contains('youtu.be')) {
      return 'YouTube Video';
    } else if (url.contains('vimeo.com')) {
      return 'Vimeo Video';
    } else if (url.contains('dailymotion.com')) {
      return 'Dailymotion Video';
    } else {
      return 'External Video';
    }
  }

  String _getVideoThumbnail(Map<String, dynamic> video) {
    // Use thumbnail_url from backend if available
    if (video['thumbnail_url'] != null) {
      return video['thumbnail_url'];
    }
    
    // Fallback to extracting from URL
    final url = video['url'] ?? '';
    if (url.contains('youtube.com') || url.contains('youtu.be')) {
      String? videoId;
      if (url.contains('youtube.com/watch?v=')) {
        videoId = url.split('v=')[1].split('&')[0];
      } else if (url.contains('youtu.be/')) {
        videoId = url.split('youtu.be/')[1].split('?')[0];
      }
      
      if (videoId != null) {
        return 'https://img.youtube.com/vi/$videoId/maxresdefault.jpg';
      }
    }
    
    // Fallback to a default thumbnail
    return 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=400&h=300&fit=crop';
  }

  Future<void> _playVideo(String url) async {
    try {
      // Convert YouTube URL to proper format for better compatibility
      String processedUrl = _processVideoUrl(url);
      final Uri videoUri = Uri.parse(processedUrl);
      
      // Try different launch modes for better compatibility
      bool launched = false;
      
      // First try with external application mode
      if (await canLaunchUrl(videoUri)) {
        launched = await launchUrl(
          videoUri, 
          mode: LaunchMode.externalApplication,
        );
      }
      
      // If that fails, try with platformDefault mode
      if (!launched) {
        launched = await launchUrl(
          videoUri, 
          mode: LaunchMode.platformDefault,
        );
      }
      
      // If still fails, try with externalApplication mode without checking canLaunchUrl
      if (!launched) {
        launched = await launchUrl(
          videoUri, 
          mode: LaunchMode.externalApplication,
        );
      }
      
      if (!launched) {
        // Show a dialog with options
        _showVideoOptionsDialog(url);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Opening video...'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Show a dialog with options if URL launching fails
      _showVideoOptionsDialog(url);
    }
  }

  String _processVideoUrl(String url) {
    // Convert YouTube URLs to better formats for mobile apps
    if (url.contains('youtube.com/watch?v=')) {
      // Extract video ID
      String videoId = url.split('v=')[1].split('&')[0];
      
      // Try different YouTube app URLs
      return 'https://www.youtube.com/watch?v=$videoId';
    } else if (url.contains('youtu.be/')) {
      // Extract video ID from short URL
      String videoId = url.split('youtu.be/')[1].split('?')[0];
      return 'https://www.youtube.com/watch?v=$videoId';
    }
    
    return url;
  }

  void _showVideoOptionsDialog(String url) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Open Video'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose how to open the video:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.open_in_browser),
              title: const Text('Open in Browser'),
              onTap: () {
                Navigator.pop(context);
                _openInBrowser(url);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy URL'),
              onTap: () {
                Navigator.pop(context);
                _copyToClipboard(url);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                _shareVideo(url);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _openInBrowser(String url) async {
    try {
      final Uri videoUri = Uri.parse(url);
      
      // Try to open in browser with different modes
      bool launched = await launchUrl(
        videoUri,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched) {
        launched = await launchUrl(
          videoUri,
          mode: LaunchMode.platformDefault,
        );
      }
      
      if (!launched) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open in browser. Please check your internet connection.'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Opening in browser...'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open in browser: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _copyToClipboard(String url) {
    // Note: You would need to add clipboard package for this to work
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('URL copied: $url'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _shareVideo(String url) {
    // Note: You would need to add share_plus package for this to work
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share: $url'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _testUrlLauncher() async {
    try {
      // Test with a simple URL first
      final Uri testUri = Uri.parse('https://flutter.dev');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Testing URL launcher with Flutter.dev...'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );
      
      bool launched = await launchUrl(
        testUri,
        mode: LaunchMode.externalApplication,
      );
      
      if (launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('URL launcher is working!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('URL launcher failed. Check device settings.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('URL launcher error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading videos...'),
                ],
              ),
            )
          : _error != null
              ? Center(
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
                        'Error loading videos',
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
                        onPressed: _loadVideos,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
            // Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Video Lectures',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add and watch video content from YouTube, Vimeo, and more',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Add Video Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add New Video',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Title field
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'Video title (optional)',
                      prefixIcon: const Icon(Icons.title),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Description field
                  TextField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      hintText: 'Video description (optional)',
                      prefixIcon: const Icon(Icons.description),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  // URL field and Add button
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _urlController,
                          decoration: InputDecoration(
                            hintText: 'Paste YouTube URL here...',
                            prefixIcon: const Icon(Icons.link),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _addVideo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Test URL Launcher Button
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _testUrlLauncher(),
                          icon: const Icon(Icons.bug_report),
                          label: const Text('Test URL Launcher'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[600],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _playVideo('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Test Rick Roll'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[600],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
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
                      'Total',
                      '${_videos.length}',
                      Colors.blue,
                      Icons.video_library,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Watched',
                      '${_videos.where((v) => v['watched'] == true).length}',
                      Colors.green,
                      Icons.play_circle_filled,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'New',
                      '${_videos.where((v) => v['watched'] == false).length}',
                      Colors.orange,
                      Icons.play_circle_outline,
                    ),
                  ),
                ],
              ),
            ),

            // Featured Video Section
            if (_videos.any((v) => v['isFeatured'] == true))
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.blue[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Featured Video',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildVideoCard(_videos.firstWhere((v) => v['isFeatured'] == true)),
                  ],
                ),
              ),

            // All Videos Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Videos',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _videos.isEmpty
                      ? _buildEmptyState()
                      : Column(
                          children: _videos
                              .where((video) => video['isFeatured'] != true)
                              .map((video) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildVideoCard(video),
                              ))
                              .toList(),
                        ),
                ],
              ),
            ),
          ],
        ),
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

  Widget _buildVideoCard(Map<String, dynamic> video) {
    final isFeatured = video['isFeatured'] == true;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isFeatured 
                ? Colors.blue.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: isFeatured ? 2 : 1,
            blurRadius: isFeatured ? 12 : 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: isFeatured 
            ? Border.all(color: Colors.blue.withOpacity(0.3), width: 2)
            : null,
      ),
      child: Column(
        children: [
          // Video Thumbnail
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: Image.network(
                    video['thumbnail'],
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.video_library,
                          size: 50,
                          color: Colors.grey[600],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[300],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              // Play Button Overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Center(
                    child: GestureDetector(
                      onTap: () => _playVideo(video['url']),
                      child: Container(
                        padding: EdgeInsets.all(isFeatured ? 20 : 16),
                        decoration: BoxDecoration(
                          color: isFeatured 
                              ? Colors.blue[700]!.withOpacity(0.9)
                              : Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: isFeatured ? [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ] : null,
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          color: isFeatured ? Colors.white : Colors.blue[700],
                          size: isFeatured ? 40 : 32,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Video Type Badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getVideoType(video['url']),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              // Featured Badge
              if (isFeatured)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[700],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'FEATURED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Duration Badge
              if (video['duration'] != null)
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      video['duration'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              
              // Progress Bar
              if (video['progress'] > 0)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.blue[700],
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: video['progress'] / 100,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue[700],
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          
          // Video Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        video['title'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    if (video['watched'])
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700], size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Watched',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Description
                Text(
                  video['description'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Metadata Row
                Row(
                  children: [
                    if (video['views'] != null) ...[
                      Icon(Icons.visibility, color: Colors.grey[500], size: 14),
                      const SizedBox(width: 4),
                      Text(
                        video['views'],
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (video['duration'] != null) ...[
                      Icon(Icons.access_time, color: Colors.grey[500], size: 14),
                      const SizedBox(width: 4),
                      Text(
                        video['duration'],
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (video['progress'] > 0 && !video['watched'])
                      Text(
                        '${video['progress']}% watched',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // URL
                Row(
                  children: [
                    Icon(Icons.link, color: Colors.grey[400], size: 14),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        video['url'],
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getVideoType(String url) {
    if (url.contains('youtube.com') || url.contains('youtu.be')) {
      return 'YouTube';
    } else if (url.contains('vimeo.com')) {
      return 'Vimeo';
    } else if (url.contains('dailymotion.com')) {
      return 'Dailymotion';
    } else {
      return 'External';
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No videos yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add YouTube, Vimeo, or other video URLs\nto start building your video library',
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
}
