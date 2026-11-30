import 'package:flutter/material.dart';

import 'product_detail_service.dart';

/// A single chat message shown in [AiChatSheet].
class _ChatMessage {
  final String text;
  final bool isUser;
  _ChatMessage(this.text, {required this.isUser});
}

/// AI consult bottom sheet. Two modes:
///  - **Product consult** ([barcode] provided): answers are grounded in the
///    product's nutrient data + the user's recorded illnesses.
///  - **General nutrition chat** ([barcode] null): grounded in the user's
///    profile + recent 7-day consumption.
class AiChatSheet extends StatefulWidget {
  final String? barcode;
  final String title;
  final String subtitle;

  const AiChatSheet({
    super.key,
    this.barcode,
    this.title = 'مشاوره هوشمند سالمینا',
    this.subtitle = '',
  });

  /// Product-scoped consult.
  const AiChatSheet.forProduct({
    super.key,
    required String barcode,
    required String productName,
  })  : barcode = barcode,
        title = 'مشاوره هوشمند سالمینا',
        subtitle = productName;

  /// General nutrition chat (no product context).
  const AiChatSheet.general({super.key})
      : barcode = null,
        title = 'مشاوره تغذیه سالمینا',
        subtitle = 'پاسخ‌های شخصی‌سازی‌شده بر اساس پروفایل شما';

  @override
  State<AiChatSheet> createState() => _AiChatSheetState();
}

class _AiChatSheetState extends State<AiChatSheet> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _loading = false;

  static const _productSuggestions = [
    'این محصول برای قند خون من مناسب هست؟',
    'چرا رتبه‌اش پایینه؟',
    'یه جای سالم‌تر پیشنهاد بده',
    'چقدر در روز می‌تونم بخورم؟',
    'برای کاهش وزن مناسبه؟',
  ];

  static const _generalSuggestions = [
    'برای کاهش وزن چه تغییری در غذام بدم؟',
    'یه برنامه غذایی سالم پیشنهاد بده',
    'قند خونم بالاست، چه کنم؟',
    'چه میان وعده های سالمی پیشنهاد میدی؟',
    'چرا احساس خستگی می‌کنم؟',
  ];

  List<String> get _suggestions =>
      widget.barcode == null ? _generalSuggestions : _productSuggestions;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _loading) return;

    setState(() {
      _messages.add(_ChatMessage(trimmed, isUser: true));
      _loading = true;
    });
    _input.clear();
    _scrollToBottom();

    try {
      final history = _messages
          .where((m) => !m.isUser || m.text != trimmed)
          .map((m) => {'role': m.isUser ? 'user' : 'assistant', 'content': m.text})
          .toList();

      final reply = widget.barcode == null
          ? await ProductDetailService.nutritionChat(
              message: trimmed,
              history: history,
            )
          : await ProductDetailService.productConsult(
              barcode: widget.barcode!,
              message: trimmed,
              history: history,
            );

      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(reply, isUser: false));
        _loading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(
          'متاسفم، الان نمی‌تونم پاسخ بدم. کمی بعد دوباره تلاش کنید.',
          isUser: false,
        ));
        _loading = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final keyboardInset = mediaQuery.viewInsets.bottom;
    // Fit the sheet into the space above the keyboard so the input stays visible.
    final maxHeight = mediaQuery.size.height - keyboardInset;
    final sheetHeight =
        (mediaQuery.size.height * 0.82).clamp(280.0, maxHeight);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: Container(
          height: sheetHeight,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              _buildHeader(),
              const Divider(height: 1, color: Color(0xFFE8EBEF)),
              Expanded(child: _buildMessageList()),
              // Free vertical space for the input while the keyboard is open.
              if (_messages.isEmpty && keyboardInset == 0) _buildSuggestions(),
              if (keyboardInset == 0) _buildDisclaimer(),
              _buildInputBar(mediaQuery),
              // Bottom safe padding only when keyboard is closed; when open,
              // AnimatedPadding already lifts the whole sheet.
              SizedBox(
                height: keyboardInset > 0 ? 0 : mediaQuery.padding.bottom,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF018A08).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome,
                color: Color(0xFF018A08), size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF232A34),
                  ),
                ),
                if (widget.subtitle.isNotEmpty)
                  Text(
                    widget.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF657381),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF657381)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (_messages.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final tight = constraints.maxHeight < 140;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(tight ? 12 : 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.support_agent,
                        size: tight ? 36 : 56,
                        color: const Color(0xFF018A08).withOpacity(0.4),
                      ),
                      SizedBox(height: tight ? 8 : 12),
                      Text(
                        widget.barcode == null
                            ? 'سلام! هر سوال تغذیه‌ای داری بپرس؛ پاسخ‌ها رو بر اساس پروفایل و مصرف اخیرت می‌دم.'
                            : 'سلام! درباره این محصول هر سوالی داری بپرس.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 14, color: Color(0xFF657381)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      itemCount: _messages.length + (_loading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _loading) {
          return _buildTypingBubble();
        }
        final m = _messages[index];
        return _buildBubble(m);
      },
    );
  }

  Widget _buildBubble(_ChatMessage m) {
    final isUser = m.isUser;
    return Align(
      alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF018A08).withOpacity(0.12)
              : const Color(0xFFF2F4F7),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 4 : 14),
            bottomRight: Radius.circular(isUser ? 14 : 4),
          ),
        ),
        child: Text(
          m.text,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: isUser ? const Color(0xFF015B05) : const Color(0xFF232A34),
          ),
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Color(0xFFF2F4F7),
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFF9AA6B2),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: _suggestions
            .map((s) => ActionChip(
                  label: Text(s, style: const TextStyle(fontSize: 12)),
                  backgroundColor: const Color(0xFFF5F6F8),
                  side: const BorderSide(color: Color(0xFFE0E4E9)),
                  onPressed: () => _send(s),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(14, 4, 14, 6),
      child: Text(
        'این مشاوره هوشمند است و جایگزین نظر پزشک یا متخصص تغذیه نیست.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11, color: Color(0xFF9AA6B2)),
      ),
    );
  }

  Widget _buildInputBar(MediaQueryData mediaQuery) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                enabled: !_loading,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'سوالت رو بنویس...',
                  hintStyle: const TextStyle(
                      fontSize: 14, color: Color(0xFF9AA6B2)),
                  filled: true,
                  fillColor: const Color(0xFFF5F6F8),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF018A08),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _loading ? null : () => _send(_input.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
