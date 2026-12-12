import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class _ChatMessage {
  final String role;
  final String text;
  final Uint8List? imageBytes;
  final String? imageBase64;
  final String? mimeType;

  _ChatMessage({
    required this.role,
    required this.text,
    this.imageBytes,
    this.imageBase64,
    this.mimeType,
  });

  Map<String, dynamic> toApiJson() => {
        'role': role,
        'text': text,
        if (imageBase64 != null) 'imageBase64': imageBase64,
        if (mimeType != null) 'mimeType': mimeType,
      };
}

class BeamAiScreen extends StatefulWidget {
  const BeamAiScreen({super.key});

  @override
  State<BeamAiScreen> createState() => _BeamAiScreenState();
}

class _BeamAiScreenState extends State<BeamAiScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  final List<_ChatMessage> _messages = [
    _ChatMessage(
      role: 'assistant',
      text: 'أهلاً بك في مساعد بِيم الهندسي الذكي.\nاكتب سؤالك أو ارفع صورة واضحة لحلّك اليدوي أو لمسألة إنشائية وسأراجعها وأصحّحها لك خطوة بخطوة.',
    ),
  ];

  Uint8List? _pendingImageBytes;
  String? _pendingMimeType;
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showImageSourceSheet(bool isDark) {
    final sheetBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final accentColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_outlined, color: accentColor),
                title: Text('التقاط صورة بالكاميرا', style: TextStyle(color: textColor)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: accentColor),
                title: Text('اختيار صورة من المعرض', style: TextStyle(color: textColor)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 82,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      setState(() {
        _pendingImageBytes = bytes;
        _pendingMimeType = file.mimeType ?? 'image/jpeg';
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر الوصول إلى الصورة، تأكد من الصلاحيات.')),
      );
    }
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _controller.text).trim();
    if ((text.isEmpty && _pendingImageBytes == null) || _isLoading) return;

    final userMsg = _ChatMessage(
      role: 'user',
      text: text.isEmpty ? 'افحص هذه الصورة وصحّح الحل أو اشرح المسألة بالتفصيل.' : text,
      imageBytes: _pendingImageBytes,
      imageBase64: _pendingImageBytes != null ? base64Encode(_pendingImageBytes!) : null,
      mimeType: _pendingMimeType,
    );

    setState(() {
      _messages.add(userMsg);
      _pendingImageBytes = null;
      _pendingMimeType = null;
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final isLocal = kIsWeb && (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1');
      final uri = Uri.parse((kIsWeb && !isLocal) ? '/ai' : 'https://beam-iq.pages.dev/ai');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'messages': _messages.skip(1).map((m) => m.toApiJson()).toList(),
        }),
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final replyText = (response.statusCode == 200 && data['reply'] != null)
          ? data['reply'] as String
          : '${data['error'] ?? 'تعذّر الاتصال بالخادم حالياً'}';

      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(role: 'assistant', text: replyText));
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            role: 'assistant',
            text: 'لا يوجد اتصال بالإنترنت حالياً. المساعد الذكي يحتاج اتصالاً بالشبكة، بينما باقي حاسبات وأدوات بِيم تعمل أوفلاين بشكل طبيعي.',
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final surfaceBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final primaryText = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryText = isDark ? Colors.white70 : const Color(0xFF475569);
    final borderColor = isDark ? Colors.white12 : const Color(0xFFCBD5E1);
    final accentColor = isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: pageBg,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              children: [
                // شريط الاختصارات + زر محادثة جديدة
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: surfaceBg,
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _QuickChip(
                                label: 'صحّح حلي بالصورة',
                                isDark: isDark,
                                onTap: () => _sendMessage('راجع خطوات الحل في هذه الصورة، وحدد إن كان هناك خطأ ثم اكتب الحل الصحيح.'),
                              ),
                              const SizedBox(width: 8),
                              _QuickChip(
                                label: 'تحقق وفق ACI 318M',
                                isDark: isDark,
                                onTap: () => _sendMessage('تحقق من هذا التصميم الخرساني وفق متطلبات كود ACI 318M.'),
                              ),
                              const SizedBox(width: 8),
                              _QuickChip(
                                label: 'احسب ردود الأفعال والعزوم',
                                isDark: isDark,
                                onTap: () => _sendMessage('احسب ردود الأفعال (Reactions) وأقصى عزم انحناء لهذه المسألة خطوة بخطوة.'),
                              ),
                              const SizedBox(width: 8),
                              _QuickChip(
                                label: 'المواصفات العراقية IQS',
                                isDark: isDark,
                                onTap: () => _sendMessage('ما هي حدود القبول وفق المواصفات القياسية العراقية IQS لهذا الفحص؟'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'محادثة جديدة',
                        icon: Icon(Icons.refresh_rounded, color: accentColor),
                        onPressed: () {
                          setState(() {
                            _messages.removeRange(1, _messages.length);
                            _pendingImageBytes = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // منطقة الرسائل
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(14),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: accentColor),
                                ),
                                const SizedBox(width: 10),
                                Text('جاري تحليل المسألة والخطوات...', style: TextStyle(color: secondaryText, fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      }

                      final msg = _messages[index];
                      final isUser = msg.role == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width > 880
                                ? 700
                                : MediaQuery.of(context).size.width * 0.86,
                          ),
                          decoration: BoxDecoration(
                            color: isUser ? const Color(0xFF0284C7) : surfaceBg,
                            borderRadius: BorderRadius.circular(14),
                            border: isUser ? null : Border.all(color: borderColor),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (msg.imageBytes != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(msg.imageBytes!, height: 180, fit: BoxFit.cover),
                                  ),
                                ),
                              SelectableText(
                                msg.text,
                                style: TextStyle(
                                  color: isUser ? Colors.white : primaryText,
                                  fontSize: 14.5,
                                  height: 1.55,
                                ),
                              ),
                              if (!isUser && index > 0)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'نسخ الإجابة',
                                    icon: Icon(Icons.copy_rounded, size: 16, color: secondaryText),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: msg.text));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('تم نسخ الإجابة'),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // معاينة الصورة المرفقة
                if (_pendingImageBytes != null)
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceBg,
                      border: Border(top: BorderSide(color: borderColor)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(_pendingImageBytes!, width: 54, height: 54, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'صورة جاهزة للفحص والتصحيح (تأكد من وضوح الخط)',
                            style: TextStyle(color: secondaryText, fontSize: 12.5),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.redAccent),
                          onPressed: () => setState(() => _pendingImageBytes = null),
                        ),
                      ],
                    ),
                  ),

                // شريط الإدخال السفلي الواضح في الوضعين
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  decoration: BoxDecoration(
                    color: surfaceBg,
                    border: Border(top: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'إرفاق صورة مسألة أو حل',
                        icon: Icon(Icons.add_photo_alternate_outlined, color: accentColor, size: 26),
                        onPressed: () => _showImageSourceSheet(isDark),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(color: primaryText, fontSize: 14.5),
                          maxLines: 3,
                          minLines: 1,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: 'اكتب سؤالك الهندسي أو ارفع صورة حلك...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white54 : const Color(0xFF64748B),
                              fontSize: 13.5,
                            ),
                            filled: true,
                            fillColor: inputBg,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: accentColor, width: 1.5),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: accentColor,
                        child: IconButton(
                          icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                          onPressed: () => _sendMessage(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback onTap;
  const _QuickChip({required this.label, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
    return ActionChip(
      label: Text(label, style: TextStyle(color: accent, fontSize: 12.5, fontWeight: FontWeight.w600)),
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFE0F2FE),
      side: BorderSide(color: accent.withValues(alpha: 0.5), width: 0.8),
      onPressed: onTap,
    );
  }
}
