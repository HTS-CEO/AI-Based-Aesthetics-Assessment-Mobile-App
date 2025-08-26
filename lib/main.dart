// ignore_for_file: unused_import, library_private_types_in_public_api, deprecated_member_use, use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Aesthetics Analyzer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A11CB),
          primary: const Color(0xFF6A11CB),
          secondary: const Color(0xFF2575FC),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;

  final List<Widget> _screens = [
    const UploadScreen(),
    const ResultsScreen(),
    const InfoScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.face_retouching_natural, color: Colors.white),
            SizedBox(width: 10),
            Text('AI Aesthetics Analyzer',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: const Color(0xFF6A11CB),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: FadeTransition(
        opacity: _animationController,
        child: ScaleTransition(
          scale: _animationController,
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
                _animationController.reset();
                _animationController.forward();
              });
            },
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF6A11CB),
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.upload),
                label: 'Upload',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.analytics),
                label: 'Results',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.info),
                label: 'Info',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];
  bool _isLoading = false;
  String _result = '';
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _images.add(image);
          if (_images.length > 3) {
            _images.removeAt(0);
          }
        });
      }
    } catch (e) {
      debugPrint('Image picker error: $e');
    }
  }

  Future<void> _analyzeImages() async {
    if (_images.length < 3) {
      _shakeController.forward(from: 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please upload 3 images of your face'),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      final simulatedResponse = {
        "analysis": "Based on your photos, we detected:\n- Mild forehead wrinkles\n- Slight under-eye circles\n- Good skin elasticity overall",
        "treatments": [
          {"name": "Botox Forehead", "cost": "€120-€200"},
          {"name": "Under-eye Fillers", "cost": "€250-€400"},
          {"name": "Skin Hydration Treatment", "cost": "€80-€150"}
        ]
      };

      setState(() {
        _result = jsonEncode(simulatedResponse);
        _isLoading = false;
      });

      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => ResultsScreen(result: _result),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.ease;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(position: animation.drive(tween), child: child);
          },
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Upload 3 photos of your face',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 10),
          const Text(
            'Please include: front view, left profile, right profile',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 30),
          AnimatedBuilder(
            animation: _shakeController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(_shakeController.value * 20 * (1 - _shakeController.value), 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildImagePlaceholder(0),
                    _buildImagePlaceholder(1),
                    _buildImagePlaceholder(2),
                  ],
                ),
              );
            },
          ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt, size: 20),
                label: const Text('Camera', style: TextStyle(fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A11CB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library, size: 20),
                label: const Text('Gallery', style: TextStyle(fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2575FC),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 30),
          _isLoading
              ? Column(
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6A11CB)),
                      strokeWidth: 3,
                    ).animate().scale(delay: 100.ms),
                    const SizedBox(height: 15),
                    const Text('Analyzing your features...',
                        style: TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                )
              : ElevatedButton(
                  onPressed: _analyzeImages,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF6A11CB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 5,
                    shadowColor: const Color(0xFF6A11CB).withOpacity(0.4),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Analyze My Features',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 900.ms).slideY(begin: 0.1, end: 0),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Text(
              'Disclaimer: This is not medical advice. For entertainment purposes only.',
              style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ).animate().fadeIn(duration: 1000.ms).slideY(begin: 0.1, end: 0),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(int index) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            border: Border.all(color: Colors.grey.shade300, width: 2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _images.length > index
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.file(
                    File(_images[index].path),
                    fit: BoxFit.cover,
                  ),
                )
              : Icon(
                  Icons.add_a_photo,
                  color: Colors.grey.shade400,
                  size: 40,
                ),
        ),
        if (_images.length > index)
          Positioned(
            right: -5,
            top: -5,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _images.removeAt(index);
                });
              },
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ResultsScreen extends StatefulWidget {
  final String result;

  const ResultsScreen({super.key, this.result = ''});

  @override
  _ResultsScreenState createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _analysisData;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    if (widget.result.isNotEmpty) {
      _analysisData = jsonDecode(widget.result);
    }
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0, 1, curve: Curves.easeInOut),
      ),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Results',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6A11CB),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: _analysisData == null
          ? const Center(
              child: Text('No analysis results available. Please upload photos first.'),
            )
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.face_retouching_natural, size: 40, color: Colors.white),
                            SizedBox(height: 10),
                            Text('AI Analysis Complete',
                                style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ).animate().scale(delay: 200.ms),
                    const SizedBox(height: 20),
                    const Text(
                      'Analysis Results',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2, end: 0),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _analysisData!['analysis'] ?? 'No analysis available',
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.2, end: 0),
                    const SizedBox(height: 20),
                    const Text(
                      'Suggested Treatments',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.2, end: 0),
                    const SizedBox(height: 10),
                    ..._buildTreatmentList(),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text(
                        'Disclaimer: This is not medical advice. For entertainment purposes only.',
                        style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1, end: 0),
                  ],
                ),
              ),
            ),
    );
  }

  List<Widget> _buildTreatmentList() {
    if (_analysisData == null || _analysisData!['treatments'] == null) {
      return [const Text('No treatment suggestions available.')];
    }

    List<Widget> widgets = [];
    for (var i = 0; i < _analysisData!['treatments'].length; i++) {
      var treatment = _analysisData!['treatments'][i];
      widgets.add(
        Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFF6A11CB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.medical_services,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(treatment['name'] ?? 'Unknown Treatment',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text(
              treatment['cost'] ?? 'Price not available',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A11CB)),
            ),
          ),
        ).animate().fadeIn(delay: (600 + i * 100).ms).slideX(begin: 0.2, end: 0),
      );
    }
    return widgets;
  }
}

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                children: [
                  Icon(Icons.info, size: 40, color: Colors.white),
                  SizedBox(height: 10),
                  Text('How It Works',
                      style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ).animate().scale(delay: 200.ms),
          const SizedBox(height: 20),
          _buildStep(
            icon: Icons.photo_camera,
            title: 'Step 1: Upload Photos',
            description: 'Take or upload 3 photos of your face (front, left profile, right profile)',
            delay: 300,
          ),
          _buildStep(
            icon: Icons.auto_awesome,
            title: 'Step 2: AI Analysis',
            description: 'Our AI analyzes your facial features for a humorous, non-medical assessment',
            delay: 400,
          ),
          _buildStep(
            icon: Icons.medical_services,
            title: 'Step 3: Treatment Suggestions',
            description: 'Get suggestions for aesthetic treatments based on the analysis',
            delay: 500,
          ),
          _buildStep(
            icon: Icons.euro_symbol,
            title: 'Step 4: Cost Estimates',
            description: 'See estimated costs for the suggested treatments',
            delay: 600,
          ),
          const SizedBox(height: 20),
          const Text(
            'About This App',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ).animate().fadeIn(delay: 700.ms).slideX(begin: 0.2, end: 0),
          const SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'This app uses AI technology to provide entertainment-based facial analysis. '
                'It is not a medical tool and should not be used for diagnostic purposes. '
                'All results are for entertainment only and should not be considered medical advice.',
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
            ),
          ).animate().fadeIn(delay: 800.ms).slideX(begin: 0.2, end: 0),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Text(
              'Disclaimer: This is not medical advice. For entertainment purposes only.',
              style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.1, end: 0),
        ],
      ),
    );
  }

  Widget _buildStep({required IconData icon, required String title, required String description, required int delay}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF6A11CB),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(description, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(delay: (delay).ms).slideX(begin: 0.2, end: 0),
    );
  }
}