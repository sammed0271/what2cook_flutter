import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:what2cook/src/data/demorecommendationresult.dart';
import 'package:what2cook/src/models/recommendations_result.dart';
import 'package:what2cook/src/services/recommendetion_api_service.dart';
import 'package:what2cook/src/ui/recipe_detial_page.dart';

import '../models/detection_result.dart';
import '../services/detection_api_service.dart';
import '../services/auth_provider.dart';
import '../ui/widgets/input_panel.dart';
import '../ui/widgets/result_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _picker = ImagePicker();
  final DetectionApiService _apiService = DetectionApiService();
  final RecommendetionApiService _recommendationApiService =
      RecommendetionApiService();

  File? _selectedImage;
  DetectionResult? _result;
  bool _isUploading = false;

  bool _showRecommendations = false;
  RecommendationsResult? _recommendationsResult;
  bool _isfetching = false;

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );

      if (picked == null) {
        return;
      }

      setState(() {
        _selectedImage = File(picked.path);
        // _result = null;
      });
    } catch (_) {
      _showSnackBar('Unable to access image source. Please try again.');
    }
  }

  Future<void> _clearSelection() async {
    final localImage = _selectedImage;

    if (localImage != null && await localImage.exists()) {
      try {
        await localImage.delete();
      } catch (_) {
        // No-op: deleting temporary files may fail on some platforms.
      }
    }

    setState(() {
      _selectedImage = null;
      // _result = null;
    });
  }

  Future<void> _detect() async {
    if (_selectedImage == null) {
      _showSnackBar('Please upload or capture an image first.');
      return;
    }

    setState(() => _isUploading = true);

    try {
      final response = await _apiService.detectFromImage(_selectedImage!);
      if (!mounted) {
        return;
      }

      setState(() {
        _result = response;
      });
    } on DetectionApiException catch (error) {
      _showSnackBar(error.message);
    } catch (_) {
      _showSnackBar('Something went wrong while detecting objects.');
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _recommend() async {
    if (_selectedImage == null) {
      // use _result.rawData to call recommendation API instead of image
      _showSnackBar('Please upload or capture an image first and detect .');
      return;
    }

    setState(() => _isfetching = true);

    try {
      final response = await _recommendationApiService.getRecommendations(
        _selectedImage!,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _recommendationsResult = response;
      });
    } on DetectionApiException catch (error) {
      _showSnackBar(error.message);
    } catch (_) {
      _showSnackBar('Something went wrong while getting recommendatins.');
    } finally {
      if (mounted) {
        setState(() => _isfetching = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = Colors.blue.shade800;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFFF7F5F0),
        scrolledUnderElevation: 0,
        title: Text(
          'What2Cook',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E2E2E),
          ),
        ),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) => PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'logout') {
                  await authProvider.logout();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Logged out successfully')),
                    );
                  }
                } else if (value == 'profile') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('User: ${authProvider.user?.username}'),
                    ),
                  );
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'profile',
                  child: Row(
                    children: [
                      const Icon(Icons.person),
                      const SizedBox(width: 8),
                      Text(authProvider.user?.username ?? 'User'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout),
                      SizedBox(width: 8),
                      Text('Logout'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InputPanel(
                selectedImage: _selectedImage,
                primaryColor: primary,
                isUploading: _isUploading,
                onCameraTap: () => _pickImage(ImageSource.camera),
                onGalleryTap: () => _pickImage(ImageSource.gallery),
                onClearTap: _clearSelection,
                onDetectTap: _detect,
              ),
              const SizedBox(height: 20),

              ResultSection(result: _result),
              const SizedBox(height: 12),

              // Get Recommendations Button
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _recommend();
                    _showRecommendations = true;
                    //  call recommendation API Here and set the result to _recommendationsResult
                    // This is just a placeholder. Replace it with the actual API call result.
                    _recommendationsResult = DemoRecommendations.demo;
                  });
                },
                icon: const Icon(Icons.auto_awesome),
                label: _isfetching
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Get Recommendations"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange, // Matches your theme
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 50),
                ),
              ),

              const SizedBox(height: 24),

              if (_showRecommendations) _buildRecipeList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeList() {
    if (_recommendationsResult == null) {
      return const Text("No results");
    }

    final recipes = _recommendationsResult!.recipes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Suggested for You",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recipes.length,
          itemBuilder: (context, index) {
            final recipe = recipes[index];

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: const Icon(
                  Icons.restaurant_menu,
                  color: Colors.orange,
                ),
                title: Text(recipe.name),
                subtitle: Text(
                  "Prep ${recipe.prepTime} min • ${recipe.cuisine} • ${recipe.diet}",
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailPage(recipe: recipe),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
