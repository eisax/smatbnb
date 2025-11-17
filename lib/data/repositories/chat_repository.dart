import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:smatbnb/data/model/chat/chated_user_model.dart';
import 'package:smatbnb/data/model/data_output.dart';
import 'package:smatbnb/modules/chat_new/model.dart';
import 'package:smatbnb/modules/chat_optimisation/registerar.dart';
import 'package:smatbnb/utils/api.dart';
import 'package:smatbnb/utils/constant.dart';
import 'package:smatbnb/utils/hive_utils.dart';
import 'package:flutter/material.dart';

class ChatRepository {
  BuildContext? setContext0;

  Future<void> setContext(BuildContext context) async => setContext0 = context;

  Future<DataOutput<ChatedUser>> fetchChatList(int pageNumber) async {
    final response = await Api.get(
      url: Api.getChatList,
      queryParameters: {
        'page': pageNumber,
        'per_page': Constant.loadLimit,
      },
    );

    final dataList = response['data'];
    final list = dataList is List ? dataList : <dynamic>[];

    final modelList = list.map<ChatedUser>((e) {
      try {
        Map<String, dynamic> map;
        if (e is Map) {
          map = Map<String, dynamic>.from(e as Map);
        } else if (e is String) {
          final decoded = jsonDecode(e);
          map = decoded is Map
              ? Map<String, dynamic>.from(decoded as Map)
              : <String, dynamic>{};
        } else {
          map = <String, dynamic>{};
        }
        return ChatedUser.fromJson(map);
      } catch (_) {
        return ChatedUser();
      }
    }).toList();

    return DataOutput(
      total: int.parse(response['total_page']?.toString() ?? '0'),
      modelList: modelList,
    );
  }

  Future<DataOutput<ChatMessage>> getMessages({
    required int page,
    required int userId,
    required int propertyId,
  }) async {
    try {
      final response = await Api.get(
        url: Api.getMessages,
        queryParameters: {
          'user_id': userId,
          'property_id': propertyId,
          'page': page,
          'per_page': Constant.minChatMessages,
        },
      );

      // Check if data exists and has the expected structure
      final data = response['data'];
      final inner = data is Map ? data['data'] : null;
      final list = inner is List ? inner : <dynamic>[];
      if (list.isEmpty) {
        return DataOutput(total: 0, modelList: []);
      }

      final modelList = list.map<ChatMessage>((result) {
        try {
          Map<String, dynamic> resultMap;
          if (result is Map) {
            resultMap = Map<String, dynamic>.from(result as Map);
          } else if (result is String) {
            final decoded = jsonDecode(result);
            resultMap = decoded is Map
                ? Map<String, dynamic>.from(decoded as Map)
                : <String, dynamic>{};
          } else {
            resultMap = <String, dynamic>{};
          }

          // Creating model
          final chatMessageModel = ChatMessage.fromJson(resultMap);
          chatMessageModel.setIsSentByMe(
            value:
                HiveUtils.getUserId() == chatMessageModel.senderId.toString(),
          );
          chatMessageModel.isSentNow = false;
          chatMessageModel.date = resultMap['created_at']?.toString() ?? '';
          chatMessageModel.timeAgo = resultMap['time_ago']?.toString() ?? '';

          // Handle file attachments properly
          if (resultMap['file'] != null &&
              resultMap['file'].toString().isNotEmpty) {
            chatMessageModel.file = resultMap['file'].toString();

            // Set the chat message type based on file extension
            final fileUrl = resultMap['file'].toString();
            final fileExt = fileUrl.split('.').last.toLowerCase();

            // Check if there's also a text message
            if ((chatMessageModel.message ?? '').isNotEmpty) {
              chatMessageModel.chatMessageType = 'file_and_text';
            } else if (['jpg', 'jpeg', 'png', 'gif', 'webp']
                .contains(fileExt)) {
              // Override the API's chat_message_type for image files
              chatMessageModel.chatMessageType = 'image';
            } else if (['mp3', 'wav', 'ogg', 'm4a'].contains(fileExt)) {
              chatMessageModel.chatMessageType = 'audio';
            } else {
              chatMessageModel.chatMessageType = 'file';
            }
          }

          // Creating message widget with proper type handling
          final message = filterMessageType(chatMessageModel)
            ..propertyId = chatMessageModel.propertyId
            ..receiverId = chatMessageModel.receiverId
            ..senderId = chatMessageModel.senderId
            ..isSentNow = chatMessageModel.isSentNow
            ..message = chatMessageModel.message
            ..file = chatMessageModel.file
            ..timeAgo = chatMessageModel.timeAgo
            ..date = chatMessageModel.date
            ..chatMessageType = chatMessageModel.chatMessageType;

          return message;
        } catch (_) {
          // Return a minimal message in case of error to keep list resilient
          return ChatMessage()
            ..setIsSentByMe(value: true)
            ..isSentNow = false
            ..message = 'Error loading message';
        }
      }).toList();

      // Filter out any invalid messages (missing id)
      final validMessages =
          modelList.where((msg) => msg.id.isNotEmpty).toList();

      return DataOutput(
        total: int.parse(response['total_page']?.toString() ?? '0'),
        modelList: validMessages,
      );
    } catch (e) {
      // Return empty data on error
      return DataOutput(total: 0, modelList: []);
    }
  }

  Future<Map<String, dynamic>> sendMessage({
    required String senderId,
    required String recieverId,
    required String? message,
    required String proeprtyId,
    MultipartFile? audio,
    MultipartFile? attachment,
  }) async {
    final parameters = <String, dynamic>{
      'sender_id': senderId,
      'receiver_id': recieverId,
      'message': message,
      'property_id': proeprtyId,
      'file': attachment,
      'audio': audio,
    };
    if (message == null) {
      parameters.remove('message');
    }
    if (attachment == null) {
      parameters.remove('file');
    }
    if (audio == null) {
      parameters.remove('audio');
    }
    final map = await Api.post(
      url: Api.sendMessage,
      parameter: parameters,
    );

    return map;
  }

  Future<Map<String, dynamic>> blockUser({
    required String userId,
    required String reason,
  }) async {
    final parameters = <String, dynamic>{
      'to_user_id': userId,
      'to_admin': userId == '0' ? '1' : '0',
      'reason': reason,
    };
    if (userId != '0') {
      parameters.remove('to_admin');
    }
    final map = await Api.post(
      url: Api.blockUser,
      parameter: parameters,
    );

    return map;
  }

  Future<Map<String, dynamic>> unblockUser({
    required String userId,
  }) async {
    final parameters = <String, dynamic>{
      'to_user_id': userId,
      'to_admin': userId == '0' ? '1' : '0',
    };
    if (userId != '0') {
      parameters.remove('to_admin');
    }
    final map = await Api.post(
      url: Api.unblockUser,
      parameter: parameters,
    );

    return map;
  }
}
