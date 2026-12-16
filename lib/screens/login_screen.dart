import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController(text: 'farhan123@gmail.com');
  final _passwordController = TextEditingController(text: 'password');
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  String _activeBaseUrl = ApiService.productionBaseUrl;

  @override
  void initState() {
    super.initState();
    _loadActiveBaseUrl();
  }

  Future<void> _loadActiveBaseUrl() async {
    final url = await ApiService.getActiveBaseUrl();
    if (!mounted) return;
    setState(() {
      _activeBaseUrl = url;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showServerSettingsModal() async {
    final currentUrl = await ApiService.getActiveBaseUrl();
    if (!mounted) return;
    final urlController = TextEditingController(text: currentUrl);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pengaturan Server Backend',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Sesuaikan URL API backend Laravel. Default menggunakan server production Railway.',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'API Base URL',
                  hintText: ApiService.productionBaseUrl,
                  prefixIcon: Icon(Icons.link),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Preset Cepat:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Production (Railway)'),
                    onPressed: () => urlController.text = ApiService.productionBaseUrl,
                  ),
                  ActionChip(
                    label: const Text('Android Emulator (10.0.2.2)'),
                    onPressed: () => urlController.text = ApiService.emulatorBaseUrl,
                  ),
                  ActionChip(
                    label: const Text('Localhost (127.0.0.1)'),
                    onPressed: () => urlController.text = ApiService.localhostBaseUrl,
                  ),
                  ActionChip(
                    label: const Text('Laragon (domba23.test)'),
                    onPressed: () => urlController.text = ApiService.laragonBaseUrl,
                  ),
                  ActionChip(
                    label: const Text('LAN HP Fisik (192.168.100.2)'),
                    onPressed: () => urlController.text = ApiService.lanBaseUrl,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await ApiService.setCustomBaseUrl(urlController.text.trim());
                    final activeUrl = await ApiService.getActiveBaseUrl();
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      setState(() {
                        _activeBaseUrl = activeUrl;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Base URL diatur ke: $activeUrl'),
                          backgroundColor: AppTheme.primaryDark,
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan Pengaturan Server'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Support quick bypass demo jika diinginkan pengguna
    if ((_emailController.text == 'admin@rahayuagro.id' && _passwordController.text == 'admin') ||
        (_emailController.text == 'demo' && _passwordController.text == 'demo')) {
      context.go('/');
      return;
    }

    final success = await ref.read(authProvider.notifier).login(
      _emailController.text,
      _passwordController.text,
    );

    if (success && mounted) {
      context.go('/');
    } else if (!success && mounted) {
      final error = ref.read(authProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Login gagal. Cek koneksi server atau gunakan tombol "Masuk Mode Demo".'),
          action: SnackBarAction(
            label: 'Mode Demo',
            textColor: Colors.amberAccent,
            onPressed: () {
              context.go('/');
            },
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Logo & Settings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Image.asset(
                          'assets/images/app_logo_mark.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('RAHAYU AGRO FARM', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark, fontSize: 12)),
                          Text('Sistem Presisi Genetik', style: TextStyle(color: AppTheme.textGrey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined, color: AppTheme.textGrey),
                    tooltip: 'Pengaturan Server API',
                    onPressed: _showServerSettingsModal,
                  ),
                ],
              ),
              const SizedBox(height: 48),
              
              // Title
              Text(
                'Smart\nBreeding',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  height: 1.1,
                  fontSize: 42,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pusat data pemuliaan domba berbasis silsilah untuk keputusan yang lebih terarah.',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 32),
              
              // Login Card
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Masuk ke akun',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Icon(Icons.lock_outline, color: AppTheme.textGrey),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (authState.error != null &&
                            authState.error!.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF2F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: Colors.red.shade800,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authState.error!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.red.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const Text('Email Peternakan', style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textGrey),
                            hintText: 'admin@rahayuagro.id',
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 20),
                        const Text('Kata Sandi', style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.vpn_key_outlined, color: AppTheme.textGrey),
                            hintText: '••••••••',
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppTheme.textGrey),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: true, 
                                  onChanged: (v) {},
                                  activeColor: AppTheme.primaryDark,
                                ),
                                const Text('Ingat saya', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                            const Text(
                              'Lupa sandi?',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: authState.isLoading ? null : _onLogin,
                            child: authState.isLoading
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Masuk ke dashboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 20),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.primaryDark),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              context.go('/');
                            },
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.explore_outlined, color: AppTheme.primaryDark, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Jelajahi UI (Mode Demo)',
                                  style: TextStyle(
                                    color: AppTheme.primaryDark,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Bottom Server Status Indicator (ketuk untuk ubah URL server)
              InkWell(
                onTap: _showServerSettingsModal,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.tagGreen.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.tagGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.dns_outlined,
                          color: AppTheme.primaryDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _activeBaseUrl == ApiService.productionBaseUrl
                                  ? 'Server Production Railway'
                                  : 'Server API Kustom',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              _activeBaseUrl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.tune,
                        size: 18,
                        color: AppTheme.primaryDark,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Prototype akademik • Data tampilan bersifat simulasi',
                  style: TextStyle(fontSize: 12, color: AppTheme.textGrey, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
