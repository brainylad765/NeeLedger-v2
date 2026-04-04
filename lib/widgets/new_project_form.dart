import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import '../utils/constants.dart';

class NewProjectForm extends StatefulWidget {
  const NewProjectForm({super.key});

  @override
  State<NewProjectForm> createState() => _NewProjectFormState();
}

class _NewProjectFormState extends State<NewProjectForm> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;
  
  String projectName = '';
  String description = '';
  String location = '';
  String coordinates = '';
  String stateName = '';
  List<String> uploadedDocUrls = [];
  List<PlatformFile> selectedFiles = [];
  bool _isLoading = false;
  bool _isUploading = false;

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
        withData: kIsWeb, // Required for web
      );
      
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          selectedFiles = result.files;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking files: $e')),
        );
      }
    }
  }

  Future<List<String>> _uploadFiles() async {
    final user = _supabase.auth.currentUser;
    if (user == null || selectedFiles.isEmpty) return [];

    List<String> urls = [];
    
    for (final file in selectedFiles) {
      try {
        final bytes = file.bytes;
        if (bytes == null) continue;
        
        final fileName = '${user.id}/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
        
        await _supabase.storage.from('documents').uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(
            contentType: _getContentType(file.extension ?? ''),
          ),
        );
        
        final publicUrl = _supabase.storage.from('documents').getPublicUrl(fileName);
        urls.add(publicUrl);
      } catch (e) {
        debugPrint('Error uploading file ${file.name}: $e');
      }
    }
    
    return urls;
  }

  String _getContentType(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return 'application/pdf';
      case 'doc': return 'application/msword';
      case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      case 'png': return 'image/png';
      default: return 'application/octet-stream';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to create a project')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload files first if any selected
      List<String> docUrls = [];
      if (selectedFiles.isNotEmpty) {
        setState(() => _isUploading = true);
        docUrls = await _uploadFiles();
        setState(() => _isUploading = false);
      }

      // Ensure user exists in users table
      final existingUser = await _supabase
          .from('users')
          .select('id')
          .eq('id', user.id)
          .maybeSingle();
      
      if (existingUser == null) {
        await _supabase.from('users').insert({
          'id': user.id,
          'email': user.email,
          'name': user.userMetadata?['full_name'] ?? user.email?.split('@')[0] ?? 'User',
          'full_name': user.userMetadata?['full_name'] ?? user.email?.split('@')[0] ?? 'User',
        });
      }

      // Insert project
      await _supabase.from('projects').insert({
        'user_id': user.id,
        'name': projectName.trim(),
        'description': description.trim().isEmpty ? null : description.trim(),
        'location': location.trim().isEmpty ? null : location.trim(),
        'coordinates': coordinates.trim().isEmpty ? null : coordinates.trim(),
        'state_name': stateName.trim().isEmpty ? null : stateName.trim(),
        'project_docs': docUrls.isNotEmpty ? docUrls : null,
        'status': 'pending',
      });

      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project created successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Create New Project',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // Project Name (required)
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Project Name *',
                  filled: true,
                  fillColor: kCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                onChanged: (v) => projectName = v,
              ),
              const SizedBox(height: 12),
              
              // Description
              TextFormField(
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  filled: true,
                  fillColor: kCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => description = v,
              ),
              const SizedBox(height: 12),
              
              // Location
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g., Sundarbans, West Bengal',
                  filled: true,
                  fillColor: kCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => location = v,
              ),
              const SizedBox(height: 12),
              
              // Coordinates
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Coordinates',
                  hintText: 'e.g., 21.9497,88.8879',
                  filled: true,
                  fillColor: kCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => coordinates = v,
              ),
              const SizedBox(height: 12),
              
              // State Name
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'State Name',
                  hintText: 'e.g., West Bengal',
                  filled: true,
                  fillColor: kCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => stateName = v,
              ),
              const SizedBox(height: 12),
              
              // Document Upload Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade600),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Project Documents',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _isLoading ? null : _pickFiles,
                          icon: const Icon(Icons.attach_file, size: 18),
                          label: const Text('Add Files'),
                        ),
                      ],
                    ),
                    if (selectedFiles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...selectedFiles.map((file) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              _getFileIcon(file.extension ?? ''),
                              size: 20,
                              color: kAccent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                file.name,
                                style: const TextStyle(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                setState(() {
                                  selectedFiles.remove(file);
                                });
                              },
                            ),
                          ],
                        ),
                      )),
                    ] else
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'No documents selected',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(_isUploading ? 'Uploading files...' : 'Creating...'),
                        ],
                      )
                    : const Text('Create Project', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getFileIcon(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf;
      case 'doc':
      case 'docx': return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png': return Icons.image;
      default: return Icons.insert_drive_file;
    }
  }
}
