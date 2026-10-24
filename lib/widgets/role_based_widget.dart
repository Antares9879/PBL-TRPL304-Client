import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../core/access_control.dart';

/// Widget yang hanya ditampilkan jika user memiliki role yang sesuai
class RoleBasedWidget extends ConsumerWidget {
  final String? requiredRole;
  final Widget child;
  final Widget? fallback;
  final bool Function(String?)? customCheck;

  const RoleBasedWidget({
    super.key,
    this.requiredRole,
    required this.child,
    this.fallback,
    this.customCheck,
  }) : assert(requiredRole != null || customCheck != null, 
         'Either requiredRole or customCheck must be provided');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final userRole = user?.role;

    bool hasAccess = false;
    
    if (customCheck != null) {
      hasAccess = customCheck!(userRole);
    } else if (requiredRole != null) {
      hasAccess = userRole == requiredRole;
    }

    if (hasAccess) {
      return child;
    }

    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget button yang disabled jika user tidak memiliki akses
class RoleBasedButton extends ConsumerWidget {
  final String action;
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final bool showDisabledReason;

  const RoleBasedButton({
    super.key,
    required this.action,
    required this.child,
    this.onPressed,
    this.style,
    this.showDisabledReason = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final userRole = user?.role;
    final accessError = AccessControl.validateAccess(userRole, action);

    if (accessError != null) {
      return Tooltip(
        message: showDisabledReason ? accessError : 'Akses ditolak',
        child: ElevatedButton(
          onPressed: null,
          style: style,
          child: child,
        ),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
  }
}

/// Widget untuk menampilkan peringatan akses ditolak
class AccessDeniedWidget extends StatelessWidget {
  final String? message;
  final IconData icon;

  const AccessDeniedWidget({
    super.key,
    this.message,
    this.icon = Icons.lock_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFCCCC), width: 2),
              ),
              child: Icon(
                icon,
                size: 48,
                color: const Color(0xFFBA281C),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Akses Ditolak',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B2C1A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message ?? 'Anda tidak memiliki izin untuk mengakses halaman ini.\nHubungi administrator jika Anda memerlukan akses.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF70806F),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Kembali'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2C432B),
                side: const BorderSide(color: Color(0xFFCCDACC)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mixin untuk melindungi screen dengan access control
mixin AccessControlMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Override method ini untuk menentukan check akses yang diperlukan
  bool checkAccess(String? userRole);

  /// Override method ini untuk custom error message
  String getAccessDeniedMessage() {
    return 'Anda tidak memiliki izin untuk mengakses halaman ini';
  }

  /// Panggil method ini di build() untuk mengecek akses
  Widget buildWithAccessControl(Widget Function() builder) {
    final user = ref.watch(authProvider).user;
    final userRole = user?.role;

    if (!checkAccess(userRole)) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAFCFA),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFAFCFA),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1B2C1A)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Akses Ditolak',
            style: TextStyle(
              color: Color(0xFF1B2C1A),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: AccessDeniedWidget(message: getAccessDeniedMessage()),
      );
    }

    return builder();
  }
}
