import 'dart:async';

import '../internal.dart';
import '/src/src.dart';

final messageControllerProvider =
    StateNotifierProvider<MessageController, List<MessageModel>>((ref) {
      return MessageController();
    });

class MessageController extends StateNotifier<List<MessageModel>> {
  MessageController() : super(const []);

  static const int pageSize = 25;

  final CollectionReference<Map<String, dynamic>> messageRef = FirebaseFirestore
      .instance
      .collection(DbConstants.messages);

  DocumentSnapshot<Map<String, dynamic>>? _lastDocument;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _latestMessagesSub;
  String? _activeChatId;
  bool isInitialLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;

  /// Fetches only the most-recent page and replaces the previous chat state.
  Future<void> loadInitial(String chatId) async {
    if (isInitialLoading) return;

    await _latestMessagesSub?.cancel();
    _latestMessagesSub = null;
    _activeChatId = chatId;
    _lastDocument = null;
    hasMore = true;
    isInitialLoading = true;
    state = const [];

    try {
      await _loadPage();
      _listenToLatestMessages(chatId);
    } catch (e) {
      toast('Unable to load messages. Please try again.');
    } finally {
      isInitialLoading = false;
    }
  }

  /// Appends one older page. Calling this after [hasMore] is false does nothing.
  Future<void> loadMore() async {
    if (_activeChatId == null ||
        !hasMore ||
        isInitialLoading ||
        isLoadingMore) {
      return;
    }

    isLoadingMore = true;
    try {
      await _loadPage();
    } catch (e) {
      toast('Unable to load older messages. Please try again.');
    } finally {
      isLoadingMore = false;
    }
  }

  Future<void> _loadPage() async {
    try {
      Query<Map<String, dynamic>> query = messageRef
          .where('chatId', isEqualTo: _activeChatId)
          .orderBy('sentOn', descending: true)
          .limit(pageSize);

      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      if (snapshot.docs.isEmpty) {
        hasMore = false;
        return;
      }

      _lastDocument = snapshot.docs.last;
      hasMore = snapshot.docs.length == pageSize;

      final page =
          snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
              .toList();

      final existingIds = state.map((message) => message.id).toSet();

      state = [
        ...state,
        ...page.where((message) => !existingIds.contains(message.id)),
      ];
    } catch (e, stackTrace) {
      print("❌ _loadPage ERROR: $e");
      print("❌ STACKTRACE: $stackTrace");
    }
  }

  /// Streams only the latest page, preserving already-paginated older messages.
  void _listenToLatestMessages(String chatId) {
    _latestMessagesSub = messageRef
        .where('chatId', isEqualTo: chatId)
        .orderBy('sentOn', descending: true)
        .limit(pageSize)
        .snapshots()
        .listen(
          (snapshot) {
            if (_activeChatId != chatId) return;

            final latestMessages = snapshot.docs
                .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
                .toList();
            final latestIds = latestMessages.map((message) => message.id).toSet();
            final olderLoadedMessages = state.where(
              (message) => !latestIds.contains(message.id),
            );
            state = [...latestMessages, ...olderLoadedMessages];
          },
          onError: (_) {},
        );
  }

  Future<bool> sendMessage(MessageModel message) async {
    try {
      final text = message.message.trim();
      if (text.isEmpty) return false;

      final savedMessage = message.copyWith(message: text);
      final docRef = await messageRef.add(savedMessage.toMap());
      // The current page stays in memory; do not re-fetch the whole chat.
      if (_activeChatId == savedMessage.chatId) {
        state = [savedMessage.copyWith(id: docRef.id), ...state];
      }
      return true;
    } catch (e) {
      toast('Failed to send message. Please try again.');
      return false;
    }
  }

  @override
  void dispose() {
    _latestMessagesSub?.cancel();
    super.dispose();
  }
}
