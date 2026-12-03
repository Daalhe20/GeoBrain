import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_category.dart';
import '../services/auth_service.dart';
import '../services/duel_service.dart';
import '../services/language_provider.dart';
import '../services/app_localizations_extra.dart';
import '../widgets/geo_ui.dart';
import '../screens/trivia_screen.dart';
import 'chat_screen.dart';
import 'duel_lobby_screen.dart';

// ── Paleta GeoMemory ──────────────────────────────────────────────────────────
const _kBgDeep    = Color(0xFF07101E);
const _kBgCard    = Color(0xFF0D1C2E);
const _kBgInput   = Color(0xFF112240);
const _kBorder    = Color(0xFF1A3A5C);
const _kAccent    = Color(0xFF1A7FD4);
const _kAccentD   = Color(0xFF0D5EA0);
const _kYellow    = Color(0xFFFFC107);
const _kOrange    = Color(0xFFFF8F00);
const _kGreen     = Color(0xFF3DAA4A);
const _kChatBlue  = Color(0xFF42A5F5);
// ─────────────────────────────────────────────────────────────────────────────

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});
  @override State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen>
    with SingleTickerProviderStateMixin {
  final _auth       = AuthService();
  final _db         = FirebaseFirestore.instance;
  final _searchCtrl = TextEditingController();

  late TabController _tabCtrl;

  List<Map<String, dynamic>> _friends       = [];
  List<Map<String, dynamic>> _searchResults = [];
  Set<String> _friendUids      = {};
  Set<String> _pendingSent     = {};
  Set<String> _pendingReceived = {};

  bool   _loadingFriends = true;
  bool   _searching      = false;
  String _searchQuery    = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadFriends();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFriends() async {
    setState(() => _loadingFriends = true);
    final myDoc = await _db.collection('users')
        .doc(_auth.currentUser!.uid).get();
    final data = myDoc.data() ?? {};

    final friendUids   = List<String>.from(data['friends'] ?? []);
    final sentUids     = List<String>.from(data['friendRequestsSent'] ?? []);
    final receivedUids = List<String>.from(data['friendRequestsReceived'] ?? []);

    List<Map<String, dynamic>> friends = [];
    if (friendUids.isNotEmpty) {
      final snaps = await Future.wait(
          friendUids.map((uid) => _db.collection('users').doc(uid).get()));
      friends = snaps.where((s) => s.exists).map((s) => s.data()!).toList();
    }
    if (!mounted) return;
    setState(() {
      _friends         = friends;
      _friendUids      = friendUids.toSet();
      _pendingSent     = sentUids.toSet();
      _pendingReceived = receivedUids.toSet();
      _loadingFriends  = false;
    });
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() { _searchResults = []; _searchQuery = ''; });
      return;
    }
    setState(() { _searching = true; _searchQuery = query.trim(); });
    final me = _auth.currentUser!.uid;
    final q  = query.trim();
    final snap = await _db.collection('users')
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThan: '${q}z')
        .limit(15)
        .get();
    final results = snap.docs
        .map((d) => d.data())
        .where((d) => d['uid'] != null && d['username'] != null && d['uid'] != me)
        .toList();
    if (!mounted) return;
    setState(() { _searchResults = results; _searching = false; });
  }

  Future<void> _sendRequest(String toUid) async {
    final loc = context.read<LanguageProvider>().loc;
    final me  = _auth.currentUser!.uid;
    final b   = _db.batch();
    b.update(_db.collection('users').doc(me),
        { 'friendRequestsSent': FieldValue.arrayUnion([toUid]) });
    b.update(_db.collection('users').doc(toUid),
        { 'friendRequestsReceived': FieldValue.arrayUnion([me]) });
    await b.commit();
    setState(() => _pendingSent.add(toUid));
    _showSnack(loc.friendRequestSent);
  }

  Future<void> _cancelRequest(String toUid) async {
    final loc = context.read<LanguageProvider>().loc;
    final me  = _auth.currentUser!.uid;
    final b   = _db.batch();
    b.update(_db.collection('users').doc(me),
        { 'friendRequestsSent': FieldValue.arrayRemove([toUid]) });
    b.update(_db.collection('users').doc(toUid),
        { 'friendRequestsReceived': FieldValue.arrayRemove([me]) });
    await b.commit();
    setState(() => _pendingSent.remove(toUid));
    _showSnack(loc.friendRequestCancelled);
  }

  Future<void> _acceptRequest(String fromUid) async {
    final loc = context.read<LanguageProvider>().loc;
    final me  = _auth.currentUser!.uid;
    final b   = _db.batch();
    b.update(_db.collection('users').doc(me), {
      'friends': FieldValue.arrayUnion([fromUid]),
      'friendRequestsReceived': FieldValue.arrayRemove([fromUid]),
    });
    b.update(_db.collection('users').doc(fromUid), {
      'friends': FieldValue.arrayUnion([me]),
      'friendRequestsSent': FieldValue.arrayRemove([me]),
    });
    await b.commit();
    await _loadFriends();
    _showSnack(loc.friendAdded);
  }

  Future<void> _rejectRequest(String fromUid) async {
    final loc = context.read<LanguageProvider>().loc;
    final me  = _auth.currentUser!.uid;
    final b   = _db.batch();
    b.update(_db.collection('users').doc(me),
        { 'friendRequestsReceived': FieldValue.arrayRemove([fromUid]) });
    b.update(_db.collection('users').doc(fromUid),
        { 'friendRequestsSent': FieldValue.arrayRemove([me]) });
    await b.commit();
    setState(() => _pendingReceived.remove(fromUid));
    _showSnack(loc.friendRequestRejected);
  }

  Future<void> _removeFriend(String uid) async {
    final loc = context.read<LanguageProvider>().loc;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _kBgCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: _kBorder)),
        title: Text(loc.friendRemoveTitle,
            style: const TextStyle(color: Colors.white)),
        content: Text(loc.friendRemoveConfirm,
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.btnCancel,
                style: const TextStyle(color: Colors.white54))),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.friendRemoveBtn,
                style: const TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed != true) return;
    final me = _auth.currentUser!.uid;
    final b  = _db.batch();
    b.update(_db.collection('users').doc(me),
        { 'friends': FieldValue.arrayRemove([uid]) });
    b.update(_db.collection('users').doc(uid),
        { 'friends': FieldValue.arrayRemove([me]) });
    await b.commit();
    await _loadFriends();
    _showSnack(loc.friendRemoved);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: _kBgCard,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: _kBorder)),
      duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    final requests = _pendingReceived.length;
    return Scaffold(
      backgroundColor: _kBgDeep,
      body: GeoBackground(
        accent: _kChatBlue,
        child: SafeArea(child: Column(children: [
          GeoHeader(
            title: loc.friends,
            subtitle: requests > 0
                ? loc.pendingCount(requests)
                : loc.friendsSub,
            emoji: '👥',
            accent: _kChatBlue),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            height: 46,
            decoration: BoxDecoration(
              color: _kBgCard.withAlpha(230),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _kBorder)),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: const LinearGradient(
                    colors: [_kChatBlue, _kAccent, _kAccentD]),
                boxShadow: [BoxShadow(
                    color: _kAccent.withAlpha(80), blurRadius: 10)]),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(
                  fontWeight: FontWeight.w900, fontSize: 13),
              unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13),
              tabs: [
                Tab(text: '${loc.friendsMy} (${_friends.length})'),
                Tab(text: '🔍 ${loc.friendsSearch}'),
              ])),
          Expanded(child: TabBarView(
            controller: _tabCtrl,
            children: [_buildFriendsTab(), _buildSearchTab()],
          )),
        ])),
      ),
    );
  }

  Widget _buildFriendsTab() {
    if (_loadingFriends) return const Center(
        child: CircularProgressIndicator(color: _kAccent));
    final loc = context.watch<LanguageProvider>().loc;

    return RefreshIndicator(
      color: _kAccent,
      backgroundColor: _kBgCard,
      onRefresh: _loadFriends,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: _PendingDuelsBanner(
            myUid: _auth.currentUser!.uid)),

        if (_pendingReceived.isNotEmpty) ...[
          _sliverHeader('${loc.friendsRequestsReceived} (${_pendingReceived.length})'),
          SliverList(delegate: SliverChildBuilderDelegate(
            (ctx, i) {
              final uid = _pendingReceived.elementAt(i);
              return _PendingRequestTile(
                uid: uid, db: _db,
                sentLabel:     loc.friendRequestSentLabel,
                wantsLabel:    loc.friendWantsToAdd,
                cancelLabel:   loc.btnCancel,
                onAccept: () => _acceptRequest(uid),
                onReject: () => _rejectRequest(uid));
            },
            childCount: _pendingReceived.length)),
        ],

        if (_pendingSent.isNotEmpty) ...[
          _sliverHeader('${loc.friendsRequestsSent} (${_pendingSent.length})'),
          SliverList(delegate: SliverChildBuilderDelegate(
            (ctx, i) {
              final uid = _pendingSent.elementAt(i);
              return _PendingRequestTile(
                uid: uid, db: _db, isSent: true,
                sentLabel:   loc.friendRequestSentLabel,
                wantsLabel:  loc.friendWantsToAdd,
                cancelLabel: loc.btnCancel,
                onCancel: () => _cancelRequest(uid));
            },
            childCount: _pendingSent.length)),
        ],

        if (_friends.isEmpty &&
            _pendingReceived.isEmpty && _pendingSent.isEmpty)
          SliverFillRemaining(child: _buildEmptyFriends())
        else if (_friends.isNotEmpty) ...[
          _sliverHeader('${loc.friends} (${_friends.length})'),
          SliverList(delegate: SliverChildBuilderDelegate(
            (ctx, i) => _FriendTile(
              data: _friends[i],
              myUid: _auth.currentUser!.uid,
              starsLabel:   loc.friendStarsTotal,
              levelLabel:   loc.level,
              removeLabel:  loc.friendRemoveBtn,
              messageLabel: loc.friendMessage,
              challengeLabel: loc.friendChallenge,
              waitingLabel:   loc.duelWaiting,
              onRemove: () =>
                  _removeFriend((_friends[i]['uid'] as String?) ?? '')),
            childCount: _friends.length)),
        ],

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ]),
    );
  }

  Widget _buildEmptyFriends() {
    final loc = context.watch<LanguageProvider>().loc;
    return Center(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _kAccent.withAlpha(18),
            border: Border.all(color: _kBorder)),
          child: const Center(
              child: Text('👥', style: TextStyle(fontSize: 42)))),
        const SizedBox(height: 18),
        Text(loc.friendsEmpty,
            style: const TextStyle(color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(loc.friendsEmptySub,
            style: const TextStyle(color: Colors.white38, fontSize: 14),
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => _tabCtrl.animateTo(1),
          icon: const Icon(Icons.search, color: Colors.white, size: 18),
          label: Text(loc.friendsSearchBtn,
              style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: _kAccent,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)))),
      ]));
  }

  SliverToBoxAdapter _sliverHeader(String text) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(children: [
        Container(width: 3, height: 14,
            decoration: BoxDecoration(
                color: _kAccent, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text.toUpperCase(),
            style: const TextStyle(
                color: Colors.white38, fontSize: 11,
                fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ])));

  Widget _buildSearchTab() {
    final loc = context.watch<LanguageProvider>().loc;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: TextField(
          controller: _searchCtrl,
          onChanged: _search,
          style: const TextStyle(color: Colors.white),
          cursorColor: _kAccent,
          decoration: InputDecoration(
            hintText: loc.friendsSearchHint,
            hintStyle: TextStyle(color: Colors.white.withAlpha(60)),
            prefixIcon: const Icon(Icons.search, color: Colors.white38),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white38),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() { _searchResults = []; _searchQuery = ''; });
                    })
                : null,
            filled: true,
            fillColor: _kBgInput,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _kBorder)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _kAccent)),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12)),
        )),
      Expanded(child: _searching
          ? const Center(child: CircularProgressIndicator(color: _kAccent))
          : _searchResults.isEmpty
              ? _buildSearchEmpty(loc)
              : ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (ctx, i) {
                    final user       = _searchResults[i];
                    final uid        = (user['uid'] as String?) ?? '';
                    if (uid.isEmpty) return const SizedBox.shrink();
                    final isFriend   = _friendUids.contains(uid);
                    final isSent     = _pendingSent.contains(uid);
                    final isReceived = _pendingReceived.contains(uid);
                    return _SearchResultTile(
                      data:       user,
                      isFriend:   isFriend,
                      isSent:     isSent,
                      isReceived: isReceived,
                      friendsLabel:  loc.friendAlreadyFriend,
                      addLabel:      loc.friendAdd,
                      cancelLabel:   loc.btnCancel,
                      acceptLabel:   loc.friendAccept,
                      starsLabel:    loc.friendStars,
                      onAdd:    isFriend || isSent ? null : () => _sendRequest(uid),
                      onCancel: isSent     ? () => _cancelRequest(uid) : null,
                      onAccept: isReceived ? () => _acceptRequest(uid)  : null,
                    );
                  })),
    ]);
  }

  Widget _buildSearchEmpty(loc) {
    if (_searchQuery.isEmpty) {
      return Center(child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(loc.friendsSearchTip,
              style: const TextStyle(color: Colors.white38, fontSize: 14),
              textAlign: TextAlign.center),
        ]));
    }
    return Center(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Text('😕', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text('${loc.friendsNotFound} "$_searchQuery"',
            style: const TextStyle(color: Colors.white, fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(loc.friendsNotFoundSub,
            style: const TextStyle(color: Colors.white38, fontSize: 13)),
      ]));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _FriendTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final String myUid;
  final String starsLabel, levelLabel, removeLabel, messageLabel;
  final String challengeLabel, waitingLabel;
  final VoidCallback onRemove;

  const _FriendTile({
    required this.data, required this.myUid,
    required this.starsLabel, required this.levelLabel,
    required this.removeLabel, required this.messageLabel,
    required this.challengeLabel, required this.waitingLabel,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final username    = data['username'] as String? ?? '?';
    final initial     = username.isNotEmpty ? username[0].toUpperCase() : '?';
    int starsFor(GameCategory c) => (data[c.totalKey] as int?) ?? 0;
    final totalGlobal = GameCategory.values.fold<int>(
        0, (s, c) => s + starsFor(c));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _kBgCard.withAlpha(235),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kBorder)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        iconColor: Colors.white38,
        collapsedIconColor: Colors.white24,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
                colors: [_kAccent, _kAccentD],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [BoxShadow(
                color: _kAccent.withAlpha(60), blurRadius: 6)]),
          child: Center(child: Text(initial,
              style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold)))),
        title: Text(username, style: const TextStyle(color: Colors.white,
            fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Row(children: [
          Icon(Icons.star_rounded, color: _kYellow, size: 14),
          const SizedBox(width: 3),
          Text('$totalGlobal $starsLabel',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _kAccent.withAlpha(22),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _kBorder)),
            child: Text('⭐ $totalGlobal',
                style: const TextStyle(color: _kAccent,
                    fontWeight: FontWeight.bold, fontSize: 12))),
          const SizedBox(width: 8),
        ]),
        children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final r in const [
              ('🚩', 'flagsRecord'), ('🏛️', 'capitalsRecord'),
              ('🌍', 'worldleRecord'), ('📊', 'worldMarketRecord'),
            ])
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(8),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _kBorder)),
                child: Text('${r.$1} 🔥 ${(data[r.$2] as int?) ?? 0}',
                    style: const TextStyle(color: Colors.white70,
                        fontSize: 11.5, fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 8),
          ...GameCategory.values.map((cat) {
            final stars = starsFor(cat);
            final level = (data[cat.levelKey] as int?) ?? 1;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Text(cat.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(cat.label(context.read<LanguageProvider>().loc),
                        style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('$levelLabel $level  ·  ⭐ $stars',
                        style: const TextStyle(color: Colors.white38, fontSize: 11)),
                  ]),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (level - 1) / 100,
                      backgroundColor: _kBorder,
                      valueColor: AlwaysStoppedAnimation(cat.accentColor),
                      minHeight: 5)),
                ])),
              ]));
          }),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _UnreadBadgeButton(
              myUid:          myUid,
              friendUid:      (data['uid'] as String?) ?? '',
              friendUsername: (data['username'] as String?) ?? '?',
              label:          messageLabel),
            _ChallengeButton(
              myUid:          myUid,
              friendUid:      (data['uid'] as String?) ?? '',
              friendName:     (data['username'] as String?) ?? '?',
              challengeLabel: challengeLabel,
              waitingLabel:   waitingLabel),
            TextButton.icon(
              onPressed: onRemove,
              icon: const Icon(Icons.person_remove_rounded,
                  size: 16, color: Colors.redAccent),
              label: Text(removeLabel,
                  style: const TextStyle(
                      color: Colors.redAccent, fontSize: 12)),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6))),
          ]),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _PendingRequestTile extends StatelessWidget {
  final String uid;
  final FirebaseFirestore db;
  final bool isSent;
  final String sentLabel, wantsLabel, cancelLabel;
  final VoidCallback? onAccept, onReject, onCancel;

  const _PendingRequestTile({
    required this.uid, required this.db,
    required this.sentLabel, required this.wantsLabel,
    required this.cancelLabel,
    this.isSent = false,
    this.onAccept, this.onReject, this.onCancel,
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<DocumentSnapshot>(
    future: db.collection('users').doc(uid).get(),
    builder: (ctx, snap) {
      final username = snap.hasData && snap.data!.exists
          ? (snap.data!.data() as Map<String, dynamic>)['username']
              as String? ?? uid
          : uid;
      final initial    = username.isNotEmpty ? username[0].toUpperCase() : '?';
      final stateColor = isSent ? _kYellow : _kAccent;

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _kBgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: stateColor.withAlpha(70))),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: stateColor.withAlpha(28),
              border: Border.all(color: stateColor.withAlpha(80))),
            child: Center(child: Text(initial,
                style: TextStyle(color: stateColor,
                    fontWeight: FontWeight.bold)))),
          const SizedBox(width: 12),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(username, style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 2),
            Text(isSent ? sentLabel : wantsLabel,
                style: TextStyle(color: stateColor, fontSize: 12)),
          ])),
          if (isSent)
            TextButton(
              onPressed: onCancel,
              child: Text(cancelLabel,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)))
          else ...[
            IconButton(
              onPressed: onReject,
              icon: const Icon(Icons.close_rounded,
                  color: Colors.redAccent, size: 20),
              tooltip: context.read<LanguageProvider>().loc.rejectTip),
            IconButton(
              onPressed: onAccept,
              icon: const Icon(Icons.check_rounded,
                  color: Colors.greenAccent, size: 20),
              tooltip: context.read<LanguageProvider>().loc.acceptTip),
          ],
        ]),
      );
    });
}

// ─────────────────────────────────────────────────────────────────────────────
class _SearchResultTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isFriend, isSent, isReceived;
  final String friendsLabel, addLabel, cancelLabel, acceptLabel, starsLabel;
  final VoidCallback? onAdd, onCancel, onAccept;

  const _SearchResultTile({
    required this.data,
    required this.isFriend, required this.isSent, required this.isReceived,
    required this.friendsLabel, required this.addLabel,
    required this.cancelLabel, required this.acceptLabel,
    required this.starsLabel,
    this.onAdd, this.onCancel, this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    final username = data['username'] as String? ?? '?';
    final initial  = username.isNotEmpty ? username[0].toUpperCase() : '?';
    final total    = GameCategory.values.fold<int>(
        0, (s, c) => s + ((data[c.totalKey] as int?) ?? 0));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _kBgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kBorder)),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _kAccent.withAlpha(18),
            border: Border.all(color: _kBorder)),
          child: Center(child: Text(initial,
              style: const TextStyle(color: Colors.white70,
                  fontWeight: FontWeight.bold)))),
        const SizedBox(width: 12),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(username, style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, fontSize: 15)),
          Row(children: [
            Icon(Icons.star_rounded, color: _kYellow, size: 13),
            const SizedBox(width: 3),
            Text('$total $starsLabel',
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ]),
        ])),
        _buildActionButton(),
      ]),
    );
  }

  Widget _buildActionButton() {
    if (isFriend) return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: _kGreen.withAlpha(20),
        border: Border.all(color: _kGreen.withAlpha(80))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_rounded, color: Color(0xFF3DAA4A), size: 14),
        const SizedBox(width: 4),
        Text(friendsLabel,
            style: const TextStyle(color: Color(0xFF3DAA4A), fontSize: 12)),
      ]));

    if (isReceived) return ElevatedButton(
      onPressed: onAccept,
      style: ElevatedButton.styleFrom(
        backgroundColor: _kAccent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      child: Text(acceptLabel,
          style: const TextStyle(color: Colors.white, fontSize: 12,
              fontWeight: FontWeight.bold)));

    if (isSent) return TextButton(
      onPressed: onCancel,
      style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
      child: Text(cancelLabel,
          style: const TextStyle(color: Colors.white38, fontSize: 12)));

    return ElevatedButton.icon(
      onPressed: onAdd,
      icon: const Icon(Icons.person_add_rounded, size: 16, color: Colors.white),
      label: Text(addLabel,
          style: const TextStyle(color: Colors.white, fontSize: 12,
              fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: _kBgDeep,
        side: const BorderSide(color: _kAccent, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _UnreadBadgeButton extends StatelessWidget {
  final String myUid, friendUid, friendUsername, label;
  const _UnreadBadgeButton({
      required this.myUid, required this.friendUid,
      required this.friendUsername, required this.label});

  String get _chatId {
    final uids = [myUid, friendUid]..sort();
    return '${uids[0]}_${uids[1]}';
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('chats').doc(_chatId).collection('messages')
        .where('senderId', isEqualTo: friendUid)
        .where('read', isEqualTo: false)
        .snapshots(),
    builder: (context, snap) {
      final unread = snap.data?.docs.length ?? 0;
      return Stack(clipBehavior: Clip.none, children: [
        TextButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => ChatScreen(
              friendUid: friendUid, friendUsername: friendUsername))),
          icon: const Icon(Icons.chat_bubble_rounded,
              size: 16, color: _kChatBlue),
          label: Text(label,
              style: const TextStyle(color: _kChatBlue, fontSize: 12)),
          style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6))),
        if (unread > 0)
          Positioned(
            top: 2, right: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: _kAccent,
                borderRadius: BorderRadius.circular(10)),
              child: Text('$unread',
                  style: const TextStyle(color: Colors.white,
                      fontSize: 9, fontWeight: FontWeight.bold)))),
      ]);
    });
}

// ─────────────────────────────────────────────────────────────────────────────
class _ChallengeButton extends StatelessWidget {
  final String myUid, friendUid, friendName;
  final String challengeLabel, waitingLabel;
  const _ChallengeButton({
      required this.myUid, required this.friendUid, required this.friendName,
      required this.challengeLabel, required this.waitingLabel});

  Future<void> _showModeDialog(BuildContext context) async {
    final loc  = context.read<LanguageProvider>().loc;
    final mode = await showModalBottomSheet<TriviaMode>(
      context: context,
      backgroundColor: _kBgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: _kBorder, borderRadius: BorderRadius.circular(2))),
          Text('${loc.friendChallengeTo} $friendName',
              style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text(loc.friendChooseMode,
              style: TextStyle(
                  color: Colors.white.withAlpha(100), fontSize: 13)),
          const SizedBox(height: 20),
          _ModeButton(
            emoji: '🚩', label: loc.menuFlags,
            sub: '30 ${loc.duelQuestions} · 12s',
            color: const Color(0xFFFF6B35),
            onTap: () => Navigator.pop(context, TriviaMode.flags)),
          const SizedBox(height: 10),
          _ModeButton(
            emoji: '🏛️', label: loc.menuCapitals,
            sub: '30 ${loc.duelQuestions} · 12s',
            color: const Color(0xFF00D4AA),
            onTap: () => Navigator.pop(context, TriviaMode.capitals)),
        ])));

    if (mode == null || !context.mounted) return;
    final svc    = DuelService();
    final duelId = await svc.challengeFriend(
        friendUid: friendUid, friendName: friendName, mode: mode);
    if (!context.mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DuelLobbyScreen(
        duelId: duelId, friendName: friendName,
        mode: mode, isChallenger: true)));
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('duels')
        .where('challenger', isEqualTo: myUid)
        .where('challenged', isEqualTo: friendUid)
        .snapshots(),
    builder: (ctx, snap) {
      final pending = (snap.data?.docs ?? [])
          .where((d) =>
              (d.data() as Map<String, dynamic>)['status'] == 'pending')
          .length;
      return TextButton.icon(
        onPressed: pending > 0 ? null : () => _showModeDialog(context),
        icon: Icon(Icons.sports_kabaddi_rounded,
            size: 16,
            color: pending > 0 ? Colors.white24 : _kYellow),
        label: Text(pending > 0 ? waitingLabel : challengeLabel,
            style: TextStyle(
                color: pending > 0 ? Colors.white38 : _kYellow,
                fontSize: 12)),
        style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6)));
    });
}

class _ModeButton extends StatelessWidget {
  final String emoji, label, sub;
  final Color  color;
  final VoidCallback onTap;
  const _ModeButton({required this.emoji, required this.label,
      required this.sub, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(80))),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: color,
              fontWeight: FontWeight.bold, fontSize: 15)),
          Text(sub, style: const TextStyle(
              color: Colors.white38, fontSize: 12)),
        ]),
        const Spacer(),
        Icon(Icons.arrow_forward_ios_rounded,
            color: color.withAlpha(120), size: 16),
      ])));
}

// ─────────────────────────────────────────────────────────────────────────────
class _PendingDuelsBanner extends StatelessWidget {
  final String myUid;
  const _PendingDuelsBanner({required this.myUid});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LanguageProvider>().loc;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('duels')
          .where('challenged', isEqualTo: myUid)
          .snapshots(),
      builder: (ctx, snap) {
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Error duelos: ${snap.error}',
                style: const TextStyle(
                    color: Colors.redAccent, fontSize: 11)));
        }
        final docs = (snap.data?.docs ?? [])
            .where((d) =>
                (d.data() as Map<String, dynamic>)['status'] == 'pending')
            .toList();
        if (docs.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _kOrange.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kOrange.withAlpha(70))),
                  child: Text('⚔️ ${loc.duelTitle}',
                      style: TextStyle(color: _kOrange,
                          fontSize: 11, fontWeight: FontWeight.bold,
                          letterSpacing: 1))),
              ])),
            ...docs.map((doc) {
              final data           = doc.data() as Map<String, dynamic>;
              final challengerName = data['challengerName'] as String? ?? '?';
              final modeStr        = data['mode'] as String? ?? 'flags';
              final mode = modeStr == 'flags'
                  ? TriviaMode.flags : TriviaMode.capitals;
              final modeEmoji = mode == TriviaMode.flags ? '🚩' : '🏛️';
              final modeName  = mode == TriviaMode.flags
                  ? loc.menuFlags : loc.menuCapitals;
              final duelId    = doc.id;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _kBgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _kOrange.withAlpha(70))),
                child: Row(children: [
                  Text(modeEmoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(challengerName, style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold,
                        fontSize: 14)),
                    Text('${loc.duelChallengesYouIn} $modeName · 30 ${loc.duelQuestions}',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  ])),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.redAccent, size: 20),
                    onPressed: () => DuelService().declineDuel(duelId),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints()),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: () async {
                      await DuelService().acceptDuel(duelId);
                      if (!context.mounted) return;
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => DuelLobbyScreen(
                          duelId:       duelId,
                          friendName:   challengerName,
                          mode:         mode,
                          isChallenger: false)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                    child: Text(loc.friendAccept,
                        style: const TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 12))),
                ]));
            }),
            const SizedBox(height: 8),
          ]);
      });
  }
}