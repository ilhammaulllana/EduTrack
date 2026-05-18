import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';
import '../models/log_entry.dart';
import '../theme/app_theme.dart';

class NoteScreen extends StatefulWidget {
  final LogEntry? entry;

  const NoteScreen({super.key, this.entry});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  late TextEditingController _textController;
  bool _isSaved = false;
  bool _isLoadingChallenge = false;
  String? _aiResponse;

  @override
  void _initState() {
    super.initState();
    _textController = TextEditingController(text: widget.entry?.content ?? '');
    
    // If we're editing an existing entry, it's already "saved" and might have an AI response
    if (widget.entry != null) {
      _isSaved = true;
      _aiResponse = widget.entry?.aiResponse;
    }
  }
  
  @override
  void initState() {
    _initState();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (_textController.text.trim().isEmpty) return;
    
    final entry = _getCurrentEntry();
    final box = Hive.box<LogEntry>('logs');
    box.put(entry.id, entry);
    
    setState(() {
      _isSaved = true;
    });
    
    final isEditing = widget.entry != null;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEditing ? 'Catatan berhasil diperbarui!' : 'Catatan berhasil disimpan!')),
    );
  }

  void _challengeMe() async {
    setState(() {
      _isLoadingChallenge = true;
    });

    // Mock API call delay
    await Future.delayed(const Duration(seconds: 2));

    final aiResponse = '''Bagus sekali! Memahami dasar-dasar adalah kunci. 
      
Coba tantangan ini:
1. Buat widget stateless sederhana yang menampilkan teks ini.
2. Coba tambahkan padding 16 pixel di sekelilingnya.

Referensi tambahan: https://flutter.dev/docs/development/ui/widgets/basics''';

    setState(() {
      _isLoadingChallenge = false;
      _aiResponse = aiResponse;
    });
    
    // Save the updated entry with AI response to Hive
    final entry = _getCurrentEntry();
    final box = Hive.box<LogEntry>('logs');
    box.put(entry.id, entry);
  }
  
  // Create a LogEntry object from current state to return to previous screen
  LogEntry _getCurrentEntry() {
    return LogEntry(
      id: widget.entry?.id ?? const Uuid().v4(), // Generate new ID if creating
      content: _textController.text,
      date: widget.entry?.date ?? DateTime.now(), // Keep original date if editing
      aiResponse: _aiResponse,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        
        // Return the entry if it's saved, otherwise return null
        if (_isSaved) {
          Navigator.pop(context, _getCurrentEntry());
        } else {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry == null ? 'Tulis Catatan' : 'Edit Catatan'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (_isSaved) {
                Navigator.pop(context, _getCurrentEntry());
              } else {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            if (widget.entry != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  // Show confirmation dialog before deleting
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Hapus Catatan?'),
                      content: const Text('Catatan yang dihapus tidak dapat dikembalikan.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            Hive.box<LogEntry>('logs').delete(widget.entry!.id);
                            Navigator.pop(context); // Close dialog
                            Navigator.pop(context); // Return to Home
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Catatan berhasil dihapus')),
                            );
                          },
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Page Header
              Text('Log Your Learning', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text('Capture today\'s insights to maintain your momentum.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary)),
              const SizedBox(height: 32),
              
              // Form Container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  border: const Border(left: BorderSide(color: AppTheme.secondary, width: 4)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.textPrimary.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('What did you learn today?', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    // Text Area for Note
                    TextField(
                      controller: _textController,
                      maxLines: null,
                      minLines: 5,
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Fundamental Flutter',
                        prefixIcon: Icon(Icons.book, color: AppTheme.outline),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Save / Update Button
                    ElevatedButton(
                      onPressed: _saveNote,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(widget.entry == null ? 'Save Log' : 'Update Log'),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Challenge Me Button (Visible only if saved)
              if (_isSaved)
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.secondary]),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(color: AppTheme.secondary.withOpacity(0.4), blurRadius: 16),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _isLoadingChallenge ? null : _challengeMe,
                    icon: const Icon(Icons.auto_awesome, color: Colors.white),
                    label: const Text('Save and Get Challenge', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                  ),
                ),
                
              const SizedBox(height: 24),
              
              // AI Response Section
              if (_isLoadingChallenge)
                const Center(child: CircularProgressIndicator())
              else if (_aiResponse != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerHigh.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.surfaceContainerHigh),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: AppTheme.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'AI Challenge',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _aiResponse!,
                        style: Theme.of(context).textTheme.bodyLarge,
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
}
