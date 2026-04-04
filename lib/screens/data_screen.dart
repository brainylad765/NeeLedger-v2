import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../widgets/custom_button.dart';
import '../providers/upload_provider.dart';
import '../providers/evidence_provider.dart';

class DataScreen extends StatefulWidget {
  static const String routeName = '/data';

  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final _supabase = Supabase.instance.client;
  bool _isUploading = false;
  String _uploadStatus = '';
  double _uploadProgress = 0.0;

  Future<void> _pickAndUploadFile() async {
    try {
      setState(() {
        _isUploading = true;
        _uploadStatus = 'Selecting file...';
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx', 'xls', 'json', 'pdf'],
        allowMultiple: true,
        withData: true, // Required for web to get bytes
      );

      if (result != null && result.files.isNotEmpty) {
        final provider = Provider.of<UploadProvider>(context, listen: false);
        final evidenceProvider = Provider.of<EvidenceProvider>(
          context,
          listen: false,
        );

        final user = _supabase.auth.currentUser;
        final userId = user?.id ?? 'anonymous';

        int uploadedCount = 0;
        for (final file in result.files) {
          // On web, use bytes; on mobile, can use path
          final bytes = file.bytes;
          if (bytes == null) {
            setState(() {
              _uploadStatus = 'Could not read file: ${file.name}';
            });
            continue;
          }

          String fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
          String storagePath = '$userId/$fileName';

          setState(() {
            _uploadStatus = 'Uploading ${file.name}...';
            _uploadProgress = uploadedCount / result.files.length;
          });

          try {
            // Upload to Supabase Storage
            await _supabase.storage.from('documents').uploadBinary(
              storagePath,
              bytes,
              fileOptions: FileOptions(
                contentType: _getContentType(file.extension ?? ''),
              ),
            );

            final downloadUrl = _supabase.storage.from('documents').getPublicUrl(storagePath);

            // Save locally in providers
            await provider.addPdf(file);
            if (file.bytes != null) {
              await evidenceProvider.addPdfEvidence(
                fileName: file.name,
                fileBytes: file.bytes!,
              );
            }

            uploadedCount++;
            setState(() {
              _uploadProgress = uploadedCount / result.files.length;
              _uploadStatus = 'Uploaded ${file.name} ✅';
            });

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${file.name} uploaded successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (uploadError) {
            debugPrint('Error uploading ${file.name}: $uploadError');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to upload ${file.name}'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          }
        }

        setState(() {
          _isUploading = false;
          _uploadProgress = 0.0;
          if (uploadedCount > 0) {
            _uploadStatus = 'Uploaded $uploadedCount file(s) ✅';
          }
        });
      } else {
        setState(() {
          _isUploading = false;
          _uploadStatus = '';
        });
      }
    } catch (e) {
      setState(() {
        _uploadStatus = 'Upload failed: $e';
        _isUploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getContentType(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf': return 'application/pdf';
      case 'csv': return 'text/csv';
      case 'json': return 'application/json';
      case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'xls': return 'application/vnd.ms-excel';
      default: return 'application/octet-stream';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1416),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Header
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D47A1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.cloud_upload,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Data Upload',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Upload Section
              Consumer<UploadProvider>(
                builder: (context, provider, child) {
                  final hasPdfs = provider.pdfs.isNotEmpty;
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasPdfs
                              ? 'Upload your monitoring documents here...'
                              : 'Upload your PD documents',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Supported formats: CSV, Excel, JSON, PDF',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            text: _isUploading
                                ? 'Uploading...'
                                : 'Select & Upload File',
                            onPressed: _isUploading
                                ? () {}
                                : _pickAndUploadFile,
                          ),
                        ),
                        if (_uploadStatus.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LinearProgressIndicator(
                                  value: _isUploading ? _uploadProgress : null,
                                  backgroundColor: Colors.grey[800],
                                  color: Colors.blue,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _uploadStatus,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // Upload History
              Consumer<UploadProvider>(
                builder: (context, provider, child) {
                  if (provider.pdfs.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Uploads',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        itemCount: provider.pdfs.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final pdf = provider.pdfs[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.file_present,
                                  color: Color(0xFF0D47A1),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    pdf.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                const Text(
                                  'Uploaded',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
