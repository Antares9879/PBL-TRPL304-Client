import 'package:flutter_test/flutter_test.dart';
import 'package:smartbreeding_app/models/domba_model.dart';

DombaModel _domba({
  String? sumberEntri,
  bool isFoundationStock = false,
  int? sireId,
  int? damId,
  int id = 501,
  String? tagId,
  String? tanggalLahir = '2026-01-10',
  String? createdAt = '2026-01-10T08:00:00Z',
}) {
  return DombaModel(
    id: id,
    tagId: tagId ?? 'D-2001',
    nama: 'Domba Lama',
    jenisKelamin: 'betina',
    tanggalLahir: tanggalLahir,
    ras: 'Dorper',
    kandang: 'Kandang A',
    status: 'aktif',
    sumberEntri: sumberEntri,
    statusVerifikasi: 'terverifikasi',
    isFoundationStock: isFoundationStock,
    sireId: sireId,
    damId: damId,
    createdAt: createdAt,
  );
}

Map<String, dynamic> _payload({
  required DombaModel original,
  bool isFoundationStock = false,
  int? sireId,
  int? damId,
  String nama = 'Domba Lama',
}) {
  return buildDombaUpdatePayload(
    original: original,
    tagId: 'D-2001',
    nama: nama,
    jenisKelamin: 'betina',
    status: 'aktif',
    isFoundationStock: isFoundationStock,
    tanggalLahir: '2026-01-10',
    ras: 'Dorper',
    kandang: 'Kandang A',
    sireId: sireId,
    damId: damId,
  );
}

void main() {
  test('nama domba boleh dikosongkan saat update', () {
    final payload = buildDombaUpdatePayload(
      original: _domba(),
      tagId: 'D-2001',
      nama: '',
      jenisKelamin: 'betina',
      status: 'aktif',
      isFoundationStock: false,
      tanggalLahir: '2026-01-10',
      ras: 'Dorper',
      kandang: 'Kandang A',
      sireId: null,
      damId: null,
    );

    expect(payload['nama'], isNull);
  });

  test('filter tanggal lahir memakai batas inklusif', () {
    final dombas = [
      _domba(id: 1, tanggalLahir: '2025-12-31'),
      _domba(id: 2, tanggalLahir: '2026-01-10'),
      _domba(id: 3, tanggalLahir: '2026-02-01'),
      _domba(id: 4, tanggalLahir: null),
    ];

    final filtered = filterDombasByBirthDateRange(
      dombas,
      DateTime(2026, 1, 10),
      DateTime(2026, 2, 1),
    );

    expect(filtered.map((d) => d.id), [2, 3]);
  });

  test('sort domba berdasarkan ID dan menempatkan tanggal kosong terakhir', () {
    final dombas = [
      _domba(id: 3, tanggalLahir: null),
      _domba(id: 1, tanggalLahir: '2026-02-01'),
      _domba(id: 2, tanggalLahir: '2026-01-10'),
    ];

    final idAscending = sortDombas(dombas, 'id', 'asc');
    final idDescending = sortDombas(dombas, 'id', 'desc');
    final birthAscending = sortDombas(dombas, 'tanggal_lahir', 'asc');

    expect(idAscending.map((d) => d.id), [1, 2, 3]);
    expect(idDescending.map((d) => d.id), [3, 2, 1]);
    expect(birthAscending.map((d) => d.id), [2, 1, 3]);
  });
  test(
    'payload peternak create tidak mengirim tetua atau foundation stock',
    () {
      final payload = buildDombaCreatePayload(
        isAdmin: false,
        tagId: 'D-2001',
        nama: 'Domba Baru',
        jenisKelamin: 'betina',
        tanggalLahir: '2026-01-10',
        ras: 'Dorper',
        kandang: 'Kandang A',
        sireId: 12,
        damId: 34,
        isFoundationStock: false,
      );

      expect(payload.containsKey('sire_id'), isFalse);
      expect(payload.containsKey('dam_id'), isFalse);
      expect(payload.containsKey('is_foundation_stock'), isFalse);
    },
  );

  test('payload admin create mengirim tetua dengan jenis kelamin sesuai', () {
    final payload = buildDombaCreatePayload(
      isAdmin: true,
      tagId: 'D-2002',
      nama: 'Domba Baru',
      jenisKelamin: 'betina',
      tanggalLahir: '2026-01-10',
      ras: 'Dorper',
      kandang: 'Kandang A',
      sireId: 12,
      damId: 34,
      isFoundationStock: false,
      sireGender: 'jantan',
      damGender: 'betina',
    );

    expect(payload['sire_id'], 12);
    expect(payload['dam_id'], 34);
    expect(payload['is_foundation_stock'], isFalse);
  });

  test('foundation stock admin menghapus tetua dari payload create', () {
    final payload = buildDombaCreatePayload(
      isAdmin: true,
      tagId: 'D-2002',
      nama: 'Domba Baru',
      jenisKelamin: 'betina',
      tanggalLahir: '2026-01-10',
      ras: null,
      kandang: null,
      sireId: 12,
      damId: 34,
      isFoundationStock: true,
    );

    expect(payload.containsKey('sire_id'), isFalse);
    expect(payload.containsKey('dam_id'), isFalse);
    expect(payload['is_foundation_stock'], isTrue);
  });

  test('admin create menolak tetua dengan jenis kelamin tidak sesuai', () {
    expect(
      () => buildDombaCreatePayload(
        isAdmin: true,
        tagId: 'D-2002',
        nama: 'Domba Baru',
        jenisKelamin: 'betina',
        tanggalLahir: '2026-01-10',
        ras: null,
        kandang: null,
        sireId: 12,
        damId: 34,
        isFoundationStock: false,
        sireGender: 'betina',
        damGender: 'jantan',
      ),
      throwsArgumentError,
    );
  });

  test('kelahiran tercatat tidak boleh mengubah tetua', () {
    final domba = _domba(
      sumberEntri: 'kelahiran_tercatat',
      sireId: 12,
      damId: 34,
    );

    expect(canEditDombaParents(domba), isFalse);
    final payload = _payload(
      original: domba,
      isFoundationStock: true,
      sireId: 99,
      damId: 100,
    );
    expect(payload.containsKey('sire_id'), isFalse);
    expect(payload.containsKey('dam_id'), isFalse);
    expect(payload.containsKey('is_foundation_stock'), isFalse);
  });

  test('menetapkan tetua menormalisasi foundation stock menjadi false', () {
    final domba = _domba(isFoundationStock: true, sireId: null, damId: null);

    final payload = _payload(
      original: domba,
      isFoundationStock: true,
      sireId: 12,
      damId: 34,
    );

    expect(payload['is_foundation_stock'], isFalse);
    expect(payload['sire_id'], 12);
    expect(payload['dam_id'], 34);
  });

  test('mengaktifkan foundation stock mengosongkan tetua', () {
    final domba = _domba(sireId: 12, damId: 34);

    final payload = _payload(original: domba, isFoundationStock: true);

    expect(payload['is_foundation_stock'], isTrue);
    expect(payload['sire_id'], isNull);
    expect(payload['dam_id'], isNull);
  });

  test('fallback merge mempertahankan field domba yang tidak dikirim', () {
    final original = _domba(
      sumberEntri: 'non_kelahiran',
      sireId: 12,
      damId: 34,
    );

    final merged = mergeDombaUpdatePayload(original, {'nama': 'Nama Baru'});

    expect(merged.nama, 'Nama Baru');
    expect(merged.tagId, original.tagId);
    expect(merged.jenisKelamin, original.jenisKelamin);
    expect(merged.status, original.status);
    expect(merged.sireId, original.sireId);
    expect(merged.damId, original.damId);
  });

  test('tag id kosong tidak valid', () {
    expect(validateDombaTagId('  '), 'Tag ID wajib diisi');
  });

  test('tag id tanpa angka pada suffix tidak valid', () {
    expect(
      validateDombaTagId('RA-BESAR'),
      'Gunakan format Tag ID seperti RA-1203',
    );
  });

  test('tag id dengan format PREFIX-ANGKA valid', () {
    expect(validateDombaTagId('RA-1203'), isNull);
  });

  test('generator tag melompati tag yang sudah ada', () {
    final dombas = [
      _domba(id: 1, tagId: 'RA-1201'),
      _domba(id: 2, tagId: 'RA-1202'),
    ];

    expect(generateSuggestedDombaTag(dombas), 'RA-1203');
  });

  test('respons server mengenali duplikat tag dari errors', () {
    expect(
      isDombaTagIdDuplicate({
        'message': 'Validasi gagal',
        'errors': {
          'tag_id': ['Tag ID sudah digunakan'],
        },
      }),
      isTrue,
    );
  });

  test('respons server mengenali duplikat tag dari pesan', () {
    expect(
      isDombaTagIdDuplicate({'message': 'tag_id sudah digunakan'}),
      isTrue,
    );
  });

  test('tag yang sudah dipakai terdeteksi tanpa membedakan huruf besar', () {
    final dombas = [_domba(id: 1, tagId: 'RA-1201')];
    expect(isDombaTagIdInUse(dombas, ' ra-1201 '), isTrue);
  });

  test('update mengabaikan Tag ID domba yang sedang diedit', () {
    final dombas = [_domba(id: 501, tagId: 'RA-1201')];
    expect(isDombaTagIdInUse(dombas, 'RA-1201', excludeId: 501), isFalse);
  });
}
