import 'dart:async';

import 'package:ab_bluetooth/ab_bluetooth.dart';
import 'package:flutter/material.dart';

import 'mock_data.dart';
import 'transfer_page.dart';
import 'user_profile.dart';

/// Radar-style discovery screen. Advertises this device and lists peers found
/// over BLE. Tapping a peer opens the pre-filled transfer screen.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.bleApi});

  final BleApi bleApi;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  /// Discovers peers and swaps [UserProfile]s with them over a single BLE link
  /// — the plugin plays both roles (advertise + scan) at once.
  late final BleExchange<UserProfile> _discovery = BleExchange<UserProfile>(
    ble: widget.bleApi,
    encodeSelf: myProfile.encode,
    decodePeer: UserProfile.tryDecode,
    peerId: (p) => p.id,
    selfId: myProfile.id,
    advertiseName: myProfile.username,
  );
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))
        ..repeat();

  List<UserProfile> _users = const [];
  String? _status;
  StreamSubscription<List<UserProfile>>? _usersSub;
  StreamSubscription<String>? _statusSub;

  @override
  void initState() {
    super.initState();
    _usersSub = _discovery.peers.listen((u) => setState(() => _users = u));
    _statusSub = _discovery.status.listen((s) => setState(() => _status = s));
    _discovery.start();
  }

  @override
  void dispose() {
    _usersSub?.cancel();
    _statusSub?.cancel();
    _pulse.dispose();
    _discovery.stop();
    super.dispose();
  }

  void _openTransfer(UserProfile user) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TransferPage(recipient: user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF12B76A), Color(0xFF0E9F6E), Color(0xFFB9E67C)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(child: _radar()),
              _foundSheet(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _radar() {
    return Center(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          return CustomPaint(
            painter: _RadarPainter(_pulse.value),
            child: SizedBox(
              width: 320,
              height: 320,
              child: Center(child: child),
            ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_tethering, size: 56, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              _status ?? 'Поиск пользователей',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _foundSheet() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 120, maxHeight: 320),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _users.isEmpty
                ? 'Пользователи не найдены'
                : 'Найдено: ${_users.length}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Flexible(
            child: _users.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _users.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final u = _users[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF12B76A),
                          child: Text(
                            u.username.isNotEmpty ? u.username[0] : '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(u.username),
                        subtitle: Text(
                            '${u.accounts.length} счёт(а) · ${u.accounts.map((a) => a.currency).join(", ")}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openTransfer(u),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Draws expanding concentric rings for the radar animation.
class _RadarPainter extends CustomPainter {
  _RadarPainter(this.t);
  final double t; // 0..1 animation phase

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.width / 2;
    for (var i = 0; i < 3; i++) {
      final phase = (t + i / 3) % 1.0;
      final radius = maxRadius * phase;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: (1 - phase) * 0.6);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) => old.t != t;
}
