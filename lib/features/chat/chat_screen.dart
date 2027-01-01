import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/kyron_colors.dart';
import '../api/api_credential_store.dart';
import '../api/gemini_api_client.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.onConnectProvider,
    this.loadApiKey,
    this.generateReply,
  });

  final VoidCallback onConnectProvider;
  final Future<String?> Function()? loadApiKey;
  final Future<String> Function({
    required String apiKey,
    required List<GeminiChatTurn> history,
  })? generateReply;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

enum _MessageRole { user, assistant, system }

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.role,
    required this.createdAt,
  });

  final String text;
  final _MessageRole role;
  final DateTime createdAt;
}

class _ChatScreenState extends State<ChatScreen> {
  final _composer = TextEditingController();
  final _scrollController = ScrollController();
  final _credentialStore = ApiCredentialStore();
  final _gemini = GeminiApiClient();
  final List<_ChatMessage> _messages = <_ChatMessage>[];
  bool _sending = false;

  @override
  void dispose() {
    _composer.dispose();
    _scrollController.dispose();
    _gemini.close();
    super.dispose();
  }

  Future<void> _sendMessage([String? suggestedText]) async {
    if (_sending) return;
    final text = (suggestedText ?? _composer.text).trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(
        text: text,
        role: _MessageRole.user,
        createdAt: DateTime.now(),
      ));
      _composer.clear();
      _sending = true;
    });
    _scrollToBottom();

    try {
      final apiKey = widget.loadApiKey != null
          ? await widget.loadApiKey!()
          : await _credentialStore.readGeminiApiKey();

      if (apiKey == null || apiKey.trim().isEmpty) {
        _appendMessage(
          'Gemini provayderi ulanmagan. Haqiqiy AI javobini olish uchun API Manager bo‘limida ulanishni sozlang.',
          _MessageRole.system,
        );
        return;
      }

      final history = _messages
          .where((message) =>
              message.role == _MessageRole.user ||
              message.role == _MessageRole.assistant)
          .map((message) => GeminiChatTurn(
                role: message.role == _MessageRole.user ? 'user' : 'model',
                text: message.text,
              ))
          .toList(growable: false);

      final reply = widget.generateReply != null
          ? await widget.generateReply!(apiKey: apiKey, history: history)
          : await _gemini.generateReply(apiKey: apiKey, history: history);

      if (mounted) _appendMessage(reply, _MessageRole.assistant);
    } on GeminiApiException catch (error) {
      if (mounted) _appendMessage(error.message, _MessageRole.system);
    } catch (_) {
      if (mounted) {
        _appendMessage(
          'Internet yoki xavfsiz saqlash bilan bog‘liq xatolik. Ulanishni tekshirib, qayta urinib ko‘ring.',
          _MessageRole.system,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  void _appendMessage(String text, _MessageRole role) {
    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMessage(
        text: text,
        role: role,
        createdAt: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Matn nusxalandi')),
    );
  }

  Future<void> _clearConversation() async {
    if (_messages.isEmpty || _sending) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: C.raised,
        title: const Text('Suhbatni tozalash?'),
        content: const Text('Ushbu oynadagi xabarlar o‘chiriladi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tozalash'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(_messages.clear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMessages = _messages.isNotEmpty;
    return Column(
      children: [
        _ChatToolbar(
          messageCount: _messages.length,
          isSending: _sending,
          onClear: _clearConversation,
          onConnect: widget.onConnectProvider,
        ),
        Expanded(
          child: hasMessages ? _buildMessages() : _buildWelcome(),
        ),
        _Composer(
          controller: _composer,
          isSending: _sending,
          onSend: _sendMessage,
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.deep.withValues(alpha: .28),
                  border: Border.all(color: C.violet.withValues(alpha: .48)),
                  boxShadow: [
                    BoxShadow(
                      color: C.violet.withValues(alpha: .12),
                      blurRadius: 32,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 32,
                  color: Color(0xFFD9B8FF),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Nimani birgalikda bajaramiz?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vazifani yozing. Ulangan cloud model javobni bevosita chatga qaytaradi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: C.muted, fontSize: 11, height: 1.55),
              ),
              const SizedBox(height: 22),
              const _ProviderNotice(),
              const SizedBox(height: 19),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'BOSHLASH UCHUN',
                  style: TextStyle(
                    color: C.muted.withValues(alpha: .9),
                    fontSize: 8,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 9),
              _PromptTile(
                icon: Icons.travel_explore_rounded,
                title: 'Mavzuni tadqiq qil',
                subtitle: 'Mavzuni tushuntirish va tahlil',
                onTap: () => _sendMessage('Quyidagi mavzuni tahlil qil: '),
              ),
              _PromptTile(
                icon: Icons.code_rounded,
                title: 'Kod yozishda yordam ber',
                subtitle: 'Reja, kod va testlarni ishlab chiqish',
                onTap: () => _sendMessage('Quyidagi vazifa uchun kod yoz: '),
              ),
              _PromptTile(
                icon: Icons.account_tree_rounded,
                title: 'Jarayonni rejalashtir',
                subtitle: 'Bosqichlar va ruxsatlar',
                onTap: () => _sendMessage('Quyidagi jarayon uchun reja tuz: '),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 24),
      itemCount: _messages.length + (_sending ? 1 : 0),
      itemBuilder: (context, index) {
        if (_sending && index == _messages.length) {
          return const _ThinkingIndicator();
        }
        final message = _messages[index];
        final isUser = message.role == _MessageRole.user;
        final isAssistant = message.role == _MessageRole.assistant;
        return Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .86,
            ),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(13, 11, 10, 9),
            decoration: BoxDecoration(
              color: isUser
                  ? C.deep.withValues(alpha: .34)
                  : isAssistant
                      ? C.surface
                      : C.amber.withValues(alpha: .07),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(17),
                topRight: const Radius.circular(17),
                bottomLeft: Radius.circular(isUser ? 17 : 5),
                bottomRight: Radius.circular(isUser ? 5 : 17),
              ),
              border: Border.all(
                color: isUser
                    ? C.violet.withValues(alpha: .34)
                    : isAssistant
                        ? C.border
                        : C.amber.withValues(alpha: .24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isUser
                          ? Icons.person_outline_rounded
                          : isAssistant
                              ? Icons.auto_awesome_rounded
                              : Icons.info_outline_rounded,
                      size: 13,
                      color: isUser
                          ? const Color(0xFFD9B8FF)
                          : isAssistant
                              ? const Color(0xFFB98BEA)
                              : C.amber,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isUser ? 'SIZ' : isAssistant ? 'KYRON AI' : 'TIZIM',
                      style: const TextStyle(
                        color: C.muted,
                        fontSize: 8,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _timeLabel(message.createdAt),
                      style: const TextStyle(color: C.muted, fontSize: 8),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SelectableText(
                  message.text,
                  style: const TextStyle(fontSize: 12, height: 1.6),
                ),
                const SizedBox(height: 5),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () => _copy(message.text),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.copy_rounded, size: 13, color: C.muted),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _timeLabel(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _ChatToolbar extends StatelessWidget {
  const _ChatToolbar({
    required this.messageCount,
    required this.isSending,
    required this.onClear,
    required this.onConnect,
  });

  final int messageCount;
  final bool isSending;
  final VoidCallback onClear;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border)),
      ),
      child: Row(
        children: [
          const _StatusDot(),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Chief Agent',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                Text(
                  isSending ? 'Gemini javob tayyorlamoqda…' : 'Cloud chat • Gemini adapter',
                  style: const TextStyle(fontSize: 9, color: C.muted),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: isSending ? null : onConnect,
            icon: const Icon(Icons.link_rounded, size: 14),
            label: const Text('API', style: TextStyle(fontSize: 10)),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFD5AFFF)),
          ),
          IconButton(
            tooltip: 'Suhbatni tozalash',
            onPressed: messageCount == 0 || isSending ? null : onClear,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: C.muted,
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: const BoxDecoration(
        color: C.surface,
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              _MiniTag(label: 'CHIEF AGENT'),
              SizedBox(width: 6),
              _MiniTag(label: 'CLOUD AI'),
              Spacer(),
              Text('Enter — yuborish',
                  style: TextStyle(color: C.muted, fontSize: 8)),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const _ComposerAction(
                icon: Icons.attach_file_rounded,
                tooltip: 'Fayl biriktirish keyingi bosqichda ulanadi',
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 5,
                  enabled: !isSending,
                  textInputAction: TextInputAction.send,
                  onSubmitted: onSend,
                  style: const TextStyle(fontSize: 12, height: 1.4),
                  decoration: InputDecoration(
                    hintText: 'KYRON’ga vazifa bering...',
                    hintStyle: const TextStyle(color: C.muted, fontSize: 11),
                    filled: true,
                    fillColor: C.bg,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: C.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: C.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: C.violet),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => IconButton.filled(
                  tooltip: isSending ? 'Javob kutilmoqda' : 'Xabar yuborish',
                  onPressed: isSending || value.text.trim().isEmpty
                      ? null
                      : () => onSend(value.text),
                  icon: isSending
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.arrow_upward_rounded, size: 19),
                  style: IconButton.styleFrom(
                    backgroundColor: C.violet,
                    disabledBackgroundColor: C.raised,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(44, 44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Text(
            'Javob to‘g‘ridan-to‘g‘ri tanlangan cloud provayderdan olinadi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: C.muted, fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _ThinkingIndicator extends StatelessWidget {
  const _ThinkingIndicator();

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.border),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                    strokeWidth: 1.8, color: Color(0xFFB98BEA)),
              ),
              SizedBox(width: 9),
              Text('KYRON javob tayyorlamoqda…',
                  style: TextStyle(color: C.muted, fontSize: 10)),
            ],
          ),
        ),
      );
}

class _ComposerAction extends StatelessWidget {
  const _ComposerAction({required this.icon, required this.tooltip});
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Container(
          width: 39,
          height: 43,
          decoration: BoxDecoration(
            color: C.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.border),
          ),
          child: Icon(icon, size: 17, color: C.muted),
        ),
      );
}

class _PromptTile extends StatelessWidget {
  const _PromptTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: C.surface,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: C.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: C.deep.withValues(alpha: .28),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 17, color: const Color(0xFFD5AFFF)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 10, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text(subtitle,
                            style: const TextStyle(
                                fontSize: 9, color: C.muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 11, color: C.muted),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ProviderNotice extends StatelessWidget {
  const _ProviderNotice();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: C.amber.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: C.amber.withValues(alpha: .2)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_outlined, color: C.amber, size: 16),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Haqiqiy javob olish uchun API Manager’da Gemini API kalitini ulang. Kalit telefonda shifrlangan holda saqlanadi.',
                style: TextStyle(
                    color: Color(0xFFD4C5AF), fontSize: 9, height: 1.5),
              ),
            ),
          ],
        ),
      );
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: C.violet.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: C.violet.withValues(alpha: .22)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFD4B0F2),
            fontSize: 7,
            letterSpacing: .6,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class _StatusDot extends StatelessWidget {
  const _StatusDot();

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(color: C.amber, shape: BoxShape.circle),
      );
}
