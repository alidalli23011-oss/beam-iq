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
      text:
          'أهلاً بك في مساعد بِيم الهندسي الذكي.\nاكتب سؤالك أو ارفع صورة واضحة لحلّك اليدوي أو لمسألة إنشائية وسأراجعها وأصحّحها لك خطوة بخطوة.',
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

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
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
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF38BDF8)),
                title: const Text('التقاط صورة بالكاميرا', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF38BDF8)),
                title: const Text('اختيار صورة من المعرض', style: TextStyle(color: Colors.white)),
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
      final uri = Uri.parse(kIsWeb ? '/ai' : 'https://beam-iq.pages.dev/ai');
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
            text:
                'لا يوجد اتصال بالإنترنت حالياً. المساعد الذكي يحتاج اتصالاً بالشبكة، بينما باقي حاسبات وأدوات بِيم تعمل أوفلاين بشكل طبيعي.',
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFF38BDF8), size: 22),
              SizedBox(width: 8),
              Text('مساعد بِيم الهندسي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'محادثة جديدة',
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() {
                  _messages.removeRange(1, _messages.length);
                  _pendingImageBytes = null;
                });
              },
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      _QuickChip(
                        label: 'صحّح حلي بالصورة',
                        onTap: () => _sendMessage('راجع خطوات الحل في هذه الصورة، وحدد إن كان هناك خطأ ثم اكتب الحل الصحيح.'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        label: 'تحقق وفق ACI 318M',
                        onTap: () => _sendMessage('تحقق من هذا التصميم الخرساني وفق متطلبات كود ACI 318M.'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        label: 'احسب ردود الأفعال والعزوم',
                        onTap: () => _sendMessage('احسب ردود الأفعال (Reactions) وأقصى عزم انحناء لهذه المسألة خطوة بخطوة.'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        label: 'المواصفات العراقية IQS',
                        onTap: () => _sendMessage('ما هي حدود القبول وفق المواصفات القياسية العراقية IQS لهذا الفحص؟'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return const Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF38BDF8)),
                                ),
                                SizedBox(width: 10),
                                Text('جاري تحليل المسألة والخطوات...', style: TextStyle(color: Colors.white70, fontSize: 13)),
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
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width > 850
                                ? 680
                                : MediaQuery.of(context).size.width * 0.86,
                          ),
                          decoration: BoxDecoration(
                            color: isUser ? const Color(0xFF0284C7) : const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(14),
                            border: isUser ? null : Border.all(color: Colors.white12),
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
                                style: const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.55),
                              ),
                              if (!isUser && index > 0)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'نسخ الإجابة',
                                    icon: const Icon(Icons.copy_rounded, size: 16, color: Colors.white54),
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
                if (_pendingImageBytes != null)
                  Container(
                    color: const Color(0xFF1E293B),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(_pendingImageBytes!, width: 54, height: 54, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'صورة جاهزة للفحص والتصحيح (تأكد من وضوح الخط)',
                            style: TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.redAccent),
                          onPressed: () => setState(() => _pendingImageBytes = null),
                        ),
                      ],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                  color: const Color(0xFF1E293B),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'إرفاق صورة مسألة أو حل',
                        icon: const Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF38BDF8), size: 26),
                        onPressed: _showImageSourceSheet,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(color: Colors.white),
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          decoration: const InputDecoration(
                            hintText: 'اكتب سؤالك الهندسي هنا...',
                            hintStyle: TextStyle(color: Colors.white38),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          onSubmitted: kIsWeb ? (_) => _sendMessage() : null,
                        ),
                      ),
                      IconButton(
                        tooltip: 'إرسال',
                        icon: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF38BDF8)),
                              )
                            : const Icon(Icons.send_rounded, color: Color(0xFF38BDF8), size: 24),
                        onPressed: _isLoading ? null : () => _sendMessage(),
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
  final VoidCallback onTap;

  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
      backgroundColor: const Color(0xFF1E293B),
      side: const BorderSide(color: Color(0xFF38BDF8), width: 0.8),
      onPressed: onTap,
    );
  }
}
