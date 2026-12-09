import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../models/chat_message.dart';
import '../../models/place.dart';
import '../../models/profile.dart';
import '../../services/chat_service.dart';
import '../../services/place_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/common.dart';
import '../map/places_map_screen.dart';

/// The AI Assistant screen (tab 3) - chat with "Nefertari".
///
/// 1. Load the old messages from the database.
/// 2. The user sends a question -> it appears at once (navy bubble).
/// 3. ChatService calls the "assistant" Edge Function -> the answer appears (white bubble).
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<String> _suggestions = [
    'Build a 3-day Cairo itinerary',
    'Best time to visit Luxor?',
    'Family-friendly Red Sea resorts',
  ];

  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isTyping = false; // Nefertari is "typing" (waiting for the server)

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // LOGIC
  // ---------------------------------------------------------------------------
  Future<void> _loadHistory() async {
    try {
      await PlaceService.instance.fetchPlaces(); // needed for "View on map"
      final history = await ChatService.instance.fetchHistory();
      setState(() => _messages = history);
      _scrollToBottom();
    } catch (_) {
      if (mounted) showMessage(context, 'Could not load the conversation.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _send(String text) async {
    final String question = text.trim();
    if (question.isEmpty || _isTyping) return;

    // Show the user's message immediately (temporary id = -1).
    setState(() {
      _messages.add(ChatMessage(id: -1, isUser: true, content: question, placeIds: const [], createdAt: DateTime.now()));
      _isTyping = true;
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      final ChatMessage reply = await ChatService.instance.sendMessage(question);
      setState(() => _messages.add(reply));
    } catch (e) {
      if (mounted) showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isTyping = false);
      _scrollToBottom();
    }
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

  void _openMap(List<int> placeIds) {
    final List<Place> places = placeIds
        .map((id) => PlaceService.instance.findById(id))
        .whereType<Place>() // skip ids that were not found
        .toList();
    if (places.isEmpty) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PlacesMapScreen(title: 'Nefertari\'s picks', places: places)));
  }

  Future<void> _showMenu() async {
    final bool? clear = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined, color: AppColors.red),
                title: Text('Clear conversation', style: AppTextStyles.itemTitle.copyWith(color: AppColors.red)),
                onTap: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (clear == true) {
      await ChatService.instance.clearHistory();
      setState(() => _messages = []);
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.beige,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _isLoading ? const LoadingView() : _buildMessages()),
          _buildInputBar(),
        ],
      ),
    );
  }

  /// Robot avatar + "Nefertari" + "AI Travel Assistant · Online" + menu.
  Widget _buildHeader() {
    return Container(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.smart_toy_outlined, size: 22, color: AppColors.gold),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nefertari', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navy)),
                    SizedBox(height: 2),
                    Text('AI Travel Assistant · Online', style: AppTextStyles.tiny),
                  ],
                ),
              ),
              CircleIconButton(icon: Icons.menu_rounded, onTap: _showMenu),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        const Center(child: Text('TODAY', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.textGrey))),
        const SizedBox(height: 14),

        // Greeting (always first)
        ValueListenableBuilder<Profile?>(
          valueListenable: ProfileService.instance.profile,
          builder: (context, profile, _) => _BotBubble(
            text: "Marhaban, ${profile?.firstName ?? 'Traveler'}! I'm Nefertari, your Egypt travel companion. "
                'How can I help you explore today?',
          ),
        ),
        const SizedBox(height: 12),

        // Suggestions
        Padding(
          padding: const EdgeInsets.only(left: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TRY ASKING', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: AppColors.textGrey)),
              const SizedBox(height: 8),
              for (final suggestion in _suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () => _send(suggestion),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE6D8BE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(suggestion, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.chipText)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 13, color: AppColors.navy),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Conversation
        for (final message in _messages)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: message.isUser
                ? _UserBubble(text: message.content)
                : _BotBubble(
                    text: message.content,
                    onViewMap: message.placeIds.isEmpty ? null : () => _openMap(message.placeIds),
                  ),
          ),

        if (_isTyping) const _BotBubble(text: 'Nefertari is typing…'),
      ],
    );
  }

  /// Camera icon + text field + gold send button.
  Widget _buildInputBar() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => showMessage(context, 'Photo questions are coming soon. Please type your question.'),
            icon: const Icon(Icons.photo_camera_outlined, size: 20, color: AppColors.textGrey),
          ),
          Expanded(
            child: TextField(
              controller: _inputController,
              onSubmitted: _send,
              textInputAction: TextInputAction.send,
              style: AppTextStyles.input.copyWith(fontWeight: FontWeight.w500),
              cursorColor: AppColors.gold,
              decoration: const InputDecoration(
                hintText: 'Ask about Egypt…',
                hintStyle: AppTextStyles.searchHint,
                border: InputBorder.none,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _send(_inputController.text),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.send_outlined, size: 18, color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}

/// Navy bubble on the right.
class _UserBubble extends StatelessWidget {
  final String text;

  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(14),
            bottomLeft: Radius.circular(14),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Text(text, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.white)),
      ),
    );
  }
}

/// Gold sparkle avatar + white bubble on the left.
/// Text between **double stars** is shown in bold.
class _BotBubble extends StatelessWidget {
  final String text;
  final VoidCallback? onViewMap;

  const _BotBubble({required this.text, this.onViewMap});

  /// "Visit the **Great Sphinx** now" -> [normal, bold, normal]
  List<TextSpan> _parseBold(String input) {
    final List<TextSpan> spans = [];
    final List<String> parts = input.split('**');
    for (int i = 0; i < parts.length; i++) {
      spans.add(TextSpan(
        text: parts[i],
        style: TextStyle(fontWeight: i.isOdd ? FontWeight.w800 : FontWeight.w500), // odd parts were inside **
      ));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(7)),
          child: const Icon(Icons.auto_awesome, size: 14, color: AppColors.navy),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 270),
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontFamily: 'Manrope', fontSize: 11.5, height: 1.55, color: AppColors.navy),
                    children: _parseBold(text),
                  ),
                ),
                if (onViewMap != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onViewMap,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('View on map', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.navy)),
                        SizedBox(width: 6),
                        Icon(Icons.location_on_outlined, size: 14, color: AppColors.gold),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
