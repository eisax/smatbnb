import 'dart:io';
import 'dart:typed_data';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:smatbnb/modules/chat_new/model.dart';
import 'package:smatbnb/modules/chat_optimisation/registerar.dart';
import 'package:smatbnb/modules/chat_optimisation/ai_chat_repository.dart';
import 'package:smatbnb/utils/hive_utils.dart';

class AiChatState extends Equatable {
  const AiChatState({
    this.isSendingUser = false,
    this.isThinking = false,
    this.error,
  });

  final bool isSendingUser;
  final bool isThinking;
  final String? error;

  AiChatState copyWith({bool? isSendingUser, bool? isThinking, String? error}) =>
      AiChatState(
        isSendingUser: isSendingUser ?? this.isSendingUser,
        isThinking: isThinking ?? this.isThinking,
        error: error,
      );

  @override
  List<Object?> get props => [isSendingUser, isThinking, error];
}

class AiChatCubit extends Cubit<AiChatState> {
  AiChatCubit(this._repo) : super(const AiChatState());

  final AiChatRepository _repo;

  Future<void> loadHistory({required String propertyId}) async {
    final cached = _repo.loadHistory(propertyId: propertyId);
    if (cached.isNotEmpty) {
      ChatMessageHandler.fillMessages(cached);
    }
  }

  Future<void> sendMessage({
    required String text,
    required String propertyId,
    required String receiverId,
    File? attachment,
  }) async {
    if (text.trim().isEmpty) return;

    emit(state.copyWith(isSendingUser: true, isThinking: false, error: null));

    // local echo: text and/or image
    ChatMessageHandler.handle();
    ChatMessage userMsg;
    if (attachment != null) {
      userMsg = ChatMessage(
        message: text,
        file: attachment.path,
        audio: '',
        isSentByMe: true,
        id: DateTime.now().toIso8601String(),
        senderId: HiveUtils.getUserId().toString(),
        receiverId: receiverId,
        propertyId: propertyId,
        chatMessageType: 'image',
        date: DateTime.now().toIso8601String(),
        isSentNow: true,
      );
    } else {
      userMsg = ChatMessage(
        message: text,
        file: null,
        audio: '',
        isSentByMe: true,
        id: DateTime.now().toIso8601String(),
        senderId: HiveUtils.getUserId().toString(),
        receiverId: receiverId,
        propertyId: propertyId,
        chatMessageType: 'text',
        date: DateTime.now().toIso8601String(),
        isSentNow: true,
      );
    }
    ChatMessageHandler.add(userMsg);
    await _repo.appendToCache(userMsg);
    ChatMessageHandler.refreshMessages();
    print("tets---1-----tes");

    emit(state.copyWith(isSendingUser: false, isThinking: true));

    try {
      List<Uint8List>? imgs;
      if (attachment != null) {
        final bytes = await attachment.readAsBytes();
        imgs = [bytes];
      }
      final result = await _repo.generateAiReply(
        userText: text,
        propertyId: propertyId,
        imageBytes: imgs,
      );
      // Add AI text message
      ChatMessageHandler.add(result.aiMessage);
      await _repo.appendToCache(result.aiMessage);

      // Render top matching properties as image + summary text messages
      final top = result.matched.take(3).toList();
      for (final p in top) {
        // Prefer titleImage; fallback to first gallery image if available
        String? img = p.titleImage;
        if ((img == null || img.isEmpty) && (p.gallery != null && p.gallery!.isNotEmpty)) {
          final first = p.gallery!.first;
          try {
            // Gallery may be a typed model with an image field
            // ignore: avoid_dynamic_calls
            img = (first as dynamic).image?.toString();
          } catch (_) {
            // Best effort
          }
        }
        if (img != null && img.isNotEmpty) {
          ChatMessageHandler.add(
            ChatMessage(
              id: DateTime.now().toIso8601String(),
              message: null,
              file: img,
              audio: '',
              isSentByMe: false,
              senderId: 'ai',
              receiverId: HiveUtils.getUserId().toString(),
              propertyId: propertyId,
              chatMessageType: 'image',
              date: DateTime.now().toIso8601String(),
              isSentNow: true,
            ),
          );
        }
        final summary = [
          p.title ?? '',
          if ((p.price ?? '').isNotEmpty) p.price!,
          if ((p.address ?? '').isNotEmpty) p.address!
          else if ((p.city ?? '').isNotEmpty) p.city!,
        ].where((e) => e.isNotEmpty).join(' — ');
        if (summary.isNotEmpty) {
          ChatMessageHandler.add(
            ChatMessage(
              id: DateTime.now().toIso8601String(),
              message: summary,
              file: null,
              audio: '',
              isSentByMe: false,
              senderId: 'ai',
              receiverId: HiveUtils.getUserId().toString(),
              propertyId: propertyId,
              chatMessageType: 'text',
              date: DateTime.now().toIso8601String(),
              isSentNow: true,
            ),
          );
        }
      }

      ChatMessageHandler.refreshMessages();
      emit(state.copyWith(isThinking: false));
    } catch (e) {
      emit(state.copyWith(isThinking: false, error: e.toString()));
    }
  }
}
