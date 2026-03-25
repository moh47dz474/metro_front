import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:metro/theme/app_colors.dart';
import 'package:metro/widgets/primary_button.dart';
import 'package:metro/widgets/screen_header.dart';
import 'package:metro/models/station_data.dart';
import 'package:metro/pages/plan_trip_page.dart';
import 'package:metro/pages/buy_ticket_page.dart';
import 'package:metro/pages/real_time_map_page.dart';
import 'package:metro/pages/nfc_entry_page.dart';
import 'package:metro/pages/schedules_page.dart';
import 'package:metro/pages/subscribe_page.dart';
import 'package:metro/pages/ticket_qr_page.dart';
import 'package:metro/pages/ticket_qr_scanner_page.dart';
import 'package:provider/provider.dart';
import '../models/language_provider.dart';
import 'customer_service.dart';
import 'discover.dart';
import 'package:metro/api_client.dart';
import 'package:metro/auth_store.dart';

class MetroMainPage extends StatefulWidget {
  const MetroMainPage({super.key});

  @override
  State<MetroMainPage> createState() => _MetroMainPageState();
}

class _MetroMainPageState extends State<MetroMainPage>
    with TickerProviderStateMixin {
  late final ApiClient _api;
  late Map<String, String> _translations = {};
  late AnimationController _slideController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Animation<Offset> _slideAnimation;
  Timer? _timer;
  String currentTime = '';
  String selectedStation = 'Place des Martyrs';
  bool _isSignedIn = false;
  String _fullName = '';
  DateTime? _subscriptionExpiry;
  bool get _isSubscribed =>
      _subscriptionExpiry != null &&
      !_subscriptionExpiry!.isBefore(DateTime.now());

  List<Map<String, dynamic>> get quickActions {
    final base = <Map<String, dynamic>>[
      {
        'key': 'plan_trip',
        'title': _translations['plan_trip'] ?? 'Plan a trip',
        'icon': Icons.directions_transit_filled,
        'color': AppColors.primary,
      },
      {
        'key': 'buy_ticket',
        'title': _translations['buy_ticket'] ?? 'Buy a ticket',
        'icon': Icons.confirmation_number,
        'color': AppColors.mint,
      },
      {
        'key': 'nearby_stations',
        'title': _translations['nearby_stations'] ?? 'Nearby stations',
        'icon': Icons.map,
        'color': AppColors.primaryLight,
      },
      {
        'key': 'schedules',
        'title': _translations['schedules'] ?? 'Schedules',
        'icon': Icons.schedule,
        'color': Colors.amber,
      },
      {
        'key': 'customer_service',
        'title': _translations['customer_service'] ?? 'Customer service',
        'icon': Icons.help,
        'color': Colors.deepOrange,
      },
    ];
    if (_isSubscribed) {
      base.add({
        'key': 'nfc_entry',
        'title': _translations['nfc_entry'] ?? 'Enter with NFC',
        'icon': Icons.nfc,
        'color': Colors.purple,
      });
    } else {
      base.add({
        'key': 'subscription',
        'title': _translations['subscription'] ?? 'Subscription',
        'icon': Icons.subscriptions,
        'color': Colors.orange,
      });
    }
    base.add({
      'key': 'view_qr',
      'title': _translations['view_qr'] ?? 'My QR Code',
      'icon': Icons.qr_code,
      'color': Colors.teal,
    });
    base.add({
      'key': 'scan_qr',
      'title': _translations['scan_qr'] ?? 'Scan QR',
      'icon': Icons.qr_code_scanner,
      'color': Colors.indigo,
    });
    return base;
  }

  @override
  void initState() {
    super.initState();
    //_api = ApiClient(baseUrl: "https://api.metro.com");
    _api = ApiClient(baseUrl: "https://metro-dz.onrender.com");
    _loadTranslations(); // Load initial translations
    _bootstrapAuthAndData();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
    );
    _slideController.forward();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      setState(() {
        StationData.stationArrivals.forEach((_, arrivals) {
          for (final a in arrivals) {
            final t = int.parse(a['time'].toString().split(' ').first);
            final next = (t + math.Random().nextInt(3) - 1).clamp(1, 15);
            a['time'] = '$next min';
          }
        });
      });
    });
  }

  Future<void> _loadTranslations() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final translations = await languageProvider.loadLanguage(
      languageProvider.locale.languageCode,
    );
    if (mounted) {
      setState(() {
        _translations = translations;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload translations when locale changes
    final languageProvider = Provider.of<LanguageProvider>(context);
    languageProvider.addListener(_loadTranslations);
  }

  Future<void> _bootstrapAuthAndData() async {
    final token = await AuthStore.readToken();
    if (!mounted) return;
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
      try {
        final me = await _api.me();
        if (!mounted) return;
        setState(() {
          _isSignedIn = true;
          _fullName = (me['full_name'] ?? 'User').toString();
          final expiry = me['subscription_expiry'];
          _subscriptionExpiry =
              expiry != null ? DateTime.tryParse(expiry) : null;
        });
      } catch (_) {
        await AuthStore.clear();
        _api.setToken(null);
      }
    }
    try {
      final apiArrivals = await _api.arrivals(selectedStation);
      if (!mounted) return;
      final mapped =
          apiArrivals.map((a) {
            final color = _parseColor(a['color']);
            return {
              'line': a['line'],
              'destination': a['destination'],
              'time': a['time'],
              'color': color ?? AppColors.primary,
            };
          }).toList();
      StationData.stationArrivals[selectedStation] = mapped;
      setState(() {});
    } catch (_) {
      // ignore
    }
  }

  Color? _parseColor(dynamic v) {
    if (v is Color) return v;
    if (v is String && v.isNotEmpty) {
      final hex = v.replaceFirst('#', '');
      if (hex.length == 6 || hex.length == 8) {
        final value = int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
        return Color(value);
      }
    }
    return null;
  }

  void _updateTime() {
    if (!mounted) return;
    final now = DateTime.now();
    setState(
      () =>
          currentTime =
              '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _slideController.dispose();
    Provider.of<LanguageProvider>(
      context,
      listen: false,
    ).removeListener(_loadTranslations);
    super.dispose();
  }

  Future<void> _logout() async {
    await AuthStore.clear();
    _api.setToken(null);
    setState(() {
      _isSignedIn = false;
      _fullName = '';
      _subscriptionExpiry = null;
    });
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _translations['logout_success'] ?? 'Logged out successfully',
          ),
        ),
      );
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(_translations['about'] ?? 'About Metro Algérie'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _translations['metro_algerie_sema'] ?? 'Metro Algérie - SEMA',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _translations['about_description'] ??
                      'Le Métro d’Alger est un système de transport urbain qui facilite la mobilité dans la capitale algérienne. Entré en service depuis lannée 2011, sa gestion, son exploitation et sa maintenance sont assurées depuis l\'année 2020 par la société d\'Exploitation du Métro d’Alger (SEMA).',
                  style: const TextStyle(color: AppColors.onDarkSubtle),
                ),
                const SizedBox(height: 16),
                Text(
                  _translations['version'] ?? 'Version 1.0.0',
                  style: const TextStyle(
                    color: AppColors.onDarkSubtle,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  _translations['ok'] ?? 'OK',
                  style: const TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(_translations['language'] ?? 'Language'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(_translations['english'] ?? 'English'),
                  onTap: () {
                    Provider.of<LanguageProvider>(
                      context,
                      listen: false,
                    ).changeLocale('en');
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text(_translations['arabic'] ?? 'Arabic'),
                  onTap: () {
                    Provider.of<LanguageProvider>(
                      context,
                      listen: false,
                    ).changeLocale('ar');
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text(_translations['frensh'] ?? 'frensh'),
                  onTap: () {
                    Provider.of<LanguageProvider>(
                      context,
                      listen: false,
                    ).changeLocale('fr');
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  _translations['cancel'] ?? 'Cancel',
                  style: const TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      backgroundColor: AppColors.bgDark,
      width: MediaQuery.of(context).size.width * 0.75,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.gold, AppColors.primary],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/logoMetro.png', height: 40),
                      const SizedBox(width: 12),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_isSignedIn) ...[
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Text(
                            _fullName.isNotEmpty
                                ? _fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _fullName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (_isSubscribed)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _translations['subscribed'] ?? 'Subscribed',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      _translations['welcome'] ?? 'Welcome to Metro Algérie',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildDrawerItem(
                      icon: Icons.home,
                      title: _translations['home'] ?? 'Home',
                      onTap: () => Navigator.pop(context),
                    ),
                    _buildDrawerItem(
                      icon: Icons.directions_transit_filled,
                      title: _translations['plan_trip'] ?? 'Plan a trip',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PlanTripPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.confirmation_number,
                      title: _translations['buy_ticket'] ?? 'Buy a ticket',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BuyTicketPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.schedule,
                      title: _translations['schedules'] ?? 'Schedules',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SchedulesPage(),
                          ),
                        );
                      },
                    ),
                    if (_isSubscribed)
                      _buildDrawerItem(
                        icon: Icons.nfc,
                        title: _translations['nfc_entry'] ?? 'Enter with NFC',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NfcEntryPage(),
                            ),
                          );
                        },
                      ),
                    if (!_isSubscribed)
                      _buildDrawerItem(
                        icon: Icons.subscriptions,
                        title: _translations['subscription'] ?? 'Subscription',
                        onTap: () {
                          Navigator.pop(context);
                          if (_isSignedIn) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SubscribePage(),
                              ),
                            );
                          } else {
                            _showLoginDialog();
                          }
                        },
                      ),
                    const Divider(color: Colors.white24),
                    _buildDrawerItem(
                      icon: Icons.language_outlined,
                      title: _translations['language'] ?? 'Language',
                      onTap: () {
                        Navigator.pop(context);
                        _showLanguageDialog();
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.help_outline,
                      title: _translations['help_support'] ?? 'Help & Support',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CustomerServicePage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.info_outline,
                      title: _translations['about'] ?? 'About',
                      onTap: () {
                        Navigator.pop(context);
                        _showAboutDialog();
                      },
                    ),
                    if (_isSignedIn) ...[
                      const Divider(color: Colors.white24),
                      _buildDrawerItem(
                        icon: Icons.logout,
                        title: _translations['logout'] ?? 'Logout',
                        onTap: _logout,
                        textColor: AppColors.danger,
                      ),
                    ] else ...[
                      const Divider(color: Colors.white24),
                      _buildDrawerItem(
                        icon: Icons.login,
                        title: _translations['login'] ?? 'Login',
                        onTap: () {
                          Navigator.pop(context);
                          _showLoginDialog();
                        },
                        textColor: AppColors.primary,
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? Colors.white70, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.white70,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      dense: true,
    );
  }

  Future<bool> _showLoginDialog() async {
    final formKey = GlobalKey<FormState>();
    final emailController = TextEditingController();
    final pwdController = TextEditingController();
    bool obscure = true;
    final success = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: StatefulBuilder(
                builder:
                    (buildCtx, setDialogState) => Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ScreenHeader(
                              title: _translations['welcome'] ?? 'Welcome',
                              subtitle:
                                  _translations['login_to_metro'] ??
                                  'Login to Metro Algérie',
                            ),
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: _translations['email'] ?? 'Email',
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return _translations['email_required'] ??
                                      'Email required';
                                final ok = RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+',
                                ).hasMatch(v);
                                return ok
                                    ? null
                                    : _translations['invalid_email'] ??
                                        'Invalid email';
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: pwdController,
                              obscureText: obscure,
                              decoration: InputDecoration(
                                labelText:
                                    _translations['password'] ?? 'Password',
                                suffixIcon: IconButton(
                                  onPressed:
                                      () => setDialogState(
                                        () => obscure = !obscure,
                                      ),
                                  icon: Icon(
                                    obscure
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator:
                                  (v) =>
                                      (v == null || v.length < 6)
                                          ? _translations['password_min_length'] ??
                                              'Minimum 6 characters'
                                          : null,
                            ),
                            const SizedBox(height: 18),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                child: Text(
                                  _translations['forgot_password'] ??
                                      'Forgot password?',
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            PrimaryButton(
                              label: _translations['login'] ?? 'Login',
                              icon: Icons.login,
                              onPressed: () async {
                                if (formKey.currentState?.validate() ?? false) {
                                  try {
                                    final data = await _api.login(
                                      emailController.text.trim(),
                                      pwdController.text,
                                    );
                                    final token =
                                        (data['token'] ?? '').toString();
                                    if (token.isEmpty) {
                                      throw Exception(
                                        _translations['no_token'] ??
                                            'No token received',
                                      );
                                    }
                                    await AuthStore.saveToken(token);
                                    _api.setToken(token);
                                    final me = await _api.me();
                                    if (!mounted) return;
                                    setState(() {
                                      _isSignedIn = true;
                                      _fullName =
                                          (me['full_name'] ?? 'User')
                                              .toString();
                                      final expiry = me['subscription_expiry'];
                                      _subscriptionExpiry =
                                          expiry != null
                                              ? DateTime.tryParse(expiry)
                                              : null;
                                    });
                                    if (context.mounted)
                                      Navigator.pop(ctx, true);
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${_translations['login_failed'] ?? 'Login failed'}: $e',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                            const SizedBox(height: 14),
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showRegisterDialog();
                                },
                                child: Text(
                                  _translations['create_account'] ??
                                      'No account? Create one!',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ),
            ),
          ),
    );
    emailController.dispose();
    pwdController.dispose();
    return success ?? false;
  }

  Future<bool> _showRegisterDialog() async {
    final formKey = GlobalKey<FormState>();
    final emailController = TextEditingController();
    final fullnameController = TextEditingController();
    final phoneController = TextEditingController();
    final bdController = TextEditingController();
    final pwdController = TextEditingController();
    final pwd2Controller = TextEditingController();
    bool obscure1 = true;
    bool obscure2 = true;
    final success = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: StatefulBuilder(
                builder:
                    (buildCtx, setDialogState) => Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ScreenHeader(
                              title:
                                  _translations['create_account'] ??
                                  'Create an account',
                              subtitle:
                                  _translations['join_metro'] ??
                                  'Join Metro Algérie',
                            ),
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: fullnameController,
                              decoration: InputDecoration(
                                labelText:
                                    _translations['full_name'] ?? 'Full name',
                              ),
                              validator:
                                  (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? _translations['name_required'] ??
                                              'Name required'
                                          : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: emailController,
                              decoration: InputDecoration(
                                labelText: _translations['email'] ?? 'Email',
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return _translations['email_required'] ??
                                      'Email required';
                                final ok = RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+',
                                ).hasMatch(v);
                                return ok
                                    ? null
                                    : _translations['invalid_email'] ??
                                        'Invalid email';
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: phoneController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(),
                              decoration: InputDecoration(
                                labelText:
                                    _translations['phone_number'] ??
                                    'Phone Number',
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: bdController,
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText:
                                    _translations['date_of_birth'] ??
                                    'Date of birth (YYYY-MM-DD)',
                                hintText: 'YYYY-MM-DD',
                                suffixIcon: const Icon(Icons.calendar_today),
                              ),
                              onTap: () async {
                                final DateTime? picked = await showDatePicker(
                                  context: ctx,
                                  initialDate: DateTime(2000),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                  helpText:
                                      _translations['select_birth_date'] ??
                                      'Select your birth date',
                                );
                                if (picked != null) {
                                  final formattedDate =
                                      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                  bdController.text = formattedDate;
                                }
                              },
                              validator:
                                  (v) =>
                                      (v == null || v.isEmpty)
                                          ? _translations['birth_date_required'] ??
                                              'Birth date is required'
                                          : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: pwdController,
                              obscureText: obscure1,
                              decoration: InputDecoration(
                                labelText:
                                    _translations['password'] ?? 'Password',
                                suffixIcon: IconButton(
                                  onPressed:
                                      () => setDialogState(
                                        () => obscure1 = !obscure1,
                                      ),
                                  icon: Icon(
                                    obscure1
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator:
                                  (v) =>
                                      (v == null || v.length < 6)
                                          ? _translations['password_min_length'] ??
                                              'Minimum 6 characters'
                                          : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: pwd2Controller,
                              obscureText: obscure2,
                              decoration: InputDecoration(
                                labelText:
                                    _translations['confirm_password'] ??
                                    'Confirm password',
                                suffixIcon: IconButton(
                                  onPressed:
                                      () => setDialogState(
                                        () => obscure2 = !obscure2,
                                      ),
                                  icon: Icon(
                                    obscure2
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator:
                                  (v) =>
                                      (v != pwdController.text)
                                          ? _translations['password_mismatch'] ??
                                              'Passwords do not match'
                                          : null,
                            ),
                            const SizedBox(height: 20),
                            PrimaryButton(
                              label: _translations['register'] ?? 'Register',
                              icon: Icons.check_circle,
                              onPressed: () async {
                                if (formKey.currentState?.validate() ?? false) {
                                  try {
                                    await _api.register(
                                      fullName: fullnameController.text.trim(),
                                      email: emailController.text.trim(),
                                      phone: phoneController.text.trim(),
                                      password: pwdController.text,
                                      birthDate:
                                          bdController.text.trim().isEmpty
                                              ? null
                                              : bdController.text.trim(),
                                    );
                                    if (!mounted) return;
                                    Navigator.pop(ctx, true);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          _translations['register_success'] ??
                                              'Registered successfully. Please log in.',
                                        ),
                                      ),
                                    );
                                    await _showLoginDialog();
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${_translations['register_failed'] ?? 'Registration failed'}: $e',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                            const SizedBox(height: 14),
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showLoginDialog();
                                },
                                child: Text(
                                  _translations['already_account'] ??
                                      'Already have an account? Log in',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ),
            ),
          ),
    );
    emailController.dispose();
    fullnameController.dispose();
    phoneController.dispose();
    bdController.dispose();
    pwdController.dispose();
    pwd2Controller.dispose();
    return success ?? false;
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(
              _translations['customer_service'] ?? 'Customer Service',
            ),
            content: Text(
              _translations['customer_service_notified'] ??
                  'Customer services have been notified.',
              style: const TextStyle(color: AppColors.onDarkSubtle),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  _translations['ok'] ?? 'OK',
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildSubscriptionButton() {
    if (!_isSignedIn) {
      return PrimaryButton(
        label: _translations['sign_in'] ?? 'Sign in',
        onPressed: _showLoginDialog,
      );
    } else {
      String label;
      if (_subscriptionExpiry == null) {
        label =
            _translations['no_subscription']?.replaceAll('{name}', _fullName) ??
            '$_fullName, you don\'t have a subscription. Get one!';
      } else if (_subscriptionExpiry!.isBefore(DateTime.now())) {
        label =
            _translations['subscription_expired']?.replaceAll(
              '{name}',
              _fullName,
            ) ??
            '$_fullName, your subscription has expired';
      } else {
        final endStr =
            '${_subscriptionExpiry!.day.toString().padLeft(2, '0')}/'
            '${_subscriptionExpiry!.month.toString().padLeft(2, '0')}/'
            '${_subscriptionExpiry!.year}';
        label =
            _translations['subscription_active']
                ?.replaceAll('{name}', _fullName)
                ?.replaceAll('{date}', endStr) ??
            '$_fullName, your subscription ends on $endStr';
      }
      return PrimaryButton(
        label: label,
        onPressed:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SubscribePage()),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final arrivals = StationData.stationArrivals[selectedStation] ?? [];
    final width = MediaQuery.of(context).size.width;
    final showProfile = width > 360;
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildSidebar(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SlideTransition(
                position: _slideAnimation,
                child: _buildHeader(showProfile),
              ),
              const SizedBox(height: 24),
              _buildSubscriptionButton(),
              const SizedBox(height: 24),
              _buildStationSelector(),
              const SizedBox(height: 24),
              _buildUpcomingArrivals(arrivals),
              const SizedBox(height: 24),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool showProfile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(.1)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: Semantics(
                button: true,
                label: _translations['open_menu'] ?? 'Open menu',
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Image.asset('assets/logoMetro.png', height: 35),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _translations['sema'] ?? 'سيما • SEMA',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onDarkSubtle,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _translations['metro_algerie'] ?? 'Metro Algérie',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(.1)),
            ),
            child: Text(
              currentTime,
              style: const TextStyle(
                fontSize: 18,
                fontFeatures: [FontFeature.tabularFigures()],
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _translations['select_station'] ?? 'Select a station',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(.12)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButton<String>(
            value: selectedStation,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: AppColors.bgDark,
            icon: const Icon(Icons.keyboard_arrow_down),
            items:
                StationData.stations
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
            onChanged: (v) async {
              final station = v ?? selectedStation;
              setState(() => selectedStation = station);
              try {
                final apiArrivals = await _api.arrivals(station);
                if (!mounted) return;
                final mapped =
                    apiArrivals.map((a) {
                      final color = _parseColor(a['color']);
                      return {
                        'line': a['line'],
                        'destination': a['destination'],
                        'time': a['time'],
                        'color': color ?? AppColors.primary,
                      };
                    }).toList();
                StationData.stationArrivals[station] = mapped;
                setState(() {});
              } catch (_) {
                // ignore
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _translations['quick_actions'] ?? 'Quick actions',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.5,
          ),
          itemCount: quickActions.length,
          itemBuilder: (_, i) => _actionCard(quickActions[i]),
        ),
      ],
    );
  }

  Widget _actionCard(Map<String, dynamic> action) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          switch (action['key']) {
            case 'plan_trip':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlanTripPage()),
              );
              break;
            case 'buy_ticket':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BuyTicketPage()),
              );
              break;
            case 'nearby_stations':
              final mapUtils = MapsDeepLink();
              try {
                await mapUtils.openMapsSearch("Métro d'Alger stations");
              } catch (e) {
                print('Error: $e');
              }
              break;
            case 'schedules':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SchedulesPage()),
              );
              break;
            case 'customer_service':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomerServicePage()),
              );
              break;
            case 'nfc_entry':
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: action['color'],
                  content: Row(
                    children: [
                      const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _translations['waiting_contract'] ??
                            'Waiting for a contract.',
                      ),
                    ],
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              await Future.delayed(const Duration(milliseconds: 900));
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NfcEntryPage()),
              );
              break;
            case 'subscription':
              if (!_isSignedIn) {
                final success = await _showLoginDialog();
                if (success && mounted) {
                  setState(() {});
                }
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SubscribePage()),
                );
              }
              break;
            case 'view_qr':
              if (!_isSignedIn) {
                final success = await _showLoginDialog();
                if (success && mounted) setState(() {});
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TicketQrPage()),
                );
              }
              break;
            case 'scan_qr':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QRScannerScreen()),
              );
              break;
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(action['icon'], size: 28, color: action['color']),
              const SizedBox(height: 10),
              Text(
                action['title'],
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingArrivals(List<Map<String, dynamic>> arrivals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _translations['upcoming_arrivals']?.replaceAll(
                '{station}',
                selectedStation,
              ) ??
              'Upcoming arrivals • $selectedStation',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListView.separated(
            itemCount: arrivals.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder:
                (_, __) =>
                    Divider(color: Colors.white.withOpacity(.08), height: 1),
            itemBuilder: (_, i) => _arrivalTile(arrivals[i]),
          ),
        ),
      ],
    );
  }

  Widget _arrivalTile(Map<String, dynamic> a) {
    final Color lineColor =
        (a['color'] is Color) ? a['color'] as Color : AppColors.primary;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 6,
        height: double.infinity,
        decoration: BoxDecoration(
          color: lineColor,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      title: Text(
        a['line']?.toString() ?? '',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: lineColor.withOpacity(.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: lineColor.withOpacity(.3)),
        ),
        child: Text(
          a['time'].toString(),
          style: TextStyle(color: lineColor, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
