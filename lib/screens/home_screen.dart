import 'dart:async';

import 'package:flutter/material.dart';
import 'package:slide_to_act/slide_to_act.dart';
import '../widgets/custom_card.dart';
import '../services/sos_service.dart';
import '../services/profile_service.dart';
import '../services/nearby_peer_service.dart';
import '../models/rescue_profile.dart';
import '../models/nearby_peer.dart';
import 'message_inbox_screen.dart';
import 'location_screen.dart';
import 'supplies_screen.dart';
import 'bluetooth_screen.dart';
import 'add_contact_screen.dart';
import 'contact_list_screen.dart';
import '../services/bluetooth_listener_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<SlideActionState> _slideKey = GlobalKey();

  RescueProfile? profile;
  List<NearbyPeer> nearbyPeers = [];
  StreamSubscription<List<NearbyPeer>>? _nearbyPeersSubscription;
  bool isLoadingPeers = true;
  bool _isSosProcessing = false;
  DateTime? _lastSosTrigger;
  static const Duration _sosCooldown = Duration(seconds: 4);
  String sosStatus = "No active emergency";
  String lastSOS = "";

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeDashboard();
    BluetoothListenerService.startListening();
    _nearbyPeersSubscription = NearbyPeerService.peersStream.listen((peers) {
      if (!mounted) return;

      setState(() {
        nearbyPeers = peers;
        isLoadingPeers = false;
      });
    });
    NearbyPeerService.startContinuousDiscovery();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 6.0, end: 20.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initializeDashboard() async {
    final loadedProfile = await ProfileService.getProfile();
    final peers = await NearbyPeerService.getNearbyPeers();

    if (!mounted) return;

    setState(() {
      profile = loadedProfile;
      nearbyPeers = peers;
      isLoadingPeers = false;
    });
  }

  Future<void> _handleSosSubmitted() {
    final now = DateTime.now();

    if (_isSosProcessing ||
        (_lastSosTrigger != null &&
            now.difference(_lastSosTrigger!) < _sosCooldown)) {
      _slideKey.currentState?.reset();
      return Future<void>.delayed(const Duration(milliseconds: 120));
    }

    _lastSosTrigger = now;

    setState(() {
      _isSosProcessing = true;
      sosStatus = "Activating SOS...";
    });

    unawaited(_sendSosInBackground());

    return Future<void>.delayed(const Duration(milliseconds: 180));
  }

  Future<void> _sendSosInBackground() async {
    final result = await SOSService.sendSOS(context);

    if (!mounted) return;

    setState(() {
      _isSosProcessing = false;
      sosStatus = result.created
          ? result.deliveredCount > 0
                ? "SOS relayed to ${result.deliveredCount} nearby user(s)"
                : "SOS queued - waiting for nearby users"
          : "SOS could not start - location unavailable";
      lastSOS = result.created ? TimeOfDay.now().format(context) : lastSOS;
      _slideKey.currentState?.reset();
    });
  }

  @override
  void dispose() {
    _nearbyPeersSubscription?.cancel();
    _slideKey.currentState?.reset();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff090D1A), // Premium Dark Theme Background
      appBar: AppBar(
        backgroundColor: const Color(0xff090D1A),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.security, color: Colors.blueAccent, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "RescueMesh",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Text(
                  "Emergency Communication",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: RefreshIndicator(
            onRefresh: () async {
              await _initializeDashboard();
              _slideKey.currentState?.reset();

              if (!mounted) return;

              setState(() {
                _isSosProcessing = false;
                _lastSosTrigger = null;
                sosStatus = "No active emergency";
                lastSOS = "";
              });
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // Profile Details Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xff121829),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blueAccent.withValues(alpha: 0.1),
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.blueAccent,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile?.username ?? "Loading profile...",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Device ID: ${profile?.deviceId ?? '---'}",
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        Row(
                          children: [
                            const Icon(Icons.people, color: Colors.greenAccent, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isLoadingPeers
                                    ? "Scanning nearby users..."
                                    : nearbyPeers.isEmpty
                                        ? "No nearby users detected"
                                        : "Nearby: ${nearbyPeers.map((peer) => peer.username).join(', ')}",
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Mesh Info Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xff1A2035),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.blueAccent.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.network_check, color: Colors.blueAccent),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "Operating in offline mesh mode...",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // SOS Button with pulsating animation
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.redAccent.withValues(
                                alpha: 0.25 + (_pulseAnimation.value / 40.0),
                              ),
                              blurRadius: _pulseAnimation.value,
                              spreadRadius: _pulseAnimation.value / 4.0,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: RepaintBoundary(
                      child: SlideAction(
                        key: _slideKey,
                        enabled: !_isSosProcessing,
                        outerColor: _isSosProcessing
                            ? Colors.red.shade800
                            : Colors.redAccent,
                        height: 80,
                        innerColor: Colors.white,
                        sliderButtonIcon: const Icon(
                          Icons.sos,
                          color: Colors.red,
                          size: 32,
                        ),
                        borderRadius: 16,
                        elevation: 0,
                        submittedIcon: const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.red,
                            ),
                          ),
                        ),
                        animationDuration: const Duration(milliseconds: 200),
                        onSubmit: _handleSosSubmitted,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: _isSosProcessing
                                ? const Row(
                                    key: ValueKey('sos-loading'),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        "Sending SOS...",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  )
                                : const Text(
                                    key: ValueKey('sos-ready'),
                                    "Swipe SOS Emergency",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Emergency Status Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xff1C1616),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.redAccent,
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              "Emergency Status",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          sosStatus,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_isSosProcessing) ...[
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            minHeight: 3,
                            color: Colors.redAccent,
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.15),
                          ),
                        ],
                        if (lastSOS.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            "Last SOS: $lastSOS",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Contact Management Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddContactScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.person_add, color: Colors.redAccent, size: 20),
                          label: const Text(
                            "Add SOS Contact",
                            style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.redAccent, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ContactListScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.contact_phone, color: Colors.blueAccent, size: 20),
                          label: const Text(
                            "SOS Contacts",
                            style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.blueAccent, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  CustomCard(
                    color: Colors.blue,
                    icon: Icons.chat,
                    title: "Offline Messaging",
                    subtitle: "Send messages nearby",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MessageInboxScreen(),
                        ),
                      );
                    },
                  ),

                  CustomCard(
                    color: Colors.teal,
                    icon: Icons.location_on,
                    title: "Share Location",
                    subtitle: "Share your location",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LocationScreen(),
                        ),
                      );
                    },
                  ),

                  CustomCard(
                    color: Colors.orange,
                    icon: Icons.inventory,
                    title: "Request Supplies",
                    subtitle: "Request needed items",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SuppliesScreen(),
                        ),
                      );
                    },
                  ),

                  CustomCard(
                    color: Colors.purple,
                    icon: Icons.people,
                    title: "Nearby Active Users",
                    subtitle: "View nearby users",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BluetoothScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  Text(
                    "Tap any option to get started",
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
