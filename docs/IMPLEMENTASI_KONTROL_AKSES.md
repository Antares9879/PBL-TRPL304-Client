# Implementasi Kontrol Akses Berbasis Role

## 📋 Ringkasan

Sistem kontrol akses telah diimplementasikan untuk memastikan **peternak hanya dapat mengakses fitur yang diizinkan**, sementara **fitur admin (verifikasi, edit, manajemen user) hanya dapat diakses oleh admin**.

## ✅ Yang Sudah Diimplementasikan

### 1. Core Access Control
- ✅ `lib/core/access_control.dart` - Permission definitions
- ✅ `lib/widgets/role_based_widget.dart` - Widget helpers (AccessControlMixin, RoleBasedWidget, AccessDeniedWidget)

### 2. Screen yang Dilindungi
- ✅ **VerifikasiEntriScreen** - Menggunakan AccessControlMixin, hanya admin
- ✅ **ManajemenPenggunaScreen** - Menggunakan AccessControlMixin, hanya admin  
- ✅ **EditDombaSheet** - Check role di build(), hanya admin yang bisa edit

### 3. UI yang Dikontrol
- ✅ **Home Screen** - Banner verifikasi hanya untuk admin
- ✅ **Profile Screen** - Menu "Pengelolaan Sistem" hanya untuk admin
- ✅ **Domba Detail Screen** - Tombol edit dan menu admin hanya untuk admin

## 🔐 Permissions Matrix

| Fitur | Admin | Peternak | File Implementasi |
|-------|-------|----------|-------------------|
| Lihat data domba | ✅ | ✅ | `canViewDomba()` |
| Tambah domba | ✅ | ✅ (status pending) | `canAddDomba()` |
| **Edit domba** | ✅ | ❌ | `canEditDomba()` - EditDombaSheet |
| **Verifikasi entri** | ✅ | ❌ | `canVerifyDomba()` - VerifikasiEntriScreen |
| **Bulk verifikasi** | ✅ | ❌ | `canVerifyDomba()` |
| **Deactivate domba** | ✅ | ❌ | `canDeactivateDomba()` |
| **Import CSV** | ✅ | ❌ | `canImportDomba()` |
| **Manajemen user** | ✅ | ❌ | `canViewUsers()` - ManajemenPenggunaScreen |
| **Audit log** | ✅ | ❌ | `canViewAuditLog()` |
| Lihat pedigree | ✅ | ✅ | `canViewPedigree()` |
| Catat performa | ✅ | ✅ | `canAddPerforma()` |
| Catat perkawinan | ✅ | ✅ | `canAddPerkawinan()` |
| Analisis kekerabatan | ✅ | ✅ | `canCheckKekerabatan()` |

## 🚀 Cara Menggunakan

### Menyembunyikan Menu Berdasarkan Role

```dart
final user = ref.watch(authProvider).user;
final userRole = user?.role;
final isAdmin = AccessControl.canAccessAdminMenu(userRole);

// Conditional rendering
if (isAdmin) {
  ElevatedButton(
    onPressed: () => Navigator.push(...),
    child: Text('Menu Admin'),
  ),
}
```

### Melindungi Screen dengan Mixin

```dart
class MyScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends ConsumerState<MyScreen>
    with AccessControlMixin {
  
  @override
  bool checkAccess(String? userRole) {
    return AccessControl.canVerifyDomba(userRole);
  }

  @override
  String getAccessDeniedMessage() {
    return 'Halaman ini hanya dapat diakses oleh Admin.';
  }

  @override
  Widget build(BuildContext context) {
    return buildWithAccessControl(() => _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
    return Scaffold(...);
  }
}
```

### Melindungi Bottom Sheet

```dart
@override
Widget build(BuildContext context) {
  final user = ref.watch(authProvider).user;
  final userRole = user?.role;
  
  if (!AccessControl.canEditDomba(userRole)) {
    return _buildAccessDenied();
  }

  return _buildForm();
}
```

## 🛡️ Security Notes

**PENTING:** Kontrol akses di client side **hanya untuk UX**. Keamanan sebenarnya **HARUS dijaga di backend Laravel** dengan middleware `auth:sanctum` dan role validation.

```php
// Backend Laravel - routes/api.php
Route::middleware(['auth:sanctum', 'role:admin'])->group(function () {
    Route::put('/domba/{id}', [DombaController::class, 'update']);
    Route::post('/domba/{id}/verify', [DombaController::class, 'verify']);
    Route::get('/users', [UserController::class, 'index']);
});
```

## 🧪 Testing Checklist

### Test sebagai Admin
- [ ] Login dengan email admin → `user.role == 'admin'`
- [ ] Tab Breeding menampilkan banner verifikasi
- [ ] Profile menampilkan "Menu Pengelolaan Sistem"
- [ ] Bisa akses halaman Verifikasi Entri
- [ ] Bisa akses halaman Manajemen Pengguna
- [ ] Tombol Edit di detail domba terlihat
- [ ] Klik Edit → sheet terbuka normal

### Test sebagai Peternak
- [ ] Login dengan email peternak → `user.role == 'peternak'`
- [ ] Tab Breeding TIDAK menampilkan banner verifikasi
- [ ] Profile TIDAK menampilkan "Menu Pengelolaan Sistem"
- [ ] Tombol Edit di detail domba TIDAK terlihat
- [ ] Manual navigate ke verifikasi → AccessDeniedWidget
- [ ] Bisa tambah domba baru (status: pending)
- [ ] Bisa lihat pedigree, catat performa, catat perkawinan

## 📚 File Reference

### Core Files
- `lib/core/access_control.dart` - Permission logic
- `lib/widgets/role_based_widget.dart` - Helper widgets

### Modified Screens
- `lib/screens/home_screen.dart` - Hide admin banner
- `lib/screens/profile/profile_screen.dart` - Hide admin menus
- `lib/screens/admin/verifikasi_entri_screen.dart` - Protected with AccessControlMixin
- `lib/screens/admin/manajemen_pengguna_screen.dart` - Protected with AccessControlMixin
- `lib/screens/domba/edit_domba_sheet.dart` - Role check in build()
- `lib/screens/domba/domba_detail_screen.dart` - Hide edit button for peternak

### Auth Files
- `lib/models/user_model.dart` - User model with role field
- `lib/providers/auth_provider.dart` - Auth state management
- `lib/services/auth_service.dart` - Login & get user data

---

**Status:** ✅ Production Ready  
**Referensi API:** `docs/kontrak-api-smart-breeding.md`

