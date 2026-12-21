/// Kontrol akses berbasis role untuk Smart Breeding System
/// 
/// File ini mendefinisikan permission dan access control untuk setiap role
/// berdasarkan kontrak API yang didefinisikan di docs/kontrak-api-smart-breeding.md
library;

class AccessControl {
  static const String roleAdmin = 'admin';
  static const String rolePeternak = 'peternak';

  // ========== PERMISSIONS PER MODUL ==========

  /// Modul 1 - Manajemen Data Domba
  static bool canViewDomba(String? role) => _isAuthenticated(role);
  static bool canAddDomba(String? role) => _isAuthenticated(role); // Peternak buat dengan status pending
  static bool canEditDomba(String? role) => role == roleAdmin; // Hanya admin
  static bool canVerifyDomba(String? role) => role == roleAdmin; // Hanya admin
  static bool canDeactivateDomba(String? role) => role == roleAdmin; // Hanya admin
  static bool canImportDomba(String? role) => role == roleAdmin; // Hanya admin

  /// Modul 2 - Pedigree Viewer
  static bool canViewPedigree(String? role) => _isAuthenticated(role);

  /// Modul 3 - Pencatatan Performa
  static bool canViewPerforma(String? role) => _isAuthenticated(role);
  static bool canAddPerforma(String? role) => _isAuthenticated(role);

  /// Modul 4 - Riwayat Perkawinan
  static bool canViewPerkawinan(String? role) => _isAuthenticated(role);
  static bool canAddPerkawinan(String? role) => _isAuthenticated(role);
  static bool canReportKelahiran(String? role) => _isAuthenticated(role);

  /// Modul 7 - Kekerabatan & Rekomendasi
  static bool canCheckKekerabatan(String? role) => _isAuthenticated(role);
  static bool canViewRekomendasi(String? role) => _isAuthenticated(role);

  /// Modul 6 - Dashboard
  static bool canViewDashboard(String? role) => _isAuthenticated(role);

  /// Modul 8 - Manajemen Pengguna
  static bool canViewUsers(String? role) => role == roleAdmin; // Hanya admin
  static bool canAddUser(String? role) => role == roleAdmin; // Hanya admin
  static bool canEditUser(String? role) => role == roleAdmin; // Hanya admin

  /// Modul Audit Log
  static bool canViewAuditLog(String? role) => role == roleAdmin; // Hanya admin

  // ========== MENU & NAVIGATION PERMISSIONS ==========

  /// Cek apakah menu admin (verifikasi, manajemen user) bisa diakses
  static bool canAccessAdminMenu(String? role) => role == roleAdmin;

  /// Cek apakah tombol verifikasi massal bisa diakses
  static bool canAccessBulkVerification(String? role) => role == roleAdmin;

  /// Cek apakah bisa mengakses fitur import CSV
  static bool canAccessImportFeature(String? role) => role == roleAdmin;

  /// Cek apakah bisa edit data domba yang sudah terverifikasi
  static bool canAccessEditVerifiedDomba(String? role) => role == roleAdmin;

  // ========== HELPER METHODS ==========

  static bool _isAuthenticated(String? role) {
    return role != null && (role == roleAdmin || role == rolePeternak);
  }

  /// Mendapatkan label role dalam Bahasa Indonesia
  static String getRoleLabel(String? role) {
    switch (role) {
      case roleAdmin:
        return 'Admin';
      case rolePeternak:
        return 'Peternak';
      default:
        return 'Tidak Diketahui';
    }
  }

  /// Mendapatkan deskripsi role
  static String getRoleDescription(String? role) {
    switch (role) {
      case roleAdmin:
        return 'Akses penuh: verifikasi, edit, manajemen pengguna, dan audit log';
      case rolePeternak:
        return 'Pencatatan data domba, performa, dan perkawinan';
      default:
        return '';
    }
  }

  /// Validasi apakah user memiliki akses ke action tertentu
  /// Mengembalikan error message jika tidak memiliki akses
  static String? validateAccess(String? role, String action) {
    if (role == null) {
      return 'Anda harus login untuk melakukan aksi ini';
    }

    switch (action) {
      case 'edit_domba':
        return canEditDomba(role) 
            ? null 
            : 'Hanya Admin yang dapat mengedit data domba';
      
      case 'verify_domba':
        return canVerifyDomba(role) 
            ? null 
            : 'Hanya Admin yang dapat memverifikasi entri domba';
      
      case 'deactivate_domba':
        return canDeactivateDomba(role) 
            ? null 
            : 'Hanya Admin yang dapat menonaktifkan domba';
      
      case 'import_domba':
        return canImportDomba(role) 
            ? null 
            : 'Hanya Admin yang dapat mengimpor data domba';
      
      case 'manage_users':
        return canViewUsers(role) 
            ? null 
            : 'Hanya Admin yang dapat mengakses manajemen pengguna';
      
      case 'view_audit_log':
        return canViewAuditLog(role) 
            ? null 
            : 'Hanya Admin yang dapat mengakses audit log';
      
      default:
        return 'Aksi tidak valid';
    }
  }
}
