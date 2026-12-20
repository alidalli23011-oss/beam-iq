import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show Uint8List, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:web/web.dart' as web;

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

class _PickedWebFile {
  final Uint8List bytes;
  final String name;
  final String mimeType;

  _PickedWebFile({
    required this.bytes,
    required this.name,
    required this.mimeType,
  });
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

  Future<_PickedWebFile?> _pickImageOnWeb({required bool isCamera}) async {
    final completer = Completer<_PickedWebFile?>();

    final input = web.document.createElement('input') as web.HTMLInputElement;
    input.type = 'file';
    input.accept = 'image/*';
    if (isCamera) {
      input.setAttribute('capture', 'environment');
    }

    input.addEventListener(
      'change',
      ((web.Event event) {
        final files = input.files;
        if (files == null || files.length == 0) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }

        final file = files.item(0);
        if (file == null) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }

        final reader = web.FileReader();
        reader.addEventListener(
          'loadend',
          ((web.Event e) {
            try {
              final result = reader.result;
              if (result != null) {
                final jsBuffer = result as JSArrayBuffer;
                final Uint8List bytes = jsBuffer.toDart.asUint8List();
                final String name = file.name;
                final String mimeType = file.type.isNotEmpty ? file.type : _getMimeTypeFromName(name);
                if (!completer.isCompleted) {
                  completer.complete(_PickedWebFile(bytes: bytes, name: name, mimeType: mimeType));
                }
              } else {
                if (!completer.isCompleted) completer.complete(null);
              }
            } catch (err, s) {
              debugPrint('BEAM Web FileReader Error: $err\n$s');
              if (!completer.isCompleted) completer.completeError(err, s);
            }
          }).toJS,
        );

        reader.addEventListener(
          'error',
          ((web.Event e) {
            if (!completer.isCompleted) {
              completer.completeError(Exception('تعذّرت قراءة بيانات الصورة من المتصفح'));
            }
          }).toJS,
        );

        reader.readAsArrayBuffer(file);
      }).toJS,
    );

    input.click();

    return completer.future;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      Uint8List rawBytes;
      String mimeType;

      if (kIsWeb) {
        final pickedWebFile = await _pickImageOnWeb(isCamera: source == ImageSource.camera);
        if (pickedWebFile == null) return;
        rawBytes = pickedWebFile.bytes;
        mimeType = pickedWebFile.mimeType;
      } else {
        XFile? file;
        try {
          file = await _picker.pickImage(
            source: source,
            maxWidth: 1280,
            maxHeight: 1280,
            imageQuality: 75,
          );
        } catch (e, stack) {
          debugPrint('ImagePicker failed with source $source: $e\n$stack');
          if (source == ImageSource.camera) {
            file = await _picker.pickImage(source: ImageSource.gallery);
          } else {
            rethrow;
          }
        }

        if (file == null) return;

        rawBytes = await file.readAsBytes();
        mimeType = (file.mimeType != null && file.mimeType!.isNotEmpty)
            ? file.mimeType!
            : _getMimeTypeFromName(file.name);
      }

      if (rawBytes.isEmpty) {
        throw Exception('ملف الصورة فارغ أو تعذّرت قراءته');
      }

      final processedBytes = await _resizeImageIfNeeded(rawBytes, maxDimension: 1280);
      final finalMimeType = (rawBytes != processedBytes) ? 'image/png' : mimeType;

      setState(() {
        _pendingImageBytes = processedBytes;
        _pendingMimeType = finalMimeType;
      });
    } catch (e, stack) {
      debugPrint('Error picking or reading image: $e\n$stack');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر إرفاق الصورة، يرجى المحاولة مرة أخرى أو اختيار صورة أخرى.'),
          backgroundColor: Color(0xFFC2410C),
        ),
      );
    }
  }

  Future<Uint8List> _resizeImageIfNeeded(Uint8List bytes, {int maxDimension = 1280}) async {
    try {
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image image = frameInfo.image;

      final int width = image.width;
      final int height = image.height;

      if (width <= maxDimension && height <= maxDimension && bytes.length < 800 * 1024) {
        image.dispose();
        return bytes;
      }

      int targetWidth;
      int targetHeight;
      if (width >= height) {
        if (width > maxDimension) {
          targetWidth = maxDimension;
          targetHeight = (height * maxDimension / width).round();
        } else {
          targetWidth = width;
          targetHeight = height;
        }
      } else {
        if (height > maxDimension) {
          targetHeight = maxDimension;
          targetWidth = (width * maxDimension / height).round();
        } else {
          targetWidth = width;
          targetHeight = height;
        }
      }

      image.dispose();

      final ui.Codec resizedCodec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
      );
      final ui.FrameInfo resizedFrameInfo = await resizedCodec.getNextFrame();
      final ui.Image resizedImage = resizedFrameInfo.image;

      final ByteData? byteData = await resizedImage.toByteData(format: ui.ImageByteFormat.png);
      resizedImage.dispose();

      if (byteData != null) {
        final resizedBytes = byteData.buffer.asUint8List();
        debugPrint('BEAM AI Image resized: ${width}x$height (${bytes.length} B) -> ${targetWidth}x$targetHeight (${resizedBytes.length} B)');
        return resizedBytes;
      }
    } catch (e, stack) {
      debugPrint('BEAM AI Error resizing image, using original bytes: $e\n$stack');
      return bytes;
    }
    return bytes;
  }

  String _getMimeTypeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  void _loadDemoPreset(int presetIndex) {
    if (_isLoading) return;
    String userText = '';
    String aiReply = '';

    switch (presetIndex) {
      case 1:
        userText = 'تحليل وتصميم عتبة خرسانية بسيطة الإسناد b=300mm, d=500mm, Mu=250 kN.m وفق ACI 318M';
        aiReply = '''
### 📐 تحليل وتصميم العتبة الخرسانية وفق كود ACI 318M

**1. البيانات الإنشائية المدخلة:**
- العرض b = 300 mm
- العمق الفعال d = 500 mm
- عزم التصميم المفروض Mu = 250 kN·m
- مقاومة الخرسانة f'c = 28 MPa
- إجهاد خضوع حديد التسليح fy = 420 MPa

---

**2. حساب المعاملات الهندسية والتسليح المطلوب (As):**
- معامل خفض المقاومة للانثناء: φ = 0.90
- العزم الاسمي المطلوب: Mn = Mu / φ = 250 / 0.90 = 277.78 kN·m
- عمق كتل الإجهاد المستطيلة a:
a = d - √(d² - (2 Mn) / (α f'c b)) = 500 - √(500² - (2 × 277.78 × 10⁶) / (0.85 × 28 × 300)) ≈ 134.2 mm
- مساحة حديد التسليح المطلوب:
As = Mn / (fy (d - a/2)) = (277.78 × 10⁶) / (420 × (500 - 134.2/2)) ≈ 1526 mm²

---

**3. التحقق من الحدود القياسية والتسليح المقترح:**
- مساحة التسليح الأدنى As,min = (√f'c / (4 fy)) b d = (√28 / (4 × 420)) × 300 × 500 = 472 mm²
- المقارنة: As = 1526 mm² > As,min ⇒ **متحقق ✅**
- **التسليح المقترح:** استخدام **4 قضبان قطر 22 ملم** (As = 1520 mm²) أو **3 قضبان قطر 25 ملم** (As = 1473 mm²).
''';
        break;
      case 2:
        userText = 'فحص مقاومة الانضغاط لمكعبات خرسانية بعمر 28 يوماً وفق المواصفة العراقية IQS No. 5';
        aiReply = '''
### 🧪 تقرير فحص انضغاط الخرسانة وفق المواصفة القياسية العراقية IQS No. 5

**1. بيـانات العينات والموقـع:**
- نوع العينة: مكعب خرساني قياسي 150 × 150 × 150 mm
- عمر الفحص: 28 يوماً
- رتبة الخرسانة المطلوبة للمشروع: C25/30 (fck = 30 MPa)

---

**2. نتائج الفحص المختبري:**
| رقم العينة | وزن المكعب (kg) | الكثافة (kg/m³) | حمولة الفشل (kN) | مقاومة الانضغاط (MPa) |
| :---: | :---: | :---: | :---: | :---: |
| مكعب 1 | 8.15 | 2415 | 765 | 34.0 |
| مكعب 2 | 8.20 | 2430 | 780 | 34.7 |
| مكعب 3 | 8.12 | 2406 | 745 | 33.1 |

---

**3. التقييم والمطابقة وفق IQS:**
- **معدل المقاومة لعمر 28 يوماً:** fcu,avg = (34.0 + 34.7 + 33.1) / 3 = 33.93 MPa
- الانحراف الأقصى عن المعدل: 2.3% (ضمن الحدود المسموحة ≤ ±15%) ✅
- الشرط: fcu,avg ≥ fck + 3.5 ⇒ 33.93 ≥ 33.5 MPa ✅
- **النتيجة النهائية:** الفحص **مقبول ومطابق للمواصفة القياسية العراقية IQS No. 5** وتُعتمد الخرسانة للصب الإنشائي.
''';
        break;
      case 3:
      default:
        userText = 'حساب ردود الأفعال ورسم مخطط القص والعزم لعتبة ببروز (Cantilever)';
        aiReply = '''
### 🏗️ تحليل العتبة البارزة (Cantilever Beam) وردود الأفعال

**1. البيانات وشروط الإسناد:**
- طول البروز: L = 3.5 m
- نوع الإسناد: وثاقة عند الطرف الأيسر (Fixed Support at A)
- الأحمال: حمل نقطي P = 30 kN عند الطرف الحر B، وحمل موزع w = 10 kN/m على كامل الطول.

---

**2. حساب ردود الأفعال عند الوثاقة A:**
- رد الفعل الرأسي RAy:
ΣFy = 0 ⇒ RAy = P + (w × L) = 30 + (10 × 3.5) = 65 kN ↑
- عزم الوثاقة MA:
ΣMA = 0 ⇒ MA = (P × L) + (w × L × L/2) = (30 × 3.5) + (10 × 3.5 × 1.75) = 166.25 kN·m ↺

---

**3. معادلات القص والعزم والقيم العظمى:**
- قوى القص القصوى عند الوثاقة: Vmax = 65 kN
- عزم الانحناء الأقصى عند الوثاقة (ألياف علوية مشدودة): Mmax = -166.25 kN·m
- **التوصية الإنشائية:** يلزم وضع حديد التسليح الرئيسي في **الجهة العلوية** للجسور البارزة لمقاومة عزم الشد الشديد عند الوثاقة.
''';
        break;
    }

    setState(() {
      _messages.add(_ChatMessage(role: 'user', text: userText));
      _messages.add(_ChatMessage(role: 'assistant', text: aiReply));
    });
    _scrollToBottom();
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
    } catch (e, stack) {
      debugPrint('BEAM AI Send Error: $e\n$stack');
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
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
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 6 : 10,
                    vertical: isMobile ? 4 : 6,
                  ),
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
                              SizedBox(width: isMobile ? 5 : 8),
                              _QuickChip(
                                label: 'تحقق وفق ACI 318M',
                                isDark: isDark,
                                onTap: () => _sendMessage('تحقق من هذا التصميم الخرساني وفق متطلبات كود ACI 318M.'),
                              ),
                              SizedBox(width: isMobile ? 5 : 8),
                              _QuickChip(
                                label: 'احسب ردود الأفعال والعزوم',
                                isDark: isDark,
                                onTap: () => _sendMessage('احسب ردود الأفعال (Reactions) وأقصى عزم انحناء لهذه المسألة خطوة بخطوة.'),
                              ),
                              SizedBox(width: isMobile ? 5 : 8),
                              _QuickChip(
                                label: 'المواصفات العراقية IQS',
                                isDark: isDark,
                                onTap: () => _sendMessage('ما هي حدود القبول وفق المواصفات القياسية العراقية IQS لهذا الفحص؟'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: isMobile ? 4 : 6),
                      IconButton(
                        tooltip: 'محادثة جديدة',
                        padding: EdgeInsets.all(isMobile ? 4 : 8),
                        constraints: isMobile ? const BoxConstraints(minWidth: 34, minHeight: 34) : null,
                        icon: Icon(Icons.refresh_rounded, color: accentColor, size: isMobile ? 20 : 24),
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

                // شريط الأمثلة الجاهزة للتجربة الفورية (Demo Presets)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 12,
                    vertical: isMobile ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFE2E8F0),
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.bolt_rounded, color: accentColor, size: isMobile ? 16 : 18),
                      const SizedBox(width: 4),
                      Text(
                        'أمثلة تحليليّة (Demo Presets):',
                        style: TextStyle(
                          color: primaryText,
                          fontSize: isMobile ? 11 : 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ActionChip(
                                avatar: const Icon(Icons.calculate_outlined, size: 14),
                                label: const Text('تصميم عتبة ACI 318M'),
                                onPressed: () => _loadDemoPreset(1),
                              ),
                              const SizedBox(width: 6),
                              ActionChip(
                                avatar: const Icon(Icons.science_outlined, size: 14),
                                label: const Text('فحص خرسانة IQS'),
                                onPressed: () => _loadDemoPreset(2),
                              ),
                              const SizedBox(width: 6),
                              ActionChip(
                                avatar: const Icon(Icons.show_chart_rounded, size: 14),
                                label: const Text('مخطط عتبة ببروز'),
                                onPressed: () => _loadDemoPreset(3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // منطقة الرسائل
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.all(isMobile ? 8 : 14),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: EdgeInsets.all(isMobile ? 8 : 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: accentColor),
                                ),
                                const SizedBox(width: 10),
                                Text('جاري تحليل المسألة والخطوات...', style: TextStyle(color: secondaryText, fontSize: isMobile ? 12.5 : 13)),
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
                          margin: EdgeInsets.only(bottom: isMobile ? 8 : 10),
                          padding: EdgeInsets.all(isMobile ? 10 : 13),
                          constraints: BoxConstraints(
                            maxWidth: screenWidth > 880
                                ? 700
                                : (isMobile ? screenWidth * 0.90 : screenWidth * 0.86),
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
                                    borderRadius: BorderRadius.circular(12),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: isMobile ? 200 : 280,
                                        maxHeight: isMobile ? 220 : 260,
                                      ),
                                      child: Image.memory(
                                        msg.imageBytes!,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              if (isUser)
                                SelectableText(
                                  msg.text,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isMobile ? 13.5 : 14.5,
                                    height: 1.55,
                                  ),
                                )
                              else
                                BeamMarkdownViewer(
                                  text: msg.text,
                                  isDark: isDark,
                                  textColor: primaryText,
                                  accentColor: accentColor,
                                  borderColor: borderColor,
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
                                      Clipboard.setData(ClipboardData(text: _cleanLatex(msg.text)));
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
                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 12, vertical: isMobile ? 6 : 8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(_pendingImageBytes!, width: isMobile ? 44 : 54, height: isMobile ? 44 : 54, fit: BoxFit.cover),
                        ),
                        SizedBox(width: isMobile ? 8 : 10),
                        Expanded(
                          child: Text(
                            'صورة جاهزة للفحص والتصحيح',
                            style: TextStyle(color: secondaryText, fontSize: isMobile ? 11.5 : 12.5),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.redAccent, size: isMobile ? 20 : 24),
                          onPressed: () => setState(() => _pendingImageBytes = null),
                        ),
                      ],
                    ),
                  ),

                // شريط الإدخال السفلي الواضح في الوضعين
                SafeArea(
                  top: false,
                  bottom: true,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 6 : 10,
                      isMobile ? 6 : 8,
                      isMobile ? 6 : 10,
                      isMobile ? 6 : 10,
                    ),
                    decoration: BoxDecoration(
                      color: surfaceBg,
                      border: Border(top: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.all(isMobile ? 4 : 8),
                          constraints: isMobile ? const BoxConstraints(minWidth: 36, minHeight: 36) : null,
                          tooltip: 'إرفاق صورة مسألة أو حل',
                          icon: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: accentColor,
                            size: isMobile ? 22 : 26,
                          ),
                          onPressed: () => _showImageSourceSheet(isDark),
                        ),
                        SizedBox(width: isMobile ? 4 : 6),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            style: TextStyle(color: primaryText, fontSize: isMobile ? 13.5 : 14.5),
                            maxLines: 2,
                            minLines: 1,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendMessage(),
                            decoration: InputDecoration(
                              hintText: isMobile ? 'اكتب سؤالك أو ارفع صورة...' : 'اكتب سؤالك الهندسي أو ارفع صورة حلك...',
                              hintStyle: TextStyle(
                                color: isDark ? Colors.white54 : const Color(0xFF64748B),
                                fontSize: isMobile ? 12.5 : 13.5,
                              ),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 10 : 14,
                                vertical: isMobile ? 8 : 10,
                              ),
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
                        SizedBox(width: isMobile ? 6 : 8),
                        CircleAvatar(
                          radius: isMobile ? 17 : 20,
                          backgroundColor: accentColor,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(Icons.send_rounded, color: Colors.white, size: isMobile ? 17 : 20),
                            onPressed: () => _sendMessage(),
                          ),
                        ),
                      ],
                    ),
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

/// cleans LaTeX math tags and converts them into readable unicode symbols
String _cleanLatex(String text) {
  var s = text;

  // Remove delimiters
  s = s.replaceAll(RegExp(r'\\\[\s*'), '');
  s = s.replaceAll(RegExp(r'\s*\\\]'), '');
  s = s.replaceAll(RegExp(r'\\\(\s*'), '');
  s = s.replaceAll(RegExp(r'\s*\\\)'), '');
  s = s.replaceAll(RegExp(r'\$\$\s*'), '');
  s = s.replaceAll(RegExp(r'\$'), '');

  // Convert \frac{a}{b} -> (a / b)
  final fracRegex = RegExp(r'\\frac\{([^{}]+)\}\{([^{}]+)\}');
  while (fracRegex.hasMatch(s)) {
    s = s.replaceAllMapped(fracRegex, (m) {
      final num = m.group(1)!.trim();
      final den = m.group(2)!.trim();
      return '($num / $den)';
    });
  }

  // Convert \text{...} -> ...
  final textRegex = RegExp(r'\\text\{([^{}]+)\}');
  while (textRegex.hasMatch(s)) {
    s = s.replaceAllMapped(textRegex, (m) => m.group(1)!);
  }

  // Convert \sqrt{...} -> √(expr)
  final sqrtBraceRegex = RegExp(r'\\sqrt\{([^{}]+)\}');
  while (sqrtBraceRegex.hasMatch(s)) {
    s = s.replaceAllMapped(sqrtBraceRegex, (m) => '√(${m.group(1)})');
  }
  s = s.replaceAll(RegExp(r'\\sqrt\s*([a-zA-Z0-9_]+)'), r'√$1');

  // Brackets
  s = s.replaceAll(r'\left(', '(').replaceAll(r'\right)', ')');
  s = s.replaceAll(r'\left[', '[').replaceAll(r'\right]', ']');
  s = s.replaceAll(r'\left\{', '{').replaceAll(r'\right\}', '}');

  // Math operators & comparison symbols
  s = s.replaceAll(r'\cdot', '·');
  s = s.replaceAll(r'\times', '×');
  s = s.replaceAll(r'\div', '÷');
  s = s.replaceAll(r'\leq', '≤').replaceAll(r'\le', '≤');
  s = s.replaceAll(r'\geq', '≥').replaceAll(r'\ge', '≥');
  s = s.replaceAll(r'\neq', '≠');
  s = s.replaceAll(r'\approx', '≈');
  s = s.replaceAll(r'\pm', '±');
  s = s.replaceAll(r'\infty', '∞');
  s = s.replaceAll(r'\to', '→').replaceAll(r'\rightarrow', '→');
  s = s.replaceAll(r'\degree', '°');

  // Greek letters
  s = s.replaceAll(r'\alpha', 'α');
  s = s.replaceAll(r'\beta', 'β');
  s = s.replaceAll(r'\gamma', 'γ').replaceAll(r'\Gamma', 'Γ');
  s = s.replaceAll(r'\delta', 'δ').replaceAll(r'\Delta', 'Δ');
  s = s.replaceAll(r'\epsilon', 'ε');
  s = s.replaceAll(r'\theta', 'θ');
  s = s.replaceAll(r'\lambda', 'λ');
  s = s.replaceAll(r'\mu', 'μ');
  s = s.replaceAll(r'\pi', 'π');
  s = s.replaceAll(r'\rho', 'ρ');
  s = s.replaceAll(r'\sigma', 'σ').replaceAll(r'\Sigma', 'Σ');
  s = s.replaceAll(r'\tau', 'τ');
  s = s.replaceAll(r'\phi', 'φ').replaceAll(r'\Phi', 'Φ');
  s = s.replaceAll(r'\omega', 'ω').replaceAll(r'\Omega', 'Ω');
  s = s.replaceAll(r'\eta', 'η');

  // Superscripts
  s = s.replaceAll('^2', '²');
  s = s.replaceAll('^3', '³');
  s = s.replaceAll('^0', '⁰');
  s = s.replaceAll('^1', '¹');

  // Clean remaining escape slashes
  s = s.replaceAll(r'\%', '%');
  s = s.replaceAll(r'\$', '\$');
  s = s.replaceAll(r'\&', '&');
  s = s.replaceAll(r'\_', '_');
  s = s.replaceAll(r'\#', '#');

  return s;
}

class BeamMarkdownViewer extends StatelessWidget {
  final String text;
  final bool isDark;
  final Color textColor;
  final Color accentColor;
  final Color borderColor;

  const BeamMarkdownViewer({
    super.key,
    required this.text,
    required this.isDark,
    required this.textColor,
    required this.accentColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final cleanedText = _cleanLatex(text);
    final blocks = _parseBlocks(cleanedText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks.map((block) => _buildBlockWidget(block)).toList(),
    );
  }

  List<_MdBlock> _parseBlocks(String input) {
    final lines = input.split('\n');
    final blocks = <_MdBlock>[];
    int i = 0;

    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trim();

      // Code Block ```
      if (trimmed.startsWith('```')) {
        final codeLines = <String>[];
        i++;
        while (i < lines.length && !lines[i].trim().startsWith('```')) {
          codeLines.add(lines[i]);
          i++;
        }
        if (i < lines.length) i++;
        blocks.add(_MdBlock(type: _MdBlockType.code, lines: codeLines));
        continue;
      }

      // Table Block (lines containing '|')
      if (_isTableLine(trimmed)) {
        final tableLines = <String>[];
        while (i < lines.length && _isTableLine(lines[i].trim())) {
          tableLines.add(lines[i].trim());
          i++;
        }
        blocks.add(_MdBlock(type: _MdBlockType.table, lines: tableLines));
        continue;
      }

      // Horizontal Rule
      if (trimmed == '---' || trimmed == '***' || trimmed == '___' || trimmed == '----') {
        blocks.add(_MdBlock(type: _MdBlockType.divider, lines: [trimmed]));
        i++;
        continue;
      }

      // Heading (# ## ### ####)
      if (trimmed.startsWith('#')) {
        blocks.add(_MdBlock(type: _MdBlockType.heading, lines: [trimmed]));
        i++;
        continue;
      }

      // Bullet / List item
      final listMatch = RegExp(r'^(\*|-|\+|\d+[\.\)])\s+(.*)').firstMatch(trimmed);
      if (listMatch != null) {
        blocks.add(_MdBlock(type: _MdBlockType.listItem, lines: [trimmed]));
        i++;
        continue;
      }

      // Empty Line
      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      // Paragraph (collect lines until empty line or special block)
      final paragraphLines = <String>[];
      while (i < lines.length) {
        final cur = lines[i].trim();
        if (cur.isEmpty ||
            cur.startsWith('```') ||
            _isTableLine(cur) ||
            cur == '---' ||
            cur == '***' ||
            cur == '___' ||
            cur.startsWith('#') ||
            RegExp(r'^(\*|-|\+|\d+[\.\)])\s+(.*)').hasMatch(cur)) {
          break;
        }
        paragraphLines.add(lines[i]);
        i++;
      }
      if (paragraphLines.isNotEmpty) {
        blocks.add(_MdBlock(type: _MdBlockType.paragraph, lines: paragraphLines));
      }
    }

    return blocks;
  }

  bool _isTableLine(String line) {
    if (!line.contains('|')) return false;
    final count = line.split('|').length - 1;
    return count >= 2;
  }

  Widget _buildBlockWidget(_MdBlock block) {
    final baseStyle = TextStyle(
      color: textColor,
      fontSize: 14.5,
      height: 1.55,
      fontFamily: 'Cairo',
    );

    switch (block.type) {
      case _MdBlockType.divider:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Divider(color: borderColor, height: 1),
        );

      case _MdBlockType.heading:
        final raw = block.lines.first;
        int level = 0;
        while (level < raw.length && raw[level] == '#') {
          level++;
        }
        final content = raw.substring(level).trim();
        double fontSize = 16.0;
        if (level == 1) fontSize = 18.5;
        if (level == 2) fontSize = 17.0;
        if (level == 3) fontSize = 15.5;

        return Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: SelectableText.rich(
            TextSpan(
              children: _parseInlineSpans(
                content,
                baseStyle.copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
                ),
                accentColor,
                isDark,
              ),
            ),
          ),
        );

      case _MdBlockType.listItem:
        final line = block.lines.first;
        final match = RegExp(r'^(\*|-|\+|\d+[\.\)])\s+(.*)').firstMatch(line);
        final prefix = match?.group(1) ?? '•';
        final content = match?.group(2) ?? line;
        final isNumber = RegExp(r'^\d+').hasMatch(prefix);

        return Padding(
          padding: const EdgeInsets.only(bottom: 4, right: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 8),
                child: isNumber
                    ? Text(
                        '$prefix ',
                        style: TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.only(top: 6),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
              Expanded(
                child: SelectableText.rich(
                  TextSpan(
                    children: _parseInlineSpans(content, baseStyle, accentColor, isDark),
                  ),
                ),
              ),
            ],
          ),
        );

      case _MdBlockType.table:
        return _buildTableWidget(block.lines, baseStyle, isDark, borderColor, accentColor);

      case _MdBlockType.code:
        final codeText = block.lines.join('\n');
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(10),
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: SelectableText(
            codeText,
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 13,
              height: 1.4,
            ),
          ),
        );

      case _MdBlockType.paragraph:
        final textContent = block.lines.join(' ');
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: SelectableText.rich(
            TextSpan(
              children: _parseInlineSpans(textContent, baseStyle, accentColor, isDark),
            ),
          ),
        );
    }
  }

  Widget _buildTableWidget(List<String> tableLines, TextStyle style, bool isDark, Color borderColor, Color accentColor) {
    final rowsData = <List<String>>[];
    for (final line in tableLines) {
      final trimmed = line.trim();
      if (RegExp(r'^\|?\s*:?-+:?\s*(?:\|\s*:?-+:?\s*)+\|?$').hasMatch(trimmed)) {
        continue;
      }
      final cells = trimmed.split('|').map((c) => c.trim()).toList();
      if (cells.isNotEmpty && cells.first.isEmpty) cells.removeAt(0);
      if (cells.isNotEmpty && cells.last.isEmpty) cells.removeLast();

      if (cells.isNotEmpty) {
        rowsData.add(cells);
      }
    }

    if (rowsData.isEmpty) return const SizedBox.shrink();

    final headerRow = rowsData.first;
    final bodyRows = rowsData.length > 1 ? rowsData.sublist(1) : <List<String>>[];

    final headerBg = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final alternateBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder.all(color: borderColor.withValues(alpha: 0.5), width: 1),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(color: headerBg),
            children: headerRow.map((cellText) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text.rich(
                  TextSpan(children: _parseInlineSpans(cellText, style.copyWith(fontWeight: FontWeight.bold, fontSize: 13.5), accentColor, isDark)),
                  textAlign: TextAlign.center,
                ),
              );
            }).toList(),
          ),
          ...bodyRows.asMap().entries.map((entry) {
            final index = entry.key;
            final row = entry.value;
            final rowBg = (index % 2 == 1) ? alternateBg : Colors.transparent;
            return TableRow(
              decoration: BoxDecoration(color: rowBg),
              children: List.generate(headerRow.length, (colIdx) {
                final cellText = colIdx < row.length ? row[colIdx] : '';
                return Padding(
                  padding: const EdgeInsets.all(7.0),
                  child: Text.rich(
                    TextSpan(children: _parseInlineSpans(cellText, style.copyWith(fontSize: 13), accentColor, isDark)),
                    textAlign: TextAlign.center,
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

List<InlineSpan> _parseInlineSpans(String text, TextStyle baseStyle, Color accentColor, bool isDark) {
  final spans = <InlineSpan>[];
  final regex = RegExp(r'(\*\*(.*?)\*\*|\*(.*?)\*|`(.*?)`)');
  int lastMatchEnd = 0;

  for (final match in regex.allMatches(text)) {
    if (match.start > lastMatchEnd) {
      spans.add(TextSpan(
        text: text.substring(lastMatchEnd, match.start),
        style: baseStyle,
      ));
    }

    final fullMatch = match.group(0)!;
    if (fullMatch.startsWith('**') && fullMatch.endsWith('**')) {
      final content = match.group(2) ?? '';
      spans.add(TextSpan(
        text: content,
        style: baseStyle.copyWith(
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ));
    } else if (fullMatch.startsWith('*') && fullMatch.endsWith('*')) {
      final content = match.group(3) ?? '';
      spans.add(TextSpan(
        text: content,
        style: baseStyle.copyWith(fontStyle: FontStyle.italic),
      ));
    } else if (fullMatch.startsWith('`') && fullMatch.endsWith('`')) {
      final content = match.group(4) ?? '';
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            content,
            style: TextStyle(
              fontSize: (baseStyle.fontSize ?? 14) * 0.9,
              fontFamily: 'JetBrainsMono',
              color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
            ),
          ),
        ),
      ));
    }
    lastMatchEnd = match.end;
  }

  if (lastMatchEnd < text.length) {
    spans.add(TextSpan(
      text: text.substring(lastMatchEnd),
      style: baseStyle,
    ));
  }

  return spans;
}

enum _MdBlockType { paragraph, heading, listItem, table, code, divider }

class _MdBlock {
  final _MdBlockType type;
  final List<String> lines;
  _MdBlock({required this.type, required this.lines});
}
