// lib/screens/shared/ai_chat_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../services/gemini_service.dart';

/// A role-aware AI chatbot screen powered by Google Gemini.
/// The system prompt adapts automatically based on the logged-in user's role,
/// providing contextual help to patients, hospital staff, insurance staff, and admins.
class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final GeminiService _geminiService = GeminiService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  final List<Map<String, String>> _history = [];

  bool _isTyping = false;
  bool _hasApiKey = false;
  bool _loadingKey = true;
  String _userRole = 'patient';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final role = context.read<AuthProvider>().currentRole ?? 'patient';
    final hasKey = await _geminiService.hasApiKey();
    setState(() {
      _userRole = role;
      _hasApiKey = hasKey;
      _loadingKey = false;
    });
    _addWelcomeMessage(role);
  }

  void _addWelcomeMessage(String role) {
    final messages = _welcomeMessages[role] ?? _welcomeMessages['patient']!;
    setState(() {
      _messages.add(_ChatMessage(
        text: messages['greeting']!,
        isUser: false,
        isWelcome: true,
      ));
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ─── Welcome Messages Per Role ───────────────────────────────────────────────

  static const Map<String, Map<String, String>> _welcomeMessages = {
    'patient': {
      'greeting':
          'Hello! I\'m your ClaimCare AI assistant 👋\n\nI can help you with:\n• How to submit a claim\n• Understanding claim status\n• Documents you need to provide\n• What to do if your claim is rejected\n\nHow can I help you today?',
    },
    'hospital': {
      'greeting':
          'Hello! I\'m your ClaimCare clinical coordination assistant 🏥\n\nI can help you with:\n• Claim verification procedures\n• Clinical notes and documentation requirements\n• Treatment record guidelines\n• Understanding claim statuses\n\nHow can I assist you?',
    },
    'insurance': {
      'greeting':
          'Hello! I\'m your ClaimCare claims analysis assistant 📋\n\nI can help you with:\n• Reviewing claim details and cost assessments\n• Standard treatment cost ranges in Pakistan\n• Drafting professional claim communications\n• Understanding insurance review workflows\n\nHow can I assist you?',
    },
    'admin': {
      'greeting':
          'Hello! I\'m your ClaimCare platform operations assistant ⚙️\n\nI can help you with:\n• User management and account setup\n• Interpreting platform statistics\n• Activity log analysis\n• Understanding the claim workflow\n\nHow can I assist you?',
    },
  };

  // ─── Quick Suggestions Per Role ─────────────────────────────────────────────

  List<String> get _quickSuggestions {
    switch (_userRole) {
      case 'patient':
        return [
          'How do I submit a claim?',
          'What documents do I need?',
          'Why was my claim rejected?',
          'How long does approval take?',
        ];
      case 'hospital':
        return [
          'What should I verify in a claim?',
          'What clinical documents are required?',
          'How do I write verification remarks?',
          'What happens after I verify a claim?',
        ];
      case 'insurance':
        return [
          'What are typical costs for appendectomy?',
          'How do I request additional documents?',
          'What are red flags in a claim?',
          'Draft a rejection reason for missing records',
        ];
      case 'admin':
        return [
          'How do I create a new hospital account?',
          'How do I block a user?',
          'What do activity logs track?',
          'How can I view all pending claims?',
        ];
      default:
        return ['How can you help me?'];
    }
  }

  // ─── Send Message ─────────────────────────────────────────────────────────────

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _inputController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: trimmed, isUser: true));
      _isTyping = true;
    });
    _scrollToBottom();

    // Add to history for context
    _history.add({'role': 'user', 'text': trimmed});

    final response = await _geminiService.sendMessage(
      role: _userRole,
      userMessage: trimmed,
      history: List.from(_history)..removeLast(), // exclude current message
    );

    if (!mounted) return;
    setState(() {
      _isTyping = false;
      if (response != null) {
        _messages.add(_ChatMessage(text: response, isUser: false));
        _history.add({'role': 'model', 'text': response});
      } else if (!_hasApiKey) {
        _messages.add(_ChatMessage(
          text:
              '⚠️ No API key configured. Please configure your Gemini API key in lib/core/constants/api_keys.dart',
          isUser: false,
          isError: true,
        ));
      } else {
        _messages.add(_ChatMessage(
          text: 'Sorry, I couldn\'t get a response. Please check your API key or internet connection.',
          isUser: false,
          isError: true,
        ));
      }
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ─── Role Display ─────────────────────────────────────────────────────────────

  String get _roleLabel {
    switch (_userRole) {
      case 'patient':
        return 'Patient Support';
      case 'hospital':
        return 'Hospital Assistant';
      case 'insurance':
        return 'Claims Analyst';
      case 'admin':
        return 'Admin Assistant';
      default:
        return 'AI Assistant';
    }
  }

  IconData get _roleIcon {
    switch (_userRole) {
      case 'patient':
        return Icons.personal_injury_outlined;
      case 'hospital':
        return Icons.local_hospital_outlined;
      case 'insurance':
        return Icons.verified_user_outlined;
      case 'admin':
        return Icons.admin_panel_settings_outlined;
      default:
        return Icons.smart_toy_outlined;
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_roleIcon, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Assistant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(_roleLabel,
                    style: const TextStyle(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          if (!_hasApiKey && !_loadingKey)
            IconButton(
              icon: const Icon(Icons.warning_amber_rounded, color: Colors.amber),
              tooltip: 'API key not configured',
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white70),
            tooltip: 'Clear chat',
            onPressed: () {
              setState(() {
                _messages.clear();
                _history.clear();
              });
              _addWelcomeMessage(_userRole);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // API Key Warning Banner
          if (!_hasApiKey && !_loadingKey)
            _buildApiKeyBanner(),

          // Messages List
          Expanded(
            child: _loadingKey
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return _buildTypingIndicator();
                      }
                      return _buildMessageBubble(_messages[index]);
                    },
                  ),
          ),

          // Quick Suggestions
          if (_messages.length <= 1)
            _buildQuickSuggestions(),

          // Input Area
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildApiKeyBanner() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/settings'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: AppColors.warning.withValues(alpha: 0.1),
        child: Row(
          children: [
            const Icon(Icons.vpn_key, color: AppColors.warning, size: 16),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'AI features require a Gemini API key. Tap to set up in Settings.',
                style: TextStyle(fontSize: 12, color: AppColors.warning),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppColors.warning, size: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage msg) {
    final isUser = msg.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            // AI Avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.primary
                    : msg.isError
                        ? AppColors.errorLight
                        : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                msg.text,
                style: TextStyle(
                  color: isUser
                      ? Colors.white
                      : msg.isError
                          ? AppColors.error
                          : AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            // User Avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.person, color: AppColors.primary, size: 18),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: _TypingDots(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSuggestions() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 6),
            child: Text('Quick questions', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickSuggestions.map((suggestion) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 6),
                  child: GestureDetector(
                    onTap: () => _sendMessage(suggestion),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        suggestion,
                        style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Type your question...',
                  hintStyle: const TextStyle(color: AppColors.textHint),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                onSubmitted: (v) => _sendMessage(v),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _sendMessage(_inputController.text),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: _isTyping
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Chat Message Model ──────────────────────────────────────────────────────

class _ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;
  final bool isWelcome;

  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    this.isWelcome = false,
  });
}

// ─── Typing Indicator Dots Animation ────────────────────────────────────────

class _TypingDots extends StatefulWidget {
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.25;
            final opacity =
                (1.0 - (((_controller.value - delay) % 1.0 + 1.0) % 1.0)).clamp(0.3, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Opacity(
                opacity: opacity,
                child: const CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
              ),
            );
          }),
        );
      },
    );
  }
}
