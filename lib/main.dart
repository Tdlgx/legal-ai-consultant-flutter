import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'app_theme.dart';

// 👑 Глобал түвшинд Theme өөрчлөлтийг сонсох Notifier
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const LegalConsultantApp());
}

class LegalConsultantApp extends StatelessWidget {
  const LegalConsultantApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder нь themeNotifier-ийг өөрчлөгдөх бүрт апп-ыг шинэчилнэ
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'Хуулийн AI Зөвлөх',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode, // Dark эсвэл Light-ийг энд шийднэ
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ChatPage(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Нүүр'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'AI Чат'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Тохиргоо'),
        ],
      ),
    );
  }
}

// --- 1. HOME ДЭЛГЭЦ ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Хуулийн AI Зөвлөх'),
        actions: [
          // Дээд буланд байрлах Theme солих хурдан товчлуур ☀️ / 🌙
          IconButton(
            icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round_outlined),
            onPressed: () {
              themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text('Сайн байна уу? 👋', style: AppTheme.getDisplayLarge(isDark)),
            const SizedBox(height: 8),
            Text('Танд эрх зүйн туслалцаа хэрэгтэй үед туслахад бэлэн.', style: AppTheme.getBodyStyle(isDark)),
            const SizedBox(height: 30),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.getCardDecoration(isDark).copyWith(
                gradient: isDark ? null : LinearGradient(colors: [Colors.purple.shade50, Colors.white]),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.gavel_rounded, color: AppTheme.accentColor, size: 28),
                      const SizedBox(width: 10),
                      Text('Үндсэн хууль болон бусад...', style: AppTheme.getHeadingMedium(isDark)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Монгол Улсын хууль тогтоомжийн хүрээнд хиймэл оюун ухаанаас хурдан шуурхай зөвлөгөө аваарай.', 
                    style: AppTheme.getBodyStyle(isDark).copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text('Түгээмэл асуултууд', style: AppTheme.getHeadingMedium(isDark)),
            const SizedBox(height: 12),
            _buildQuickQuestionCard(context, 'Ажилтан ажлаас чөлөөлөгдөх журам ямар байдаг вэ?', isDark),
            _buildQuickQuestionCard(context, 'Гэрээний үүргээ биелүүлээгүй тохиолдолд яах вэ?', isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickQuestionCard(BuildContext context, String text, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      width: double.infinity,
      decoration: AppTheme.getCardDecoration(isDark),
      child: ListTile(
        title: Text(text, style: AppTheme.getBodyStyle(isDark).copyWith(fontSize: 14)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white30),
        onTap: () {},
      ),
    );
  }
}

// --- 2. CHAT ДЭЛГЭЦ ---
class ChatPage extends StatefulWidget {
  const ChatPage({Key? key}) : super(key: key);

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({"sender": "user", "text": text});
      _isLoading = true;
    });
    _scrollToBottom();
    _controller.clear();

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/ask'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"question": text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => _messages.add({"sender": "ai", "text": data["answer"]}));
      } else {
        setState(() => _messages.add({"sender": "ai", "text": "Сервер дээр алдаа гарлаа."}));
      }
    } catch (e) {
      setState(() => _messages.add({"sender": "ai", "text": "Сервертэй холбогдож чадсангүй."}));
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Зөвлөх')),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: FadeInAnimation(
                      duration: const Duration(milliseconds: 800),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.gavel_outlined, size: 48, color: isDark ? Colors.white24 : Colors.black26),
                          const SizedBox(height: 16),
                          Text('Танд ямар хуулийн асуулт байна?', style: AppTheme.getHintStyle(isDark)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg["sender"] == "user";
                      
                      return FadeInAnimation(
                        duration: const Duration(milliseconds: 450),
                        child: Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            decoration: BoxDecoration(
                              color: isUser 
                                  ? (isDark ? AppTheme.darkUserBubble : AppTheme.lightUserBubble)
                                  : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
                              border: Border.all(
                                color: isUser ? AppTheme.accentColor.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.03),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isUser ? 16 : 4),
                                bottomRight: Radius.circular(isUser ? 4 : 16),
                              ),
                            ),
                            child: Text(msg["text"], style: AppTheme.getBodyStyle(isDark)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.only(left: 24, bottom: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const LoadingDots(),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24, top: 8),
            child: Container(
              decoration: AppTheme.getInputDecoration(isDark),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: AppTheme.getBodyStyle(isDark),
                      cursorColor: AppTheme.accentColor,
                      decoration: InputDecoration(
                        hintText: "Асуултаа энд бичнэ үү...",
                        hintStyle: AppTheme.getHintStyle(isDark),
                        border: InputBorder.none,
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _sendMessage(_controller.text),
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_upward_rounded, color: isDark ? Colors.white : Colors.black, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- 3. ТОХИРГОО ДЭЛГЭЦ ---
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Тохиргоо')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: AppTheme.getCardDecoration(isDark),
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Хэрэглэгчийн бүртгэл'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            ),
          ),
          const SizedBox(height: 12),
          
          // Тохиргоо хэсэг дэх Switch товчлуур
          Container(
            decoration: AppTheme.getCardDecoration(isDark),
            child: ListTile(
              leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: AppTheme.accentColor),
              title: const Text('Харанхуй горим'),
              trailing: Switch(
                value: isDark,
                activeColor: AppTheme.accentColor,
                onChanged: (value) {
                  themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Анимаци үүсгэгч классууд хэвээр үлдэнэ...
class FadeInAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  const FadeInAnimation({Key? key, required this.child, required this.duration}) : super(key: key);

  @override
  _FadeInAnimationState createState() => _FadeInAnimationState();
}

class _FadeInAnimationState extends State<FadeInAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: widget.duration);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}

class LoadingDots extends StatefulWidget {
  const LoadingDots({Key? key}) : super(key: key);

  @override
  _LoadingDotsState createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return ScaleTransition(
          scale: DelayTween(begin: 0.4, end: 1.0, delay: index * 0.2).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.6), shape: BoxShape.circle),
          ),
        );
      }),
    );
  }
}

class DelayTween extends Tween<double> {
  final double delay;
  DelayTween({double? begin, double? end, required this.delay}) : super(begin: begin, end: end);

  @override
  double lerp(double t) {
    return super.lerp((t - delay).clamp(0.0, 1.0));
  }
}