import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../models/chat_message.dart';
import '../../models/place.dart';
import '../../services/chat_service.dart';
import '../../services/place_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/common.dart';
import '../map/places_map_screen.dart';
import 'widgets/chat_sections.dart';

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
      if (!mounted) return;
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
      _messages.add(ChatMessage(
          id: -1,
          isUser: true,
          content: question,
          placeIds: const [],
          createdAt: DateTime.now()));
      _isTyping = true;
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      final ChatMessage reply =
          await ChatService.instance.sendMessage(question);
      if (!mounted) return;
      setState(() => _messages.add(reply));
    } catch (e) {
      if (mounted) {
        showMessage(context, e.toString().replaceFirst('Exception: ', ''));
      }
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
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => PlacesMapScreen(
                title: 'Nefertari\'s picks'.tr(context), places: places)));
  }

  Future<void> _showMenu() async {
    final bool? clear = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined,
                    color: AppColors.red),
                title: Text('Clear conversation'.tr(context),
                    style:
                        AppTextStyles.itemTitle.copyWith(color: AppColors.red)),
                onTap: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (clear == true) {
      await ChatService.instance.clearHistory();
      if (mounted) setState(() => _messages = []);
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
          ChatHeader(onOpenMenu: _showMenu),
          Expanded(
            child: _isLoading
                ? const LoadingView()
                : ChatConversationList(
                    scrollController: _scrollController,
                    messages: _messages,
                    isTyping: _isTyping,
                    profile: ProfileService.instance.profile,
                    onSuggestionSelected: _send,
                    onViewMap: _openMap,
                  ),
          ),
          ChatInputBar(
            controller: _inputController,
            onSend: _send,
            onPhotoQuestion: () => showMessage(
              context,
              'Photo questions are coming soon. Please type your question.'
                  .tr(context),
            ),
          ),
        ],
      ),
    );
  }
}
