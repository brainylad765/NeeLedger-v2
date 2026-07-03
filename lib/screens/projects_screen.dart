import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'project_details_screen.dart';
import '../widgets/new_project_form.dart';

// The main function sets up the root application widget.
void main() {
  runApp(const ProjectsApp());
}

// Root Widget for the application
class ProjectsApp extends StatelessWidget {
  const ProjectsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenTech Projects',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF2196F3),
        hintColor: const Color(0xFF4CAF50),
        fontFamily: 'Inter',
        // Use a dark background theme globally
        scaffoldBackgroundColor: const Color(0xFF0F1416),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0F1416), elevation: 0),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: const ProjectsScreen(),
    );
  }
}

// Main Projects Listing Screen
class ProjectsScreen extends StatefulWidget {
  static const routeName = '/projects';

  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _projects = [];
  bool _isLoading = true;
  String? _error;
  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'Active',
    'Planning',
    'Completed',
    'Requested',
    'pending',
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  // Load projects from Supabase
  Future<void> _loadProjects() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _supabase
          .from('projects')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _projects = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Show create project form
  void _showCreateProjectForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const NewProjectForm(),
      ),
    ).then((result) {
      if (result == true) {
        _loadProjects(); // Refresh list after creating project
      }
    });
  }

  // Determine status color based on project status
  Color _getStatusColor(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'active':
        return const Color(0xFF4CAF50); // Green
      case 'planning':
        return const Color(0xFFFF9800); // Orange
      case 'completed':
        return const Color(0xFF2196F3); // Blue
      case 'requested':
        return const Color(0xFFFF5252); // Red
      default:
        return Colors.grey;
    }
  }

  // Compute filtered list based on the selected status filter
  List<Map<String, dynamic>> get _filteredProjects {
    if (_selectedFilter == 'All') return _projects;
    return _projects.where((p) {
      final s = (p['status'] ?? '').toString().toLowerCase();
      return s == _selectedFilter.toLowerCase();
    }).toList();
  }

  // Summary calculations
  int get _totalProjects => _projects.length;
  int get _activeProjects =>
      _projects.where((p) => (p['status'] ?? '').toString().toLowerCase() == 'active').length;
  int get _totalCredits => 0; // Will be calculated from actual data when available
  int get _portfolioValue => 0; // Will be calculated from actual data when available

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1416),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateProjectForm,
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // Header
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D47A1),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0D47A1).withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.business_center,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Projects',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white70),
                    onPressed: _loadProjects,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filters
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final f = _filters[i];
                    final selected = f == _selectedFilter;
                    return ActionChip(
                      label: Text(
                        f,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.grey[400],
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      onPressed: () => setState(() => _selectedFilter = f),
                      backgroundColor: selected
                          ? const Color(0xFF0D47A1)
                          : const Color(0xFF1E1E1E),
                      side: BorderSide(
                        color: selected
                            ? const Color(0xFF2196F3)
                            : Colors.grey.withOpacity(0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Portfolio Summary (Now takes 50% of remaining vertical space)
              Flexible(
                flex:
                    1, // Ensures this section takes half of the remaining space
                child: Container(
                  padding: const EdgeInsets.all(12), // Reduced padding
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade700),
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF1E1E1E).withOpacity(0.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Portfolio Summary Title (Font size reduced to 14)
                      const Text(
                        'Portfolio Summary',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14, // Title size decreased from 18 to 14
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Dynamically determine card width for 2-column layout on smaller screens
                          final cardWidth = (constraints.maxWidth - 12) / 2 - 6;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildSummaryCard(
                                icon: Icons.business_center,
                                iconColor: Colors.blue,
                                label: 'Total Projects',
                                value: '$_totalProjects',
                                borderColor: Colors.blue,
                                textColor: Colors.white,
                                width: cardWidth,
                              ),
                              _buildSummaryCard(
                                icon: Icons.play_arrow,
                                iconColor: Colors.green,
                                label: 'Active Projects',
                                value: '$_activeProjects',
                                borderColor: Colors.green,
                                textColor: Colors.white,
                                width: cardWidth,
                              ),
                              _buildSummaryCard(
                                icon: Icons.square_foot,
                                iconColor: Colors.amber,
                                label: 'Total Credits',
                                value: _formatNumber(_totalCredits),
                                borderColor: Colors.amber,
                                textColor: Colors.white,
                                width: cardWidth,
                              ),
                              _buildSummaryCard(
                                icon: Icons.account_balance,
                                iconColor: Colors.orange,
                                label: 'Portfolio Value',
                                value:
                                    '\$${(_portfolioValue / 1000000).toStringAsFixed(0)}M',
                                borderColor: Colors.orange,
                                textColor: Colors.white,
                                width: cardWidth,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Project Cards List (Now takes the other 50% of remaining vertical space)
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF2196F3),
                        ),
                      )
                    : (_error != null)
                    ? Center(
                        child: Text(
                          'Error: $_error',
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : _filteredProjects.isEmpty
                    ? Center(
                        child: Text(
                          'No ${_selectedFilter.toLowerCase()} projects match the current filter.',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredProjects.length,
                        itemBuilder: (context, idx) {
                          final project = _filteredProjects[idx];
                          final status =
                              project['status']?.toString() ?? 'Unknown';
                          final statusColor = _getStatusColor(status);
                          return _buildProjectCard(
                            context,
                            project,
                            status,
                            statusColor,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for rendering a single project card
  Widget _buildProjectCard(
    BuildContext context,
    Map<String, dynamic> project,
    String status,
    Color statusColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.5), width: 2),
        color: const Color(0xFF1E1E1E),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  project['name'] ?? project['title'] ?? 'Untitled',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Location
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.white70,
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  project['location'] ?? project['state_name'] ?? 'Unknown location',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (project['description'] != null && project['description'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              project['description'],
              style: const TextStyle(color: Colors.white60, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          // Info row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (project['coordinates'] != null)
                Row(
                  children: [
                    const Icon(Icons.place, color: Colors.blue, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      project['coordinates'].toString().length > 20
                          ? '${project['coordinates'].toString().substring(0, 20)}...'
                          : project['coordinates'].toString(),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              if (project['state_name'] != null && project['location'] != null)
                Row(
                  children: [
                    const Icon(Icons.map, color: Colors.green, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      project['state_name'],
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Buttons
          Row(
            children: [
              // Navigation to ProjectDetailsScreen
              ElevatedButton.icon(
                onPressed: () {
                  // Map project keys to expected keys in ProjectDetailsScreen
                  final mappedProject = {
                    'name': project['name'] ?? project['title'] ?? 'Untitled',
                    'status': project['status'] ?? 'Unknown',
                    'description': project['description'] ?? '',
                    'progress': 0.0,
                    'location': project['location'] ?? 'Unknown location',
                    'carbonCredits': 0,
                    'investors': 0,
                    'totalValue': 0,
                    'startDate': project['created_at'] ?? '',
                    'endDate': '',
                    'type': 'Project',
                    'coordinates': project['coordinates'] ?? '',
                    'state_name': project['state_name'] ?? '',
                  };
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProjectDetailsScreen(project: mappedProject),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.info_outline, size: 18),
                label: const Text('More Info'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  // Placeholder for Invest action
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.trending_up, size: 18),
                label: const Text('Invest'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper widget for the summary cards (Made more compact)
  Widget _buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color borderColor,
    required Color textColor,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(8), // Reduced padding
      decoration: BoxDecoration(
        border: Border.all(color: borderColor.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1E1E1E),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24), // Reduced icon size
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 16, // Font size for values is 16
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor.withOpacity(0.8),
              fontSize: 12,
            ), // Reduced font size
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Helper widget for the info columns within project cards
  Widget _buildInfoColumn({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20), // Reduced icon size
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(label, style: TextStyle(color: color, fontSize: 10)),
      ],
    );
  }

  // Helper function to format large numbers
  String _formatNumber(int? number) {
    if (number == null) return '0';
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(0)}K';
    } else {
      return number.toString();
    }
  }
}
