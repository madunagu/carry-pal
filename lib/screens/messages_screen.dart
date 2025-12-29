import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_image.dart';

class Message {
  final String id;
  final String driverName;
  final String? driverImageUrl;
  final String message;
  final DateTime timestamp;
  final bool isFromDriver;

  Message({
    required this.id,
    required this.driverName,
    this.driverImageUrl,
    required this.message,
    required this.timestamp,
    required this.isFromDriver,
  });
}

class MessagesScreen extends StatefulWidget {
  final String? driverName;
  final String? driverImageUrl;
  final String? parcelId;

  const MessagesScreen({
    super.key,
    this.driverName,
    this.driverImageUrl,
    this.parcelId,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final List<Message> _messages = [
    Message(
      id: '1',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'Hello! I\'m on my way to pick up your parcel. ETA: 15 minutes.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isFromDriver: true,
    ),
    Message(
      id: '2',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'I\'ve picked up your parcel and I\'m heading to the delivery location now.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isFromDriver: true,
    ),
    Message(
      id: '3',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'Thanks for the update!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      isFromDriver: false,
    ),
    Message(
      id: '4',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'I\'ve arrived at the delivery location. Please let me know if you\'re available.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      isFromDriver: true,
    ),
  ];

  final String _currentDriverName = 'Mike Driver';
  final String? _currentDriverImageUrl = null;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      _messages.add(
        Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          driverName: _currentDriverName,
          driverImageUrl: _currentDriverImageUrl,
          message: _messageController.text.trim(),
          timestamp: DateTime.now(),
          isFromDriver: false,
        ),
      );
    });

    _messageController.clear();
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

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ProfileImage(
              imageUrl: widget.driverImageUrl ?? _currentDriverImageUrl,
              initials: (widget.driverName ?? _currentDriverName)
                  .substring(0, 2)
                  .toUpperCase(),
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.driverName ?? _currentDriverName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'Delivery Driver',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isDriver = message.isFromDriver;

                return Align(
                  alignment: isDriver ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Row(
                      mainAxisAlignment:
                          isDriver ? MainAxisAlignment.start : MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isDriver) ...[
                          ProfileImage(
                            imageUrl: message.driverImageUrl,
                            initials: message.driverName.substring(0, 2).toUpperCase(),
                            size: 32,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Column(
                            crossAxisAlignment: isDriver
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isDriver
                                      ? AppTheme.background
                                      : AppTheme.primaryGreen,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  message.message,
                                  style: TextStyle(
                                    color: isDriver
                                        ? AppTheme.textPrimary
                                        : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTime(message.timestamp),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (!isDriver) ...[
                          const SizedBox(width: 8),
                          ProfileImage(
                            imageUrl: null,
                            initials: 'ME',
                            size: 32,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Message Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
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
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send),
                    color: AppTheme.primaryGreen,
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                      padding: const EdgeInsets.all(12),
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

