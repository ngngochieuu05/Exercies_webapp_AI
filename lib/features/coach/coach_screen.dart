import 'package:material_ui/material_ui.dart';

import '../../core/a2ui/a2ui.dart';
import '../../core/locale_mode.dart';
import '../../core/theme.dart';
import '../../data/api_service.dart';

class Message {
  final bool isUser;
  final String text;
  final A2uiSurface? surface;
  Message(this.isUser, this.text, [this.surface]);
}

A2uiSurface? buildSurface(List<String>? msgs) {
  if (msgs == null) return null;
  final s = A2uiSurface();
  try {
    for (final m in msgs) {
      s.process(m);
    }
  } catch (_) {
    return null;
  }
  return s.hasRoot ? s : null;
}

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final ctrl = TextEditingController();
  final scroll = ScrollController();
  final messages = <Message>[]; // lời chào (messages[0]) thêm ở didChangeDependencies để theo ngôn ngữ
  bool _greeted = false;
  bool sending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Đổi ngôn ngữ: cập nhật lời chào nếu cuộc trò chuyện chưa bắt đầu.
    final greeting = Message(false, context.l10n.coachGreeting);
    if (!_greeted) {
      messages.add(greeting);
      _greeted = true;
    } else if (messages.length == 1) {
      messages[0] = greeting;
    }
  }

  void _toast(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> send() async {
    final text = ctrl.text;
    if (text.trim().isEmpty || sending) return;
    final l = context.l10n;
    ctrl.clear();
    setState(() {
      messages.add(Message(true, text));
      sending = true;
    });
    try {
      final (reply, a2ui) = await ApiService.sendChat(text);
      messages.add(Message(false, reply, buildSurface(a2ui)));
    } catch (e) {
      messages.add(Message(false, l.coachConnError('$e')));
    }
    if (!mounted) return;
    setState(() => sending = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
    });
  }

  Future<void> _onEvent(String name, Map<String, dynamic> ctx) async {
    if (name != 'complete_exercise') return;
    final l = context.l10n;
    try {
      await ApiService.postWorkout('${ctx['exerciseId'] ?? ''}');
      _toast(l.coachRecorded);
    } catch (e) {
      _toast(l.coachSaveFailed('$e'));
    }
  }

  Widget _bubble(Message m) {
    final cs = Theme.of(context).colorScheme;
    final u = m.isUser;
    return Column(
      crossAxisAlignment: u ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: u ? null : cs.surfaceContainerHighest,
            gradient: u
                ? LinearGradient(colors: context.fit.gradient)
                : null,
            border: u ? null : Border.all(color: context.fit.border),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(u ? 16 : 0),
              bottomRight: Radius.circular(u ? 0 : 16),
            ),
          ),
          child: Text(
            m.text,
            style: TextStyle(color: u ? context.fit.onGradient : context.fit.text),
          ),
        ),
        if (!u && m.surface != null) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: A2uiView(surface: m.surface!, onEvent: _onEvent),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.coachTitle)),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: scroll,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (_, i) => _bubble(messages[i]),
            ),
          ),
          Container(
            color: cs.surface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      enabled: !sending,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: context.l10n.messageHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: !sending && ctrl.text.trim().isNotEmpty
                        ? send
                        : null,
                    child: sending
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.onPrimary,
                            ),
                          )
                        : Text(context.l10n.send),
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
