import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:faker/faker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../app_constant.dart';
import '../data_models.dart';
import '../auth_service.dart';

class ChatScreen extends StatefulWidget {
  final User chatPartner;
  const ChatScreen({super.key, required this.chatPartner});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Faker _faker = Faker();
  late String _currentUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      _currentUserId = authService.currentUser?.id ?? 'guest';
      _generateInitialMessages();
    });
  }
  
  void _generateInitialMessages() {
    setState(() {
      _messages.addAll([
        ChatMessage(
          id: const Uuid().v4(),
          text: 'Hey, how are you?',
          senderId: widget.chatPartner.id,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          isSentByMe: false,
        ),
        ChatMessage(
          id: const Uuid().v4(),
          text: 'I am good, thanks! How about you?',
          senderId: _currentUserId,
          createdAt: DateTime.now().subtract(const Duration(minutes: 4)),
          isSentByMe: true,
        ),
        ChatMessage(
          id: const Uuid().v4(),
          text: 'Doing great! Just working on some Flutter stuff.',
          senderId: widget.chatPartner.id,
          createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
          isSentByMe: false,
        ),
      ]);
    });
  }

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;
    
    final message = ChatMessage(
      id: const Uuid().v4(),
      text: _textController.text.trim(),
      senderId: _currentUserId,
      createdAt: DateTime.now(),
      isSentByMe: true,
    );

    setState(() {
      _messages.add(message);
    });

    _textController.clear();
    _scrollToBottom();

    // Simulate a reply after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      final reply = ChatMessage(
        id: const Uuid().v4(),
        text: _faker.lorem.sentence(),
        senderId: widget.chatPartner.id,
        createdAt: DateTime.now(),
        isSentByMe: false,
      );
      setState(() {
        _messages.add(reply);
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
         _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.chatPartner.avatarImage,
              radius: 20,
            ),
            const SizedBox(width: AppConstant.PADDING_MEDIUM),
            Text(widget.chatPartner.username),
          ],
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isSentByMe = message.isSentByMe;
    return Align(
      alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSentByMe ? AppConstant.PRIMARY_COLOR : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isSentByMe ? const Radius.circular(20) : Radius.zero,
            bottomRight: isSentByMe ? Radius.zero : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Text(
          message.text,
          style: TextStyle(
            color: isSentByMe ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_FULL),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_MEDIUM),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: AppConstant.PADDING_SMALL),
            IconButton(
              onPressed: _sendMessage,
              icon: const Icon(Icons.send_rounded, color: AppConstant.PRIMARY_COLOR),
              style: IconButton.styleFrom(
                backgroundColor: AppConstant.PRIMARY_COLOR.withOpacity(0.1),
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}