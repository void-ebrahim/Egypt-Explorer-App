import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_text_styles.dart';
import '../../../models/chat_message.dart';
import '../../../models/profile.dart';
import '../../../widgets/common.dart';

class ChatHeader extends StatelessWidget {
  final VoidCallback onOpenMenu;

  const ChatHeader({super.key, required this.onOpenMenu});

  @override
  Widget build(BuildContext context) {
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
                    decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.smart_toy_outlined,
                        size: 22, color: AppColors.gold),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nefertari',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy)),
                    const SizedBox(height: 2),
                    Text('AI Travel Assistant · Online'.tr(context),
                        style: AppTextStyles.tiny),
                  ],
                ),
              ),
              CircleIconButton(icon: Icons.menu_rounded, onTap: onOpenMenu),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatConversationList extends StatelessWidget {
  static const List<String> suggestions = [
    'Build a 3-day Cairo itinerary',
    'Best time to visit Luxor?',
    'Family-friendly Red Sea resorts',
  ];

  final ScrollController scrollController;
  final List<ChatMessage> messages;
  final bool isTyping;
  final ValueListenable<Profile?> profile;
  final ValueChanged<String> onSuggestionSelected;
  final ValueChanged<List<int>> onViewMap;

  const ChatConversationList({
    super.key,
    required this.scrollController,
    required this.messages,
    required this.isTyping,
    required this.profile,
    required this.onSuggestionSelected,
    required this.onViewMap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        Center(
            child: Text('TODAY'.tr(context),
                style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.textGrey))),
        const SizedBox(height: 14),
        ValueListenableBuilder<Profile?>(
          valueListenable: profile,
          builder: (context, value, _) => BotChatBubble(
            text:
                "Marhaban, ${value?.firstName ?? 'Traveler'}! I'm Nefertari, your Egypt travel companion. "
                'How can I help you explore today?',
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TRY ASKING'.tr(context),
                  style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: AppColors.textGrey)),
              const SizedBox(height: 8),
              for (final suggestion in suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () => onSuggestionSelected(suggestion),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE6D8BE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(suggestion.tr(context),
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.chipText)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward,
                              size: 13, color: AppColors.navy),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final message in messages)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: message.isUser
                ? UserChatBubble(text: message.content)
                : BotChatBubble(
                    text: message.content,
                    onViewMap: message.placeIds.isEmpty
                        ? null
                        : () => onViewMap(message.placeIds),
                  ),
          ),
        if (isTyping) BotChatBubble(text: 'Nefertari is typing…'.tr(context)),
      ],
    );
  }
}

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSend;
  final VoidCallback onPhotoQuestion;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onPhotoQuestion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: onPhotoQuestion,
            icon: const Icon(Icons.photo_camera_outlined,
                size: 20, color: AppColors.textGrey),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: onSend,
              textInputAction: TextInputAction.send,
              style: AppTextStyles.input.copyWith(fontWeight: FontWeight.w500),
              cursorColor: AppColors.gold,
              decoration: InputDecoration(
                hintText: 'Ask about Egypt…'.tr(context),
                hintStyle: AppTextStyles.searchHint,
                border: InputBorder.none,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => onSend(controller.text),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.send_outlined,
                  size: 18, color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}

class UserChatBubble extends StatelessWidget {
  final String text;

  const UserChatBubble({super.key, required this.text});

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
        child: Text(text,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.white)),
      ),
    );
  }
}

class BotChatBubble extends StatelessWidget {
  final String text;
  final VoidCallback? onViewMap;

  const BotChatBubble({super.key, required this.text, this.onViewMap});

  List<TextSpan> _parseBold(String input) {
    final spans = <TextSpan>[];
    final parts = input.split('**');
    for (int index = 0; index < parts.length; index++) {
      spans.add(TextSpan(
        text: parts[index],
        style: TextStyle(
            fontWeight: index.isOdd ? FontWeight.w800 : FontWeight.w500),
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
          decoration: BoxDecoration(
              color: AppColors.gold, borderRadius: BorderRadius.circular(7)),
          child:
              const Icon(Icons.auto_awesome, size: 14, color: AppColors.navy),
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
                    style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5,
                        height: 1.55,
                        color: AppColors.navy),
                    children: _parseBold(text),
                  ),
                ),
                if (onViewMap != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onViewMap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('View on map'.tr(context),
                            style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy)),
                        const SizedBox(width: 6),
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.gold),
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
