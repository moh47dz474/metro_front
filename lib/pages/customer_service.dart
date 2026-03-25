import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:metro/theme/app_colors.dart';
import 'package:metro/widgets/primary_button.dart';
import 'package:metro/widgets/screen_header.dart';
import 'package:dio/dio.dart';

import 'dart:async' show unawaited;
import 'package:metro/main.dart';
import 'package:provider/provider.dart' show Provider;
import 'package:url_launcher/url_launcher.dart';

import '../models/language_provider.dart' show LanguageProvider;

String apiBaseUrl() {
  return "https://metro-dz.onrender.com";
}

class CustomerServicePage extends StatefulWidget {
  const CustomerServicePage({super.key});

  @override
  State<CustomerServicePage> createState() => _CustomerServicePageState();
}

class _CustomerServicePageState extends State<CustomerServicePage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Map<String, String> _translations = {};
  late Animation<double> _fadeAnimation;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedCategory = 'General Inquiry';
  bool _isSubmitting = false;

  final List<String> _categories = [
    'General Inquiry',
    'Technical Support',
    'Payment Issues',
    'Lost & Found',
    'Schedule Information',
    'Accessibility',
    'Complaints',
    'Suggestions',
    'Emergency Report',
  ];

  final List<Map<String, dynamic>> _contactMethods = [
    {
      'title': 'Phone Support',
      'subtitle': '24/7 Available',
      'value': '+213 237 16 232',
      'icon': Icons.phone,
      'color': Colors.green,
      'action': 'call',
    },
    {
      'title': 'Emergency Hotline',
      'subtitle': 'For urgent situations',
      'value': '1548',
      'icon': Icons.emergency,
      'color': AppColors.danger,
      'action': 'call',
    },
    {
      'title': 'Email Support',
      'subtitle': 'Response within 24h',
      'value': 'contact@metro-eldjazair.com,',
      'icon': Icons.email,
      'color': AppColors.primary,
      'action': 'email',
    },
    {
      'title': 'WhatsApp',
      'subtitle': 'Chat with us',
      'value': '+213 7709 61 672 ',
      'icon': Icons.chat,
      'color': Colors.green,
      'action': 'whatsapp',
    },
  ];

  final List<Map<String, dynamic>> _faqItems = [
    {
      'question': 'How do I buy a metro ticket?',
      'answer':
          'You can buy tickets through our app, at station ticket machines, or at ticket counters. Digital tickets are available for registered users.',
    },
    {
      'question': 'What are the operating hours?',
      'answer':
          'Metro services run from 5:30 AM to 11:30 PM, All days of the week.',
    },
    {
      'question': 'How do I report a lost item?',
      'answer':
          'Contact our lost & found department. Provide details about when and where you lost the item.',
    },
    {
      'question': 'How do I access real-time schedules?',
      'answer':
          'in the front page select the station you are in, or check the digital displays at stations for live arrival information.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleContactAction(String action, String value) async {
    switch (action) {
      case 'call':
        _showActionDialog('Call', 'Do you want to call $value?', () {
          launch('tel:$value');
          _showSuccessSnackbar('Opening phone app...');
        });
        break;
      case 'email':
        _showActionDialog(
          'Email',
          'Do you want to send an email to $value?',
          () {
            _showSuccessSnackbar('Opening email app...');
          },
        );
        break;
      case 'whatsapp':
        _showActionDialog('WhatsApp', 'Do you want to chat on WhatsApp?', () {
          _showSuccessSnackbar('Opening WhatsApp...');
        });
        break;
    }
  }

  void _showActionDialog(String title, String message, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(title),
            content: Text(
              message,
              style: const TextStyle(color: AppColors.onDarkSubtle),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onConfirm();
                },
                child: Text(
                  title,
                  style: const TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _showSuccessSnackbar('Copied to clipboard: $text');
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: apiBaseUrl(),
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final res = await dio.post(
        '/api/support/send',
        data: {
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone':
              _phoneController.text.trim().isEmpty
                  ? null
                  : _phoneController.text.trim(),
          'category': _selectedCategory,
          'subject': _subjectController.text.trim(),
          'message': _messageController.text.trim(),
        },
      );

      if (!mounted) return;
      if (res.statusCode == 200 && (res.data['ok'] == true)) {
        // Clear form
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _subjectController.clear();
        _messageController.clear();
        setState(() => _selectedCategory = 'General Inquiry');
        _showSuccessDialog();
      } else {
        _showSuccessSnackbar('Could not send message. Please try again.');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Send failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.green, size: 28),
                SizedBox(width: 12),
                Text('Message Sent!'),
              ],
            ),
            content: const Text(
              'Thank you for contacting us. Our support team will get back to you within 24 hours.',
              style: TextStyle(color: AppColors.onDarkSubtle),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'OK',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Customer Service',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(
                title: 'How can we help you?',
                subtitle: 'Choose the best way to reach our support team',
              ),
              const SizedBox(height: 32),
              _buildContactMethods(),
              const SizedBox(height: 32),
              _buildContactForm(),
              const SizedBox(height: 32),
              _buildFAQSection(),
              const SizedBox(height: 32),
              _buildEmergencyInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Methods',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        ...List.generate(_contactMethods.length, (index) {
          final method = _contactMethods[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: method['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(method['icon'], color: method['color'], size: 24),
                ),
                title: Text(
                  method['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method['subtitle'],
                      style: const TextStyle(color: AppColors.onDarkSubtle),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      method['value'],
                      style: TextStyle(
                        color: method['color'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.copy, size: 20),
                      onPressed: () => _copyToClipboard(method['value']),
                    ),
                    IconButton(
                      icon: const Icon(Icons.launch, size: 20),
                      onPressed:
                          () => _handleContactAction(
                            method['action'],
                            method['value'],
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildContactForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Send us a message',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email *',
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!RegExp(
                              r'^[^@]+@[^@]+\.[^@]+',
                            ).hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category *',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items:
                        _categories
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _subjectController,
                    decoration: const InputDecoration(
                      labelText: 'Subject *',
                      prefixIcon: Icon(Icons.subject),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a subject';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Message *',
                      prefixIcon: Icon(Icons.message),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your message';
                      }
                      if (value.trim().length < 10) {
                        return 'Message must be at least 10 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: _isSubmitting ? 'Sending...' : 'Send Message',
                      icon: _isSubmitting ? null : Icons.send,
                      // FIX: always provide a non-null VoidCallback
                      onPressed:
                          _isSubmitting
                              ? () {} // no-op while "disabled"
                              : () {
                                unawaited(_submitForm());
                              }, // sync wrapper
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Frequently Asked Questions',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        ...List.generate(_faqItems.length, (index) {
          final faq = _faqItems[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              backgroundColor: AppColors.surface,
              collapsedBackgroundColor: AppColors.surface,
              title: Text(
                faq['question'],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    faq['answer'],
                    style: const TextStyle(color: AppColors.onDarkSubtle),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEmergencyInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.warning, color: AppColors.danger, size: 24),
              SizedBox(width: 12),
              Text(
                'Emergency Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'In case of emergency while using metro services:',
            style: TextStyle(color: AppColors.onDarkSubtle),
          ),
          const SizedBox(height: 8),
          const Text(
            '• Press emergency button in metro cars or in the station\n'
            '• Contact station security\n'
            '• Call emergency hotline: 1548\n',
            style: TextStyle(color: AppColors.onDarkSubtle),
          ),
          SizedBox(width: double.infinity),
        ],
      ),
    );
  }
}
