// ignore_for_file: deprecated_member_use

import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:smatbnb/data/helper/filter.dart';
import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/modules/chat_new/model.dart';
import 'package:smatbnb/modules/chat_optimisation/registerar.dart';

class AiChatRepository {
  const AiChatRepository();

  String get _systemInstruction =>
      "You are SmatBNB's AI assistant for property seekers in Harare, Zimbabwe. "
      'Only answer questions related to renting or buying properties in Harare, '
      'including availability, pricing, locations, neighborhoods, amenities, viewing, '
      'and SmatBNB procedures. If the user asks about anything unrelated, refuse briefly '
      'and redirect back to Harare property search. Keep answers concise and helpful.';

  Future<void> appendToCache(ChatMessage message) async {
    await HiveUtils.aiChatAppend(
      userId: HiveUtils.getUserId().toString(),
      propertyId: message.propertyId ?? '',
      messageJson: message.toJson(),
    );
  }

  List<ChatMessage> loadHistory({required String propertyId}) {
    final uid = HiveUtils.getUserId()?.toString() ?? '';
    if (uid.isEmpty) return const <ChatMessage>[];
    final cached = HiveUtils.aiChatGet(userId: uid, propertyId: propertyId);
    return cached.map(ChatMessage.fromJson).toList();
  }

  Future<AiReplyResult> generateAiReply({
    required String userText,
    required String propertyId,
    List<Uint8List>? imageBytes,
  }) async {
    // Build context from cache and current ChatMessageHandler (last 10)
    final all = ChatMessageHandler.getMessages();
    final relevant = all.where((m) =>
        m.propertyId == propertyId &&
        (m.senderId == HiveUtils.getUserId().toString() ||
            m.receiverId == HiveUtils.getUserId().toString())).toList();
    final recent = relevant.length > 10
        ? relevant.sublist(relevant.length - 10)
        : relevant;

    final history = <Content>[]
    ..add(Content(role: 'user', parts: [Part.text(_systemInstruction)]));
    for (final m in recent) {
      final role = (m.isSentByMe == true) ? 'user' : 'model';
      final text = (m.message?.isNotEmpty == true)
          ? m.message!
          : (m.file?.isNotEmpty == true)
              ? '[${m.chatMessageType.toUpperCase()}] ${m.file}'
              : (m.audio?.isNotEmpty == true)
                  ? '[AUDIO] ${m.audio}'
                  : '';
      if (text.isNotEmpty) {
        history.add(Content(role: role, parts: [Part.text(text)]));
      }
    }
    history.add(Content(role: 'user', parts: [Part.text(userText)]));

    String aiText = '';
    if (imageBytes != null && imageBytes.isNotEmpty) {
      final resp = await Gemini.instance.textAndImage(
        text: '$_systemInstruction\n\n$userText',
        images: imageBytes,
      );
      aiText = resp?.output ?? '';
    } else {
      final response = await Gemini.instance.chat(history);
      aiText = response?.output ?? '';
    }
    // Ground responses on actual app properties using app search with filters
    final repo = PropertyRepository();
    final filter = _buildFilters(userText);
    final search = await repo.searchProperty(
      _extractQuery(userText),
      offset: 0,
      filter: filter,
    );
    final properties = search.modelList;

    // If there are results, prepend a concise summary tailored to user request
    if (properties.isNotEmpty) {
      final top = properties.take(3).toList();
      final summaryLines = top.map((p) {
        final price = p.price ?? '';
        final title = p.title ?? '';
        final addr = (p.address ?? p.city ?? '').trim();
        return '• $title — $price${addr.isNotEmpty ? ' — $addr' : ''}';
      }).join('\n');
      const header = 'Here are some matching options in Harare on SmatBNB:';
      final tail = properties.length > 3
          ? '\n…and ${properties.length - 3} more. Refine with budget, beds, area, or neighborhood.'
          : '';
      aiText = [if (aiText.trim().isEmpty) null else aiText.trim(), header, summaryLines, tail]
          .where((e) => e != null && e.toString().isNotEmpty)
          .join('\n\n');
    }

    final aiMessage = ChatMessage(
      id: DateTime.now().toIso8601String(),
      message: aiText,
      senderId: 'ai',
      receiverId: HiveUtils.getUserId().toString(),
      propertyId: propertyId,
      chatMessageType: 'text',
      date: DateTime.now().toIso8601String(),
      isSentByMe: false,
      isSentNow: true,
    );

    return AiReplyResult(
      aiMessage: aiMessage,
      matched: properties,
    );
  }

  FilterApply _buildFilters(String text) {
    final f = FilterApply();
    final lower = text.toLowerCase();

    final savedCity = personalizedInterestSettings.city.trim();
    final city = savedCity.isNotEmpty ? savedCity : 'Harare';
    f.addOrUpdate(LocationFilter(city: city));

    var typeSetFromText = false;
    if (lower.contains('rent') || lower.contains('to rent') || lower.contains('for rent')) {
      f.addOrUpdate(PropertyTypeFilter('1'));
      typeSetFromText = true;
    } else if (lower.contains('buy') || lower.contains('purchase') || lower.contains('for sale') || lower.contains('sale')) {
      f.addOrUpdate(PropertyTypeFilter('0'));
      typeSetFromText = true;
    }
    if (!typeSetFromText) {
      // If saved propertyType contains a single clear preference, apply it
      final savedTypes = personalizedInterestSettings.propertyType;
      if (savedTypes.length == 1) {
        final t = savedTypes.first;
        if (t == 0 || t == 1) {
          f.addOrUpdate(PropertyTypeFilter(t.toString()));
        }
      }
    }

    // Budget parsing: detect numbers; support "under/below", "over/above", "between X and Y"
    final nums = RegExp(r'(\d[\d,\.]{2,})').allMatches(lower).map((m) => m.group(1)!).toList();
    double? n1;
    double? n2;
    double? toNumber(String s) {
      return double.tryParse(s.replaceAll(',', ''));
    }
    if (nums.isNotEmpty) {
      n1 = toNumber(nums[0]);
      if (nums.length > 1) n2 = toNumber(nums[1]!);
    }
    String? min;
    String? max;
    if (n1 != null && n2 != null) {
      min = n1 <= n2 ? n1.toStringAsFixed(0) : n2.toStringAsFixed(0);
      max = n1 > n2 ? n1.toStringAsFixed(0) : n2.toStringAsFixed(0);
    } else if (n1 != null) {
      if (lower.contains('under') || lower.contains('below') || lower.contains('less than')) {
        max = n1.toStringAsFixed(0);
      } else if (lower.contains('over') || lower.contains('above') || lower.contains('more than')) {
        min = n1.toStringAsFixed(0);
      } else {
        // Single value: treat as max to be safe
        max = n1.toStringAsFixed(0);
      }
    }
    if (min != null || max != null) {
      f.addOrUpdate(MinMaxBudget(min: min, max: max));
    }

    // If user text didn't specify budget, use saved personalized price range
    if (min == null && max == null) {
      final pr = personalizedInterestSettings.priceRange;
      if (pr.length == 2) {
        final savedMin = pr[0].toStringAsFixed(0);
        final savedMax = pr[1].toStringAsFixed(0);
        f.addOrUpdate(MinMaxBudget(min: savedMin, max: savedMax));
      }
    }

    return f;
  }

  // Extract a simple query: try to keep neighborhood keywords while skipping numeric-only strings
  String _extractQuery(String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return '';
    return cleaned;
  }
}

class AiReplyResult {
  AiReplyResult({required this.aiMessage, required this.matched});
  final ChatMessage aiMessage;
  final List<PropertyModel> matched;
}
