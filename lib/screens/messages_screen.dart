import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_image.dart';
import '../data/mock_data.dart';
import '../models/parcel.dart';

class Message {
  final String id;
  final String driverName;
  final String? driverImageUrl;
  final String message;
  final DateTime timestamp;
  final bool isFromDriver;
  final String? parcelId;

  Message({
    required this.id,
    required this.driverName,
    this.driverImageUrl,
    required this.message,
    required this.timestamp,
    required this.isFromDriver,
    this.parcelId,
  });
}

class Conversation {
  final String driverId;
  final String driverName;
  final String? driverImageUrl;
  final String? parcelId;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool hasPackageInTransit;

  Conversation({
    required this.driverId,
    required this.driverName,
    this.driverImageUrl,
    this.parcelId,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.hasPackageInTransit = false,
  });
}

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late List<Conversation> _conversations;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  void _loadConversations() {
    // Create conversations from parcels that have drivers assigned
    final parcelsWithDrivers = MockData.mockParcels
        .where((parcel) => parcel.driverName != null)
        .toList();

    _conversations = parcelsWithDrivers.map((parcel) {
      final hasPackageInTransit = parcel.status == ParcelStatus.inTransit ||
                                  parcel.status == ParcelStatus.pickedUp;

      return Conversation(
        driverId: parcel.driverId ?? 'unknown',
        driverName: parcel.driverName ?? 'Unknown Driver',
        driverImageUrl: parcel.driverImageUrl,
        parcelId: parcel.id,
        lastMessage: _getLastMessageForParcel(parcel),
        lastMessageTime: parcel.createdAt,
        unreadCount: hasPackageInTransit ? 1 : 0,
        hasPackageInTransit: hasPackageInTransit,
      );
    }).toList();

    // Add some additional conversations for demo
    _conversations.addAll([
      Conversation(
        driverId: 'driver_1',
        driverName: 'Sarah Johnson',
        driverImageUrl: null,
        parcelId: null,
        lastMessage: 'Your parcel has been delivered successfully!',
        lastMessageTime: DateTime.now().subtract(const Duration(days: 2)),
        unreadCount: 0,
        hasPackageInTransit: false,
      ),
      Conversation(
        driverId: 'driver_2',
        driverName: 'Tom Wilson',
        driverImageUrl: null,
        parcelId: null,
        lastMessage: 'Package is out for delivery',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 5)),
        unreadCount: 0,
        hasPackageInTransit: false,
      ),
    ]);
  }

  String _getLastMessageForParcel(Parcel parcel) {
    switch (parcel.status) {
      case ParcelStatus.pending:
        return 'Your parcel is being prepared for pickup.';
      case ParcelStatus.batched:
        return 'Your parcel has been batched with others for efficient delivery.';
      case ParcelStatus.pickedUp:
        return 'I\'ve picked up your parcel and I\'m on my way!';
      case ParcelStatus.inTransit:
        return 'Your parcel is now in transit to the delivery address.';
      case ParcelStatus.delivered:
        return 'Your parcel has been delivered successfully!';
      case ParcelStatus.delayed:
        return 'There\'s a slight delay with your delivery.';
      default:
        return 'Your parcel is being processed.';
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _openConversation(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          driverName: conversation.driverName,
          driverImageUrl: conversation.driverImageUrl,
          parcelId: conversation.parcelId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Messages',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
        ),
        centerTitle: true,
      ),
      body: _conversations.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.message_outlined,
                    size: 64,
                    color: AppTheme.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No messages yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Messages from your delivery drivers will appear here',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _conversations.length,
              itemBuilder: (context, index) {
                final conversation = _conversations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _openConversation(conversation),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Driver Avatar
                          Stack(
                            children: [
                              ProfileImage(
                                imageUrl: conversation.driverImageUrl,
                                initials: conversation.driverName
                                    .split(' ')
                                    .map((name) => name[0])
                                    .take(2)
                                    .join('')
                                    .toUpperCase(),
                                size: 50,
                              ),
                              if (conversation.hasPackageInTransit)
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryOrange,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.local_shipping,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          // Message Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        conversation.driverName,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      _formatTime(conversation.lastMessageTime),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    if (conversation.hasPackageInTransit)
                                      Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryOrange.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'In Transit',
                                          style: TextStyle(
                                            color: AppTheme.primaryOrange,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        conversation.lastMessage,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              color: AppTheme.textSecondary,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Unread indicator
                          if (conversation.unreadCount > 0)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String? driverName;
  final String? driverImageUrl;
  final String? parcelId;

  const ChatScreen({
    super.key,
    this.driverName,
    this.driverImageUrl,
    this.parcelId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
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
      parcelId: null,
    ),
    Message(
      id: '2',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'I\'ve picked up your parcel and I\'m heading to the delivery location now.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isFromDriver: true,
      parcelId: null,
    ),
    Message(
      id: '3',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'Thanks for the update!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      isFromDriver: false,
      parcelId: null,
    ),
    Message(
      id: '4',
      driverName: 'Mike Driver',
      driverImageUrl: null,
      message: 'I\'ve arrived at the delivery location. Please let me know if you\'re available.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      isFromDriver: true,
      parcelId: null,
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
          parcelId: widget.parcelId,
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
                                      : AppTheme.primaryOrange,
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
                    color: AppTheme.primaryOrange,
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange.withOpacity(0.1),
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

