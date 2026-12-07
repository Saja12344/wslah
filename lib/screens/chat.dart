import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'contracts.dart';

// ───────────────────────── قائمة المحادثات ─────────────────────────

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final ids = app.chats.keys.where((k) => app.chats[k]!.isNotEmpty).toList();
        return ListView(
          padding: EdgeInsets.only(bottom: bottomGap(context)),
          children: [
            const HeroHeader(
              color: W.lavender,
              doodles: Doodles.onLavender,
              eyebrow: 'المحادثات',
              title: 'تفاوض واتفق داخل وصلة',
              subtitle: 'كل تواصل مع الفنان محفوظ هنا، ومنه تحرّر العقد.',
            ),
            const SizedBox(height: 18),
            if (ids.isEmpty)
              const EmptyState(Icons.chat_bubble_rounded, 'لا توجد محادثات', 'ابدأ محادثة من ملف أي فنان.'),
            for (final (i, id) in ids.indexed)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Reveal(
                  index: i,
                  child: Builder(
                    builder: (context) {
                      final a = app.artistById(id);
                      final last = app.chats[id]!.last;
                      final typing = app.typing.contains(id);
                      return WCard(
                        onTap: () => push(context, ChatScreen(a)),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Avatar(a.name, size: 52),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.name, style: T.h3.copyWith(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  typing
                                      ? Text('يكتب الآن…', style: T.small.copyWith(color: W.teal))
                                      : Text(
                                          '${last.me ? 'أنت: ' : ''}${last.text}',
                                          style: T.small,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                ],
                              ),
                            ),
                            if (!last.me)
                              const Padding(
                                padding: EdgeInsetsDirectional.only(start: 8),
                                child: Doodle(Shape.dot, W.yellow, size: 14),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ───────────────────────── محادثة وتفاوض ─────────────────────────

class ChatScreen extends StatefulWidget {
  final Artist artist;
  final String? oppId;
  const ChatScreen(this.artist, {super.key, this.oppId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();

  void _send() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    _input.clear();
    app.sendMessage(widget.artist, t);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.artist;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        centerTitle: false,
        title: Row(
          children: [
            Avatar(a.name, size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.name, style: T.h3.copyWith(fontWeight: FontWeight.w700)),
                  Text('${a.specialty} · ${a.city}', style: T.small),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // الانتقال من التفاوض إلى تحرير العقد
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Reveal(
              child: WCard(
                color: W.yellow,
                layer: const Color(0xFFC0952C),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: () => push(context, ContractFormScreen(artist: a, opp: app.oppById(widget.oppId))),
                child: Row(
                  children: [
                    const Doodle(Shape.paperclip, W.purple, size: 34, angle: 0.4),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('اتفقتوا؟ حرّر العقد', style: T.h3.copyWith(fontWeight: FontWeight.w700)),
                          const Text('المدة، السعر، الموقع والتفاصيل', style: TextStyle(fontSize: 12.5, color: W.ink)),
                        ],
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(color: W.purple, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: app,
              builder: (context, _) {
                final msgs = app.thread(a);
                final typing = app.typing.contains(a.id);
                if (msgs.isEmpty && !typing) {
                  return const Center(
                    child: SingleChildScrollView(
                      child: EmptyState(
                        Icons.forum_rounded,
                        'ابدأ التفاوض',
                        'اتفقوا على تفاصيل العمل هنا، وبعدها حرّر العقد.',
                      ),
                    ),
                  );
                }
                final count = msgs.length + (typing ? 1 : 0);
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: count,
                  itemBuilder: (context, i) {
                    if (typing && i == 0) return const _TypingBubble();
                    final idx = msgs.length - 1 - (typing ? i - 1 : i);
                    return _Bubble(msgs[idx], key: ValueKey('m$idx'));
                  },
                );
              },
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(hintText: 'اكتب رسالتك…', fillColor: W.greySoft),
                      ),
                    ),
                    const SizedBox(width: 8),
                    RoundIconButton(Icons.send_rounded, onTap: _send, color: Colors.white, bg: W.purple, size: 52),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final Msg m;
  const _Bubble(this.m, {super.key});

  @override
  Widget build(BuildContext context) {
    final me = m.me;
    return Align(
      alignment: me ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        builder: (context, v, child) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: 0.85 + 0.15 * v,
            alignment: me ? AlignmentDirectional.bottomStart : AlignmentDirectional.bottomEnd,
            child: child,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.74),
          decoration: BoxDecoration(
            color: me ? W.purple : Colors.white,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(22),
              topEnd: const Radius.circular(22),
              bottomStart: Radius.circular(me ? 6 : 22),
              bottomEnd: Radius.circular(me ? 22 : 6),
            ),
          ),
          child: Text(m.text, style: T.body.copyWith(color: me ? Colors.white : W.ink)),
        ),
      ),
    );
  }
}

/// ثلاث نقاط تقفز بألوان الهوية.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const colors = [W.purple, W.teal, W.yellow];
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(22),
            topEnd: Radius.circular(22),
            bottomStart: Radius.circular(22),
            bottomEnd: Radius.circular(6),
          ),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Transform.translate(
                  offset: Offset(0, -6 * math.max(0, math.sin((_c.value - i * 0.18) * math.pi * 2))),
                  child: Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(color: colors[i], shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
