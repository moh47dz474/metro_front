import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:metro/api_client.dart';
import 'package:metro/auth_store.dart';

class TicketPlan {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final int price;
  final String validity;
  final int trips;
  final Color glowColor;
  final List<Color> gradientColors;
  final IconData icon;

  const TicketPlan({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.price,
    required this.validity,
    required this.trips,
    required this.glowColor,
    required this.gradientColors,
    required this.icon,
  });
}

const _tickets = [
  TicketPlan(
    id: '1',
    name: 'Single Trip',
    nameAr: 'تذكرة واحدة',
    description: 'One ride, anywhere on the metro',
    price: 50,
    validity: 'Valid 1 hour',
    trips: 1,
    glowColor: Color(0xFF2979FF),
    gradientColors: [Color(0xFF1565C0), Color(0xFF2979FF), Color(0xFF40C4FF)],
    icon: Icons.confirmation_number_outlined,
  ),
  TicketPlan(
    id: '2',
    name: '10 Trips Pack',
    nameAr: '10 تذاكر',
    description: 'Save more with a bundle of 10 rides',
    price: 400,
    validity: '1 hour per trip',
    trips: 10,
    glowColor: Color(0xFFFF6D00),
    gradientColors: [Color(0xFFE65100), Color(0xFFFF6D00), Color(0xFFFFAB40)],
    icon: Icons.style_outlined,
  ),
  TicketPlan(
    id: '3',
    name: '24 Hour Pass',
    nameAr: 'تذكرة 24 ساعة',
    description: 'Unlimited rides for a full day',
    price: 150,
    validity: 'Valid 24 hours',
    trips: 999,
    glowColor: Color(0xFFAA00FF),
    gradientColors: [Color(0xFF6A0080), Color(0xFFAA00FF), Color(0xFFEA80FC)],
    icon: Icons.wb_sunny_outlined,
  ),
];

// ── Particle ──────────────────────────────────────────────────────────────────
class _Particle {
  double x, y, vx, vy, size, opacity, life, maxLife;
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.opacity,
    required this.life,
    required this.maxLife,
  });
}

// ── Notifier that drives the painter without rebuilding widgets ───────────────
class _ParticleNotifier extends ChangeNotifier {
  final Color color;
  final math.Random _rng = math.Random();
  final List<_Particle> particles = [];
  Size _size = Size.zero;
  Ticker? _ticker;

  _ParticleNotifier(this.color);

  void attach(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick)..start();
  }

  void setSize(Size s) {
    _size = s;
  }

  void _tick(Duration _) {
    if (_size == Size.zero) return;

    if (_rng.nextDouble() < 0.35) _spawn();

    for (final p in particles) {
      p.x += p.vx;
      p.y += p.vy;
      p.vy -= 0.035;
      p.life += 1;
    }
    particles.removeWhere((p) => p.life >= p.maxLife);

    notifyListeners(); // triggers painter repaint only
  }

  void _spawn() {
    final edge = _rng.nextInt(4);
    double x, y;
    switch (edge) {
      case 0:
        x = _rng.nextDouble() * _size.width;
        y = 0;
        break;
      case 1:
        x = _size.width;
        y = _rng.nextDouble() * _size.height;
        break;
      case 2:
        x = _rng.nextDouble() * _size.width;
        y = _size.height;
        break;
      default:
        x = 0;
        y = _rng.nextDouble() * _size.height;
    }
    final angle = _rng.nextDouble() * math.pi * 2;
    final speed = 0.2 + _rng.nextDouble() * 0.5;
    particles.add(
      _Particle(
        x: x,
        y: y,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 0.35,
        size: 1.5 + _rng.nextDouble() * 2.5,
        opacity: 0.4 + _rng.nextDouble() * 0.45,
        life: 0,
        maxLife: 45 + _rng.nextDouble() * 45,
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}

// ── Painter — only this runs on every frame ───────────────────────────────────
class _ParticlePainter extends CustomPainter {
  final _ParticleNotifier notifier;

  _ParticlePainter(this.notifier) : super(repaint: notifier);

  @override
  void paint(Canvas canvas, Size size) {
    notifier.setSize(size);
    for (final p in notifier.particles) {
      final progress = p.life / p.maxLife;
      final paint =
          Paint()
            ..color = notifier.color.withOpacity(p.opacity * (1 - progress))
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.6);
      canvas.drawCircle(Offset(p.x, p.y), p.size * (1 - progress * 0.4), paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter _) => false; // notifier handles it
}

// ── Particle widget ───────────────────────────────────────────────────────────
class _ParticleLayer extends StatefulWidget {
  final Color color;
  const _ParticleLayer({required this.color});

  @override
  State<_ParticleLayer> createState() => _ParticleLayerState();
}

class _ParticleLayerState extends State<_ParticleLayer>
    with SingleTickerProviderStateMixin {
  late final _ParticleNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = _ParticleNotifier(widget.color)..attach(this);
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ParticlePainter(_notifier));
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  BuyTicketPage
// ═════════════════════════════════════════════════════════════════════════════
class BuyTicketPage extends StatefulWidget {
  const BuyTicketPage({super.key});
  @override
  State<BuyTicketPage> createState() => _BuyTicketPageState();
}

class _BuyTicketPageState extends State<BuyTicketPage> {
  late final ApiClient _api;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _api = ApiClient(baseUrl: 'https://metro-dz.onrender.com');
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await AuthStore.readToken();
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
      if (mounted) setState(() => _isLoggedIn = true);
    }
  }

  /*void _handlePurchase(TicketPlan plan, String method) {
    if (!_isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to purchase tickets'),
          backgroundColor: Color(0xFF2979FF),
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (_) => _PaymentSheet(
            name: plan.name,
            price: plan.price,
            glowColor: plan.glowColor,
            method: method,
            onConfirm: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: plan.glowColor),
                      const SizedBox(width: 12),
                      const Text(
                        'Ticket purchased!',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFF0D1B26),
                ),
              );
            },
          ),
    );
  }*/

  void _handlePurchase(TicketPlan plan, String method) {
    if (!_isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to purchase tickets'),
          backgroundColor: Color(0xFF2979FF),
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (_) => _PaymentSheet(
            name: plan.name,
            price: plan.price,
            glowColor: plan.glowColor,
            method: method,
            onConfirm: () async {
              Navigator.pop(context);
              try {
                final res = await _api.post('/api/tickets/purchase', {
                  'ticket_type_id': int.parse(plan.id),
                  'payment_method': method,
                });
                if (res['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: plan.glowColor),
                          const SizedBox(width: 12),
                          const Text(
                            'Ticket purchased!',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      backgroundColor: const Color(0xFF0D1B26),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res['error'] ?? 'Purchase failed'),
                      backgroundColor: Colors.red[800],
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red[800],
                  ),
                );
              }
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080D14),
        elevation: 0,
        title: const Text(
          'Buy Ticket',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        children: [
          const Text(
            'CHOOSE YOUR TICKET',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ..._tickets.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _TicketCard(
                plan: t,
                onPurchase: (m) => _handlePurchase(t, m),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  Ticket Card — completely static widget tree, only canvas repaints
// ═════════════════════════════════════════════════════════════════════════════
class _TicketCard extends StatelessWidget {
  final TicketPlan plan;
  final void Function(String) onPurchase;

  const _TicketCard({required this.plan, required this.onPurchase});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: plan.glowColor.withOpacity(0.28),
            blurRadius: 22,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Static gradient background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    plan.gradientColors[0].withOpacity(0.9),
                    plan.gradientColors[1].withOpacity(0.7),
                    plan.gradientColors[2].withOpacity(0.3),
                  ],
                ),
                border: Border.all(
                  color: plan.glowColor.withOpacity(0.4),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: _buildContent(),
            ),
            // Particle canvas — repaints via Ticker, no widget rebuilds
            Positioned.fill(child: _ParticleLayer(color: plan.glowColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Stack(
      children: [
        Positioned(
          right: -30,
          top: -30,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: plan.glowColor.withOpacity(0.08),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: plan.glowColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: plan.glowColor.withOpacity(0.4),
                      ),
                    ),
                    child: Icon(plan.icon, color: plan.glowColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          plan.nameAr,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${plan.price}',
                        style: TextStyle(
                          color: plan.glowColor,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'DA',
                        style: TextStyle(
                          color: plan.glowColor.withOpacity(0.7),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                plan.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Badge(
                    icon: Icons.access_time,
                    label: plan.validity,
                    color: plan.glowColor,
                  ),
                  const SizedBox(width: 8),
                  _Badge(
                    icon: Icons.directions_transit,
                    label:
                        plan.trips == 999
                            ? 'Unlimited'
                            : '${plan.trips} trip${plan.trips > 1 ? 's' : ''}',
                    color: plan.glowColor,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: List.generate(
                  30,
                  (i) => Expanded(
                    child: Container(
                      height: 1,
                      color:
                          i % 2 == 0
                              ? plan.glowColor.withOpacity(0.3)
                              : Colors.transparent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _BuyButton(
                      label: 'Pay Online',
                      icon: Icons.credit_card,
                      color: plan.glowColor,
                      onTap: () => onPurchase('online'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BuyButton(
                      label: 'Pay Cash',
                      icon: Icons.payments_outlined,
                      color: plan.glowColor,
                      outlined: true,
                      onTap: () => onPurchase('cash'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  Payment Sheet
// ═════════════════════════════════════════════════════════════════════════════
class _PaymentSheet extends StatelessWidget {
  final String name;
  final int price;
  final Color glowColor;
  final String method;
  final VoidCallback onConfirm;

  const _PaymentSheet({
    required this.name,
    required this.price,
    required this.glowColor,
    required this.method,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final isOnline = method == 'online';
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B26),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: glowColor, width: 1.5)),
      ),
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            isOnline ? 'Online Payment' : 'Cash Payment',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: glowColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: glowColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                Text(
                  '$price DA',
                  style: TextStyle(
                    color: glowColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Icon(
                  isOnline ? Icons.info_outline : Icons.store,
                  color: isOnline ? glowColor : Colors.white54,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isOnline
                        ? 'Online payment coming soon. Use cash payment for now.'
                        : 'Pay at any metro station counter. Your ticket will be activated immediately.',
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: isOnline ? null : onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: isOnline ? Colors.white12 : glowColor,
                foregroundColor: isOnline ? Colors.white38 : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isOnline ? 'Coming Soon' : 'Confirm & Activate',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  Reusable widgets
// ═════════════════════════════════════════════════════════════════════════════
class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Badge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool outlined;
  final VoidCallback onTap;

  const _BuyButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color.withOpacity(0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: outlined ? color.withOpacity(0.5) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: outlined ? color : Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: outlined ? color : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
