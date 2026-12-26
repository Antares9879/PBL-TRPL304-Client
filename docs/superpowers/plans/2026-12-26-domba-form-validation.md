# Domba Form Validation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (native implementation in this session) or superpowers:subagent-driven-development.

**Goal:** Menambahkan validasi dan highlight yang jelas pada field wajib/invalid di form tambah dan edit domba.

**Architecture:** Reuse `FormState.validate()`, `TextFormField` error rendering, dan pola border merah yang sudah ada. Validasi Tag ID dipusatkan pada helper model agar tambah dan edit memakai aturan yang sama.

**Tech Stack:** Flutter, Dart, Flutter Riverpod, package:test.

**Spec:** Approval of the small design in this conversation.

## Global Constraints

- Required fields: Tag ID in both forms; gender and birth date in create only.
- Tag format: `PREFIX-ANGKA`, for example `RA-1203`.
- Do not add requirements for name, breed, pen, or status.
- Reuse existing red border/inline error styling and existing submit flow.
- No dependency or config changes.

## Review Focus

- Empty Tag ID: show "Tag ID wajib diisi" and highlight the field.
- Invalid Tag ID format: show "Gunakan format Tag ID seperti RA-1203" and highlight the field.
- Tag server duplicate: retain a field-level error and do not proceed to success.
- Create missing gender/date: show inline errors plus red borders.
- Edit missing Tag ID: highlight and prevent submit.

---

### Task 1: Add shared Tag ID validation

**Files:**
- Modify: `lib/models/domba_model.dart`
- Test: `test/models/domba_update_test.dart`

- [ ] **Step 1: Write failing tests for Tag ID validation**

Add tests named `empty tag id is invalid`, `tag id without numeric suffix is invalid`, and `tag id in PREFIX-NUMBER format is valid`.

- [ ] **Step 2: Run the targeted test and confirm it fails**

Run: `flutter test test/models/domba_update_test.dart`
Expected: compile failure because `validateDombaTagId` does not exist.

- [ ] **Step 3: Implement `String? validateDombaTagId(String? value)`**

Return `Tag ID wajib diisi` for null or whitespace.
Return `Gunakan format Tag ID seperti RA-1203` unless the trimmed value matches `^[A-Za-z]+-[0-9]+$`.
Return null for valid input.

- [ ] **Step 4: Run the targeted test and confirm it passes**

Run: `flutter test test/models/domba_update_test.dart`
Expected: all tests pass.

### Task 2: Apply validation to create sheet

**Files:**
- Modify: `lib/screens/domba/tambah_domba_sheet.dart`

- [ ] **Step 1: Replace the Tag ID validator with `validateDombaTagId(v)`**

Import the existing model file already provides `validateDombaTagId`.
If `_tagServerError` is not null, return it after the basic validator passes.

- [ ] **Step 2: Keep the gender and date submit checks as field-level feedback**

On submit, existing `_showGenderError` and `_showDateError` must remain set and inline red feedback must remain visible.
Clear each error immediately when gender/date is selected.

- [ ] **Step 3: Format and verify the create sheet**

Run: `dart format lib/models/domba_model.dart lib/screens/domba/tambah_domba_sheet.dart lib/screens/domba/edit_domba_sheet.dart test/models/domba_update_test.dart`
Run: `flutter analyze lib/models/domba_model.dart lib/screens/domba/tambah_domba_sheet.dart lib/screens/domba/edit_domba_sheet.dart test/models/domba_update_test.dart`
Expected: no new analyzer issues.

### Task 3: Apply validation to edit sheet

**Files:**
- Modify: `lib/screens/domba/edit_domba_sheet.dart`

- [ ] **Step 1: Add `_tagServerError` state and clear it when `_tagCtrl` changes**

Use the same listener pattern as create.
Clear `_serverError` for general display as existing behavior and set `_tagServerError = null` only through the Tag ID listener.

- [ ] **Step 2: Replace the Tag ID validator**

Use `validateDombaTagId(v)`, then return `_tagServerError` when basic validation passes.

- [ ] **Step 3: Map server Tag ID duplicate responses to the field**

When `msg` contains `tag_id` or `tag id`, set `_tagServerError` to `Tag ID sudah digunakan, pakai tag lain.`, call `_formKey.currentState?.validate()`, and do not close the sheet.

- [ ] **Step 4: Run targeted verification**

Run: `flutter test test/models/domba_update_test.dart`
Run: `flutter analyze lib/models/domba_model.dart lib/screens/domba/tambah_domba_sheet.dart lib/screens/domba/edit_domba_sheet.dart test/models/domba_update_test.dart`
Expected: tests pass and no new analyzer issues.
