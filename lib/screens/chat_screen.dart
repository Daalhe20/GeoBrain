import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../widgets/geo_ui.dart';

// ── Paleta GeoMemory ──────────────────────────────────────────────────────────
const _kBgDeep   = Color(0xFF07101E);
const _kBgCard   = Color(0xFF0D1C2E);
const _kBgInput  = Color(0xFF112240);
const _kBorder   = Color(0xFF1A3A5C);
const _kAccent   = Color(0xFF1A7FD4);
const _kAccentD  = Color(0xFF0D5EA0);
const _kYellow   = Color(0xFFFFC107);
// ─────────────────────────────────────────────────────────────────────────────

class ChatScreen extends StatefulWidget {
  final String friendUid;
  final String friendUsername;
  const ChatScreen({
    super.key,
    required this.friendUid,
    required this.friendUsername,
  });
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _db         = FirebaseFirestore.instance;
  final _auth       = AuthService();
  final _msgCtrl    = TextEditingController();
  final _scrollCtrl = ScrollController();
  late final String _myUid;
  late final String _chatId;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _myUid  = _auth.currentUser!.uid;
    final uids = [_myUid, widget.friendUid]..sort();
    _chatId = '${uids[0]}_${uids[1]}';
    _markAsRead();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _markAsRead() async {
    try {
      final snap = await _db
          .collection('chats').doc(_chatId)
          .collection('messages')
          .where('senderId', isEqualTo: widget.friendUid)
          .where('read', isEqualTo: false)
          .get();
      if (snap.docs.isEmpty) return;
      final batch = _db.batch();
      for (final d in snap.docs) {
        batch.update(d.reference, {'read': true});
      }
      await batch.commit();
    } catch (_) {}
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    _msgCtrl.clear();

    try {
      final chatRef = _db.collection('chats').doc(_chatId);
      await chatRef.set({
        'participants':  [_myUid, widget.friendUid],
        'lastMessage':   text,
        'lastTimestamp': FieldValue.serverTimestamp(),
        'lastSenderId':  _myUid,
      }, SetOptions(merge: true));

      await chatRef.collection('messages').add({
        'senderId':  _myUid,
        'text':      text,
        'timestamp': FieldValue.serverTimestamp(),
        'read':      false,
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut);
        }
      });
    } catch (e, stack) {
      debugPrint('❌ CHAT ERROR: $e');
      debugPrint('❌ STACK: $stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 6)));
      }
      _msgCtrl.text = text;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;

    return Scaffold(
      backgroundColor: _kBgDeep,
      body: GeoBackground(showCompass: false, child: SafeArea(
        bottom: false,
        child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: _kBgCard.withAlpha(230),
            border: Border(bottom: BorderSide(color: _kBorder))),
          child: Row(children: [
          GeoIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => Navigator.maybePop(context)),
          const SizedBox(width: 12),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [_kAccent, _kAccentD],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              boxShadow: [BoxShadow(
                  color: _kAccent.withAlpha(80), blurRadius: 8)]),
            child: Center(child: Text(
              widget.friendUsername.isNotEmpty
                  ? widget.friendUsername[0].toUpperCase() : '?',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold,
                  fontSize: 16)))),
          const SizedBox(width: 10),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.friendUsername,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.w900, fontSize: 16)),
            Row(children: [
              Container(width: 7, height: 7,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Colors.greenAccent)),
              const SizedBox(width: 5),
              Text(loc.chatOnline,
                  style: TextStyle(
                      color: Colors.greenAccent.withAlpha(200), fontSize: 11)),
            ]),
          ])),
          const Text('💬', style: TextStyle(fontSize: 20)),
        ])),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _db
                .collection('chats').doc(_chatId)
                .collection('messages')
                .orderBy('timestamp', descending: false)
                .snapshots(),
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child:
                    CircularProgressIndicator(color: _kAccent));
              }
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}',
                    style: const TextStyle(color: Colors.white54)));
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) return _buildEmpty();

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_scrollCtrl.hasClients) {
                  _scrollCtrl.animateTo(
                    _scrollCtrl.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut);
                }
              });
              _markAsRead();

              return ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 16),
                itemCount: docs.length,
                itemBuilder: (ctx, i) {
                  final data  = docs[i].data() as Map<String, dynamic>;
                  final isMe  = data['senderId'] == _myUid;
                  final text  = (data['text'] as String?) ?? '';
                  final ts    = data['timestamp'] as Timestamp?;
                  final read  = (data['read'] as bool?) ?? false;
                  final showDate = i == 0 || _isDifferentDay(
                      (docs[i-1].data() as Map)['timestamp'] as Timestamp?, ts);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showDate) _buildDateDivider(ts),
                      _buildBubble(text: text, isMe: isMe, ts: ts,
                          read: read, isLast: i == docs.length - 1),
                    ]);
                });
            }),
        ),
        _buildInput(),
      ]))),
    );
  }

  // ── Burbuja de mensaje ────────────────────────────────────────────────────
  Widget _buildBubble({
    required String text, required bool isMe,
    required Timestamp? ts, required bool read, required bool isLast,
  }) {
    final time = ts != null
        ? TimeOfDay.fromDateTime(ts.toDate()).format(context) : '';
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
            top: 3, bottom: 3,
            left: isMe ? 60 : 0, right: isMe ? 0 : 60),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? const LinearGradient(
              colors: [_kAccent, _kAccentD],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight) : null,
          color: isMe ? null : _kBgInput,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(18),
            topRight:    const Radius.circular(18),
            bottomLeft:  Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4  : 18)),
          border: isMe ? null : Border.all(color: _kBorder),
          boxShadow: [BoxShadow(
              color: (isMe ? _kAccent : Colors.black).withAlpha(40),
              blurRadius: 8, offset: const Offset(0, 3))]),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text, style: const TextStyle(
                color: Colors.white, fontSize: 14, height: 1.4)),
            const SizedBox(height: 4),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(time, style: TextStyle(
                  color: Colors.white.withAlpha(isMe ? 180 : 120),
                  fontSize: 10)),
              if (isMe) ...[
                const SizedBox(width: 4),
                Icon(
                  read ? Icons.done_all_rounded : Icons.done_rounded,
                  size: 13,
                  color: read ? _kYellow : Colors.white54),
              ],
            ]),
          ]),
      ));
  }

  // ── Divisor de fecha ──────────────────────────────────────────────────────
  Widget _buildDateDivider(Timestamp? ts) {
    if (ts == null) return const SizedBox.shrink();
    final loc  = context.read<LanguageProvider>().loc;
    final date = ts.toDate();
    final now  = DateTime.now();
    String label;
    if (date.year == now.year && date.month == now.month &&
        date.day == now.day) {
      label = loc.chatToday;
    } else if (date.year == now.year && date.month == now.month &&
        date.day == now.day - 1) {
      label = loc.chatYesterday;
    } else {
      label = '${date.day}/${date.month}/${date.year}';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Expanded(child: Divider(color: _kBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: _kBgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kBorder)),
            child: Text(label, style: TextStyle(
                color: Colors.white.withAlpha(120), fontSize: 11)))),
        Expanded(child: Divider(color: _kBorder)),
      ]));
  }

  // ── Estado vacío ──────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    final loc = context.read<LanguageProvider>().loc;
    return Center(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              _kAccent.withAlpha(40), Colors.transparent])),
          child: const Center(
            child: Text('💬', style: TextStyle(fontSize: 40)))),
        const SizedBox(height: 14),
        Text('${loc.chatSayHello} ${widget.friendUsername}!',
            style: const TextStyle(color: Colors.white,
                fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(loc.chatBeFirst,
            style: const TextStyle(color: Colors.white38, fontSize: 13)),
      ]));
  }

  // ── Input ─────────────────────────────────────────────────────────────────
  Widget _buildInput() {
    final loc = context.read<LanguageProvider>().loc;
    return Container(
      decoration: BoxDecoration(
        color: _kBgCard.withAlpha(235),
        border: Border(top: BorderSide(color: _kBorder))),
      padding: EdgeInsets.only(
        left: 12, right: 8, top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10),
      child: Row(children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: _kBgInput,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _kBorder)),
            child: Row(children: [
              const SizedBox(width: 16),
              Expanded(child: TextField(
                controller: _msgCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                maxLines: 4, minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                cursorColor: _kAccent,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: loc.chatHint,
                  hintStyle: TextStyle(
                      color: Colors.white.withAlpha(60), fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12)),
                onSubmitted: (_) => _send(),
              )),
              const SizedBox(width: 8),
            ])),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _sending ? null : _send,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 46, height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _sending
                    ? [Colors.white24, Colors.white12]
                    : [_kAccent, _kAccentD],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
              boxShadow: _sending ? null : [BoxShadow(
                  color: _kAccent.withAlpha(100),
                  blurRadius: 10, offset: const Offset(0, 4))]),
            child: _sending
                ? const Center(child: SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white)))
                : const Icon(Icons.send_rounded,
                    color: Colors.white, size: 20)),
        ),
      ]));
  }

  bool _isDifferentDay(Timestamp? a, Timestamp? b) {
    if (a == null || b == null) return false;
    final da = a.toDate(), db = b.toDate();
    return da.year != db.year || da.month != db.month || da.day != db.day;
  }
}