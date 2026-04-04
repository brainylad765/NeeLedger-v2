import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'project_details_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final _supabase = Supabase.instance.client;
  bool _showAllProjects = false;
  bool _isLoading = true;
  List<Map<String, dynamic>> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final response = await _supabase
          .from('projects')
          .select()
          .order('created_at', ascending: false)
          .limit(10);

      setState(() {
        _projects = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate visible indices based on actual projects length
    List<int> visibleIndices = [];
    if (_projects.isNotEmpty) {
      final maxIndex = _projects.length - 1;
      visibleIndices = _showAllProjects
          ? List.generate(_projects.length, (i) => i)
          : List.generate(_projects.length > 4 ? 4 : _projects.length, (i) => i);
    }
    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1), // Blue background
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              // Header Section with Company Info
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),

                        // Company Logo
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 51),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Company Title
                        const Text(
                          'NeeLedger',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Company Description
                        const Text(
                          'Building Trust in Climate Action',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Leading the way in carbon credit verification and trading',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Empowering organizations to make a real environmental impact',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                  // Profile Button in top right corner
                  Positioned(
                    top: 20,
                    right: 20,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 51),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Color(0xFF0D47A1),
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Projects Summary Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                decoration: const BoxDecoration(
                  color: Color(0xFF0F1416),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ongoing Projects',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Project List
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      )
                    else if (_projects.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Column(
                            children: [
                              Icon(Icons.folder_open, color: Colors.white54, size: 48),
                              SizedBox(height: 16),
                              Text(
                                'No projects yet',
                                style: TextStyle(color: Colors.white70, fontSize: 18),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Create your first project from the Projects tab',
                                style: TextStyle(color: Colors.white54, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      ...visibleIndices
                          .where((i) => i < _projects.length)
                          .map((i) => _buildProjectItem(_projects[i]))
                          .toList(),
                      if (!_showAllProjects && _projects.length > 4) _buildShowMoreButton(),
                    ],

                    const SizedBox(height: 32),

                    // Total Statistics
                    const Text(
                      'Platform Totals',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        _buildTotalCard(
                          'Carbon Converted',
                          '3.2M tonnes',
                          Icons.eco,
                          const Color(0xFF4CAF50),
                        ),
                        const SizedBox(width: 16),
                        _buildTotalCard(
                          'Credits Generated',
                          '2.8M',
                          Icons.monetization_on,
                          const Color(0xFFFF9800),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        _buildTotalCard(
                          'Credits Sold',
                          '2.1M',
                          Icons.trending_up,
                          const Color(0xFF2196F3),
                        ),
                        const SizedBox(width: 16),
                        _buildTotalCard(
                          'Revenue Generated',
                          '\$15.2M',
                          Icons.account_balance,
                          const Color(0xFF9C27B0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    // Contact Us Section
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Contact Us',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Have questions about our platform or carbon credit projects?',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.email, color: const Color(0xFF0D47A1)),
                              const SizedBox(width: 8),
                              const Text(
                                'contact@NeeLedger.com',
                                style: TextStyle(
                                  color: Color(0xFF0D47A1),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectItem(Map<String, dynamic> project) {
    final status = project['status']?.toString() ?? 'pending';
    final name = project['name']?.toString() ?? 'Untitled Project';
    final location = project['location'] ?? project['state_name'] ?? '';
    
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProjectDetailsScreen(project: project),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location.isNotEmpty ? location : 'No location specified',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: status.toLowerCase() == 'active'
                    ? const Color(0xFF4CAF50).withOpacity(0.2)
                    : status.toLowerCase() == 'planning'
                    ? const Color(0xFFFF9800).withOpacity(0.2)
                    : status.toLowerCase() == 'pending'
                    ? const Color(0xFFFF9800).withOpacity(0.2)
                    : const Color(0xFF2196F3).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: status.toLowerCase() == 'active'
                      ? const Color(0xFF4CAF50)
                      : status.toLowerCase() == 'planning'
                      ? const Color(0xFFFF9800)
                      : status.toLowerCase() == 'pending'
                      ? const Color(0xFFFF9800)
                      : const Color(0xFF2196F3),
                ),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: status.toLowerCase() == 'active'
                      ? const Color(0xFF4CAF50)
                      : status.toLowerCase() == 'planning'
                      ? const Color(0xFFFF9800)
                      : status.toLowerCase() == 'pending'
                      ? const Color(0xFFFF9800)
                      : const Color(0xFF2196F3),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 77)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowMoreButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showAllProjects = true;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0D47A1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Show More',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.expand_more, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}
