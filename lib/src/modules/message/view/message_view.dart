import 'package:intl/intl.dart';
import 'package:room_mates/src/modules/message/controller/message_controller.dart';
import 'package:room_mates/src/modules/message/internal.dart';

import '/src/src.dart';

class MessageUserView extends ConsumerStatefulWidget {
  const MessageUserView({super.key});

  @override
  ConsumerState<MessageUserView> createState() => _MessageUserViewState();
}

class _MessageUserViewState extends ConsumerState<MessageUserView> {
  late Future<List<UserModel>> _users;

  @override
  void initState() {
    super.initState();
    _users = _loadUsers();
  }

  Future<List<UserModel>> _loadUsers() async {
    final currentId =
        ref.read(authControllerProvider.notifier).userId as String;
    final users =
        await ref.read(userProviderController.notifier).fetchAllUsers();
    return users.where((user) => user.id != currentId).toList();
  }

  Future<void> _refresh() async {
    _users = _loadUsers();
    setState(() {});
    await _users;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _users,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppShimmer(itemCount: 5, compact: true);
          }
          if (snapshot.hasError) {
            return _EmptyState(
              icon: Icons.error_outline,
              message: 'Unable to load users.',
              action: TextButton(
                onPressed: _refresh,
                child: const Text('Retry'),
              ),
            );
          }
          final users = snapshot.data ?? const <UserModel>[];
          if (users.isEmpty) {
            return const _EmptyState(
              icon: Icons.people_outline,
              message: 'No other users are available to message.',
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: _UserAvatar(user: user),
                  title: Text(user.name.isEmpty ? 'Unnamed user' : user.name),
                  subtitle: Text(user.email),
                  trailing: const Icon(Icons.chevron_right),
                  onTap:
                      () => context.push(RouterConstants.chatView, extra: user),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ChatterScreen extends ConsumerStatefulWidget {
  final UserModel receivedUser;
  const ChatterScreen({required this.receivedUser, super.key});

  @override
  ConsumerState<ChatterScreen> createState() => _ChatterScreenState();
}

class _ChatterScreenState extends ConsumerState<ChatterScreen> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isSending = false;

  String get _currentUserId =>
      ref.read(authControllerProvider.notifier).userId as String;

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final receiverId = widget.receivedUser.id;
    final text = _textController.text.trim();
    if (_isSending ||
        text.isEmpty ||
        receiverId == null ||
        receiverId.isEmpty) {
      return;
    }

    setState(() => _isSending = true);
    final sent = await ref
        .read(messageControllerProvider.notifier)
        .sendMessage(
          MessageModel(
            chatId: MessageModel.conversationId(_currentUserId, receiverId),
            message: text,
            senderId: _currentUserId,
            receiverId: receiverId,
            sentOn: DateTime.now(),
          ),
        );
    if (!mounted) return;
    setState(() => _isSending = false);
    if (sent) {
      _textController.clear();
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final receiverId = widget.receivedUser.id;
    if (_currentUserId.isEmpty || receiverId == null || receiverId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('This chat is unavailable.')),
      );
    }
    final chatId = MessageModel.conversationId(_currentUserId, receiverId);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            _UserAvatar(user: widget.receivedUser, radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.receivedUser.name.isEmpty
                    ? 'Chat'
                    : widget.receivedUser.name,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _ChatMessages(
                chatId: chatId,
                currentUserId: _currentUserId,
              ),
            ),
            _MessageComposer(
              controller: _textController,
              focusNode: _focusNode,
              isSending: _isSending,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessages extends ConsumerStatefulWidget {
  final String chatId;
  final String currentUserId;
  const _ChatMessages({required this.chatId, required this.currentUserId});

  @override
  ConsumerState<_ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends ConsumerState<_ChatMessages> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNeeded);
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  _init() {
    ref.read(messageControllerProvider.notifier).loadInitial(widget.chatId);
  }

  @override
  void didUpdateWidget(covariant _ChatMessages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatId != widget.chatId) {
      ref.read(messageControllerProvider.notifier).loadInitial(widget.chatId);
    }
  }

  void _loadMoreWhenNeeded() {
    // With reverse: true, older messages are at the maximum scroll extent.
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(messageControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreWhenNeeded)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messageControllerProvider);
    final controller = ref.read(messageControllerProvider.notifier);

    if (controller.isInitialLoading && messages.isEmpty) {
      return const AppShimmer(itemCount: 4, compact: true);
    }
    if (messages.isEmpty) {
      return const _EmptyState(
        icon: Icons.chat_bubble_outline,
        message: 'Start the conversation.',
      );
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.all(12),
      itemCount: messages.length + (controller.hasMore ? 1 : 0),
      itemBuilder: (_, index) {
        if (index == messages.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child:
                  controller.isLoadingMore
                      ? const AppShimmerCircle()
                      : const SizedBox.shrink(),
            ),
          );
        }
        final message = messages[index];
        return MessageBubble(
          message: message,
          isMine: message.senderId == widget.currentUserId,
        );
      },
    );
  }
}

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;
  const MessageBubble({super.key, required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    final timestamp =
        message.sentOn == null
            ? 'Sending...'
            : DateFormat('EEE, h:mm a').format(message.sentOn!);
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 300),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMine ? AppColorConstants.primaryColor : Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  topLeft: isMine ? Radius.circular(50) : Radius.circular(0),
                  bottomRight: Radius.circular(50),
                  topRight: isMine ? Radius.circular(0) : Radius.circular(50),
                ),
              ),
              child: Text(
                message.message,
                style: TextStyle(color: isMine ? Colors.white : Colors.black87),
              ),
            ),
            const SizedBox(height: 4),
            Text(timestamp, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSending;
  final VoidCallback onSend;
  const _MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.isSending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => onSend(),
            decoration: const InputDecoration(
              hintText: 'Type a message',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: 'Send message',
          onPressed: isSending ? null : onSend,
          icon:
              isSending
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: AppShimmerCircle(size: 18),
                  )
                  : const Icon(Icons.send),
        ),
      ],
    ),
  );
}

class _UserAvatar extends StatelessWidget {
  final UserModel user;
  final double radius;
  const _UserAvatar({required this.user, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    final name = user.name.trim();
    final imageUrl = user.avatarUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColorConstants.actionColor,
      foregroundImage:
          imageUrl?.isNotEmpty == true ? NetworkImage(imageUrl!) : null,
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final Widget? action;
  const _EmptyState({required this.icon, required this.message, this.action});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 42, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        if (action != null) action!,
      ],
    ),
  );
}
