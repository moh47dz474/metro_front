import 'package:flutter/material.dart';
import 'package:metro/api_client.dart';
import 'package:metro/auth_store.dart';

// ── Subscription plan model ───────────────────────────────────────────────────
class SubscriptionPlan {
  final String id;
  final String category;
  final String categoryAr;
  final String name;
  final String nameAr;
  final int price;
  final String duration;
  final Color glowColor;
  final List<Color> gradientColors;
  final IconData icon;

  const SubscriptionPlan({
    required this.id,
    required this.category,
    required this.categoryAr,
    required this.name,
    required this.nameAr,
    required this.price,
    required this.duration,
    required this.glowColor,
    required this.gradientColors,
    required this.icon,
  });
}

const _subscriptions = [
  // Scolaire
  SubscriptionPlan(
    id: 'scolaire_monthly',
    category: 'Scolaire',
    categoryAr: 'مدرسي',
    name: 'Monthly',
    nameAr: 'شهري',
    price: 400,
    duration: 'monthly',
    glowColor: Color(0xFF00BCD4),
    gradientColors: [Color(0xFF006064), Color(0xFF00BCD4), Color(0xFF80DEEA)],
    icon: Icons.school_outlined,
  ),
  SubscriptionPlan(
    id: 'scolaire_yearly',
    category: 'Scolaire',
    categoryAr: 'مدرسي',
    name: 'Yearly',
    nameAr: 'سنوي',
    price: 4000,
    duration: 'yearly',
    glowColor: Color(0xFF00BCD4),
    gradientColors: [Color(0xFF006064), Color(0xFF00BCD4), Color(0xFF80DEEA)],
    icon: Icons.school_outlined,
  ),
  // Student
  SubscriptionPlan(
    id: 'student_monthly',
    category: 'Student',
    categoryAr: 'طالب',
    name: 'Monthly',
    nameAr: 'شهري',
    price: 700,
    duration: 'monthly',
    glowColor: Color(0xFF76FF03),
    gradientColors: [Color(0xFF33691E), Color(0xFF76FF03), Color(0xFFCCFF90)],
    icon: Icons.menu_book_outlined,
  ),
  SubscriptionPlan(
    id: 'student_yearly',
    category: 'Student',
    categoryAr: 'طالب',
    name: 'Yearly',
    nameAr: 'سنوي',
    price: 7000,
    duration: 'yearly',
    glowColor: Color(0xFF76FF03),
    gradientColors: [Color(0xFF33691E), Color(0xFF76FF03), Color(0xFFCCFF90)],
    icon: Icons.menu_book_outlined,
  ),
  // Teenagers
  SubscriptionPlan(
    id: 'teenagers_monthly',
    category: 'Teenagers',
    categoryAr: 'شباب',
    name: 'Monthly',
    nameAr: 'شهري',
    price: 1200,
    duration: 'monthly',
    glowColor: Color(0xFFFF4081),
    gradientColors: [Color(0xFF880E4F), Color(0xFFFF4081), Color(0xFFFF80AB)],
    icon: Icons.people_outlined,
  ),
  // All Public
  SubscriptionPlan(
    id: 'public_weekly',
    category: 'All Public',
    categoryAr: 'عام',
    name: 'Weekly',
    nameAr: 'أسبوعي',
    price: 540,
    duration: 'weekly',
    glowColor: Color(0xFFFFD600),
    gradientColors: [Color(0xFFF57F17), Color(0xFFFFD600), Color(0xFFFFF59D)],
    icon: Icons.public_outlined,
  ),
  SubscriptionPlan(
    id: 'public_monthly',
    category: 'All Public',
    categoryAr: 'عام',
    name: 'Monthly',
    nameAr: 'شهري',
    price: 1820,
    duration: 'monthly',
    glowColor: Color(0xFFFFD600),
    gradientColors: [Color(0xFFF57F17), Color(0xFFFFD600), Color(0xFFFFF59D)],
    icon: Icons.public_outlined,
  ),
  // Senior
  SubscriptionPlan(
    id: 'senior_monthly',
    category: 'Senior',
    categoryAr: 'كبار السن',
    name: 'Monthly',
    nameAr: 'شهري',
    price: 1000,
    duration: 'monthly',
    glowColor: Color(0xFFE040FB),
    gradientColors: [Color(0xFF4A148C), Color(0xFFE040FB), Color(0xFFEA80FC)],
    icon: Icons.elderly_outlined,
  ),
];

// ═════════════════════════════════════════════════════════════════════════════
//  SubscribePage
// ═════════════════════════════════════════════════════════════════════════════
class SubscribePage extends StatefulWidget {
  const SubscribePage({super.key});

  @override
  State<SubscribePage> createState() => _SubscribePageState();
}

class _SubscribePageState extends State<SubscribePage> {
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

  /*void _handlePurchase(SubscriptionPlan plan, String method) {
    if (!_isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to subscribe'),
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
            name: '${plan.category} — ${plan.name}',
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
                        'Subscription activated!',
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

  void _handlePurchase(SubscriptionPlan plan, String method) {
    if (!_isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to subscribe'),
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
            name: '${plan.category} — ${plan.name}',
            price: plan.price,
            glowColor: plan.glowColor,
            method: method,
            onConfirm: () async {
              Navigator.pop(context);
              try {
                final res = await _api.post('/api/subscriptions/purchase', {
                  'plan_id': plan.id,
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
                            'Subscription activated!',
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
    // Group by category
    final Map<String, List<SubscriptionPlan>> grouped = {};
    for (final s in _subscriptions) {
      grouped.putIfAbsent(s.category, () => []).add(s);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF080D14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080D14),
        elevation: 0,
        title: const Text(
          'Subscriptions',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        children: [
          const Text(
            'CHOOSE YOUR PLAN',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...grouped.entries.map(
            (entry) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, top: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: entry.value.first.glowColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        entry.value.first.icon,
                        color: entry.value.first.glowColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.key,
                        style: TextStyle(
                          color: entry.value.first.glowColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.value.first.categoryAr,
                        style: TextStyle(
                          color: entry.value.first.glowColor.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                ...entry.value.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SubscriptionCard(
                      plan: s,
                      onPurchase: (method) => _handlePurchase(s, method),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  Subscription Card
// ═════════════════════════════════════════════════════════════════════════════
class _SubscriptionCard extends StatefulWidget {
  final SubscriptionPlan plan;
  final void Function(String method) onPurchase;

  const _SubscriptionCard({required this.plan, required this.onPurchase});

  @override
  State<_SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<_SubscriptionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);
  late final Animation<double> _glow = Tween<double>(
    begin: 0.3,
    end: 0.8,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _durationLabel(String duration) {
    switch (duration) {
      case 'weekly':
        return '7 days';
      case 'monthly':
        return '30 days';
      case 'yearly':
        return '365 days';
      default:
        return duration;
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    return AnimatedBuilder(
      animation: _glow,
      builder:
          (_, __) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: plan.glowColor.withOpacity(0.25 * _glow.value),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    plan.gradientColors[0].withOpacity(0.7),
                    plan.gradientColors[1].withOpacity(0.4),
                    const Color(0xFF0D1B26),
                  ],
                ),
                border: Border.all(
                  color: plan.glowColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              plan.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              plan.nameAr,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _Badge(
                          icon: Icons.calendar_today,
                          label: _durationLabel(plan.duration),
                          color: plan.glowColor,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${plan.price} DA',
                        style: TextStyle(
                          color: plan.glowColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _SmallButton(
                            label: 'Online',
                            icon: Icons.credit_card,
                            color: plan.glowColor,
                            filled: true,
                            onTap: () => widget.onPurchase('online'),
                          ),
                          const SizedBox(width: 6),
                          _SmallButton(
                            label: 'Cash',
                            icon: Icons.payments_outlined,
                            color: plan.glowColor,
                            filled: false,
                            onTap: () => widget.onPurchase('cash'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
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
                        : 'Pay at any metro station counter. Your subscription will be activated immediately.',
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

class _SmallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool filled;
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: filled ? color.withOpacity(0.5) : color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: filled ? color : Colors.white54, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: filled ? color : Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
