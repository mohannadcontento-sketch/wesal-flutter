import 'package:flutter/material.dart';
import '../config/theme.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _contentController = TextEditingController();
  final _titleController = TextEditingController();
  String _selectedSection = 'عام';
  bool _isAnonymous = false;
  bool _isSubmitting = false;
  final List<String> _selectedMoods = [];

  final List<Map<String, String>> _sections = [
    {'id': 'عام', 'label': 'عام'},
    {'id': 'تواصل', 'label': 'تواصل'},
    {'id': 'إلهام', 'label': 'إلهام'},
    {'id': 'صحة', 'label': 'صحة'},
    {'id': 'عائلة', 'label': 'عائلة'},
    {'id': 'عمل', 'label': 'عمل'},
  ];

  final List<String> _availableMoods = [
    'حزين', 'قلق', 'سعيد', 'غاضب', 'متفائل', 'متشائم',
    'مرتبك', 'شاكر', 'متحمس', 'هدوء', 'ضغط', 'إرهاق',
  ];

  @override
  void dispose() {
    _contentController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى كتابة محتوى المنشور')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // محاكاة الإرسال
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نشر المنشور بنجاح!'),
        backgroundColor: WesalTheme.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalTheme.background,
      appBar: AppBar(
        title: const Text('منشور جديد'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: TextButton(
              onPressed: _isSubmitting ? null : _submitPost,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: WesalTheme.accent,
                      ),
                    )
                  : const Text(
                      'نشر',
                      style: TextStyle(
                        color: WesalTheme.accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // حقل العنوان
            TextField(
              controller: _titleController,
              textDirection: TextDirection.rtl,
              decoration: const InputDecoration(
                hintText: 'العنوان (اختياري)',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: WesalTheme.primary,
              ),
              textInputAction: TextInputAction.next,
            ),

            // حقل المحتوى
            TextField(
              controller: _contentController,
              textDirection: TextDirection.rtl,
              maxLines: null,
              minLines: 6,
              decoration: const InputDecoration(
                hintText: 'شارك ما يدور في ذهنك...\n\nيمكنك التعبير عن مشاعرك بحرية هنا. مجتمع وصال يدعمك.',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              style: const TextStyle(
                fontSize: 16,
                height: 1.7,
                color: WesalTheme.black,
              ),
            ),

            const Divider(height: 32),

            // اختيار القسم
            const Text(
              'القسم',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: WesalTheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sections.map((section) {
                final isSelected = _selectedSection == section['id'];
                return ChoiceChip(
                  label: Text(section['label']!),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedSection = section['id']!),
                  selectedColor: WesalTheme.accent.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? WesalTheme.primary : WesalTheme.darkGray,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // اختيار المزاج
            const Text(
              'المزاج (اختياري)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: WesalTheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableMoods.map((mood) {
                final isSelected = _selectedMoods.contains(mood);
                return FilterChip(
                  label: Text(mood),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      if (isSelected) {
                        _selectedMoods.remove(mood);
                      } else {
                        _selectedMoods.add(mood);
                      }
                    });
                  },
                  selectedColor: WesalTheme.accentLight,
                  checkmarkColor: WesalTheme.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? WesalTheme.primary : WesalTheme.darkGray,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // خيار الكتابة المجهولة
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'نشر بشكل مجهول',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: WesalTheme.primary,
                ),
              ),
              subtitle: const Text(
                'لن يظهر اسمك على المنشور',
                style: TextStyle(fontSize: 13, color: WesalTheme.darkGray),
              ),
              value: _isAnonymous,
              onChanged: (value) => setState(() => _isAnonymous = value),
              activeThumbColor: WesalTheme.accent,
            ),
          ],
        ),
      ),
    );
  }
}
