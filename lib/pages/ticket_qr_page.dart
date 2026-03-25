import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:metro/theme/app_colors.dart';
import 'package:metro/api_client.dart';
import 'package:metro/auth_store.dart';

class TicketQrPage extends StatefulWidget {
  const TicketQrPage({super.key});

  @override
  State<TicketQrPage> createState() => _TicketQrPageState();
}

class _TicketQrPageState extends State<TicketQrPage> {
  late final ApiClient _api;
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _ticketData;
  bool? _hasAccess;

  @override
  void initState() {
    super.initState();
    _api = ApiClient(baseUrl: "https://metro-dz.onrender.com");
    _loadTicket();
  }

  Future<void> _loadTicket() async {
    setState(() {
      _loading = true;
      _error = null;
      _hasAccess = null;
    });

    try {
      final token = await AuthStore.readToken();
      if (token != null) _api.setToken(token);

      final response = await _api.ticket();

      // Backend returns no_ticket:true when user has no ticket or subscription
      if (response['no_ticket'] == true) {
        setState(() {
          _ticketData = null;
          _hasAccess = false;
          _loading = false;
        });
        return;
      }

      final isSubscriber = response['is_subscriber'] == true;
      final remainingTrips = response['remaining_trips'] ?? 0;

      setState(() {
        _ticketData = response;
        _hasAccess = isSubscriber || remainingTrips > 0;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgDark,
        title: const Text(
          '🎫 Your Ticket',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTicket,
            tooltip: 'Refresh Ticket',
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? _buildError()
              : _hasAccess == true
              ? _buildTicket()
              : _buildNoAccess(),
    );
  }

  // ── No ticket / no subscription screen ───────────────────────────────────
  Widget _buildNoAccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: const Icon(
                Icons.qr_code_2,
                size: 64,
                color: Colors.white24,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'No Active Ticket',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You need to buy a ticket or subscribe to access the metro.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/buy-ticket'),
                icon: const Icon(Icons.confirmation_number_outlined),
                label: const Text(
                  'Buy a Ticket',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2979FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/subscribe'),
                icon: const Icon(Icons.card_membership_outlined),
                label: const Text(
                  'Get a Subscription',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFAA00FF),
                  side: const BorderSide(color: Color(0xFFAA00FF), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Error screen ──────────────────────────────────────────────────────────
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 60),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.onDarkSubtle,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadTicket,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ── QR ticket screen ──────────────────────────────────────────────────────
  Widget _buildTicket() {
    final ticket = _ticketData!;
    final ticketType = ticket['ticket_type'] as Map<String, dynamic>?;
    final isSubscriber = ticket['is_subscriber'] == true;

    final String qrContent =
        ticket['qr_payload'] is String
            ? ticket['qr_payload']
            : jsonEncode(
              ticket['qr_payload'] ??
                  {
                    'version': 1,
                    'ticket_type': isSubscriber ? 'SUBSCRIPTION' : 'PAYG',
                    'ticket_id': ticket['ticket_id']?.toString() ?? '',
                    'issuer': 'METRO_DZ',
                    'remaining_trips': ticket['remaining_trips'],
                    'expires_at': ticket['expires_at'],
                  },
            );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              // Subscriber badge
              if (isSubscriber) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFAA00FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFAA00FF).withOpacity(0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.card_membership,
                        color: Color(0xFFAA00FF),
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Active Subscription',
                        style: TextStyle(
                          color: Color(0xFFAA00FF),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Ticket type name
              if (ticketType != null) ...[
                Text(
                  '${ticketType['name'] ?? ''} / ${ticketType['name_ar'] ?? ''}',
                  style: const TextStyle(
                    color: AppColors.onDarkSubtle,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // QR Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: QrImageView(
                  data: qrContent,
                  version: QrVersions.auto,
                  size: 220,
                  errorCorrectionLevel: QrErrorCorrectLevel.H,
                  backgroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // Info section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (isSubscriber)
                      _infoRow('Type', 'Subscription')
                    else
                      _infoRow('Ticket ID', '#${ticket['ticket_id']}'),
                    _divider(),
                    _infoRow(
                      'Remaining Trips',
                      isSubscriber
                          ? 'Unlimited'
                          : '${ticket['remaining_trips']}',
                    ),
                    _divider(),
                    _infoRow('Next Trip', '#${ticket['trip_number']}'),
                    if (ticketType != null) ...[
                      _divider(),
                      _infoRow('Price', '${ticketType['price']} DZD'),
                    ],
                  ],
                ),
              ),

              // Expiry
              if (ticket['expires_at'] != null) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 15,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '⏰ Expires: ${ticket['expires_at']}',
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              // Refresh button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loadTicket,
                  icon: const Icon(Icons.refresh),
                  label: const Text('🔄 Refresh Ticket'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onDarkSubtle,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(color: Colors.white.withOpacity(.08), height: 1);
  }
}
