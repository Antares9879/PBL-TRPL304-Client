# Domba List Filter and Sort Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add audit-style filters and adjacent ASC/DESC sorting to the domba list.

**Architecture:** Keep API-backed gender/status/verification/breed filters in `DombaListNotifier` and `DombaService`, then apply birth-date range and sorting locally in `domba_list_screen.dart`.

**Tech Stack:** Flutter, Dart, flutter_riverpod, Dio.

**Spec:** `docs/superpowers/specs/2026-12-24-domba-list-filter-sort-design.md`

## Global Constraints
- Preserve existing search, refresh, pagination, import, and add-domba behavior.
- Use the existing AppTheme and audit-log bottom-sheet visual pattern.
- Sort locally by numeric ID, birth date, or `created_at`.
- Default sort field is ID and default direction is ASC.

## Review Focus
- Invalid or reversed birth-date ranges: prevent applying a range where start is after end.
- Null birth dates and `created_at` values: place incomplete values last consistently.
- Pagination: filtering fetches a fresh first page and fetch-more preserves active filters.
- State reset: clearing filters must restore all domba results and ID ASC sorting.
- Count: the displayed count must reflect all active local and API filters.

---

### Task 1: Add provider and service filter state

**Files:**
- Modify: `lib/providers/domba_provider.dart`
- Modify: `lib/services/domba_service.dart`
- Test: `test/models/domba_update_test.dart`

**Interfaces:**
- Produces: `setFilters({String? jenisKelamin, String? status, String? statusVerifikasi, String? ras})` on `DombaListNotifier`.
- `DombaService.getDaftarDomba` already accepts these parameters; pass them through both initial and paginated requests.

- [ ] **Step 1: Add provider fields and setter for status, verification, and breed, keeping gender compatibility.**
- [ ] **Step 2: Pass all active filters to initial and fetch-more service calls.**
- [ ] **Step 3: Run `flutter analyze lib/providers/domba_provider.dart lib/services/domba_service.dart` and fix errors.**
- [ ] **Step 4: Run `flutter test test/models/domba_update_test.dart`; expect existing tests to remain passing.**

### Task 2: Add local birth-date filtering and sorting

**Files:**
- Modify: `lib/screens/domba/domba_list_screen.dart`
- Test: `test/models/domba_update_test.dart`

**Interfaces:**
- Produces private methods `_matchesBirthDateRange`, `_sortDombas`, and `_resetFilters` in the list screen.
- Sort fields use `id`, `tanggal_lahir`, and `created_at`; direction uses `asc` or `desc`.

- [ ] **Step 1: Add state fields for birth-date range, sort field, and sort direction.**
- [ ] **Step 2: Filter the displayed list by inclusive birth-date start/end bounds.**
- [ ] **Step 3: Sort by ID, birth date, or `created_at`, placing null values last in both directions.**
- [ ] **Step 4: Run `flutter analyze lib/screens/domba/domba_list_screen.dart` and fix errors.**

### Task 3: Replace gender chips with filter-sheet controls

**Files:**
- Modify: `lib/screens/domba/domba_list_screen.dart`

- [ ] **Step 1: Replace the existing gender-only chip row with a compact filter card/button and active-filter summary.**
- [ ] **Step 2: Add a bottom sheet for gender, status, verification status, breed, and birth-date range using ChoiceChips and date pickers.**
- [ ] **Step 3: Disable apply if the start date is after the end date and show a concise inline error.**
- [ ] **Step 4: Add Reset and Terapkan Filter actions matching the audit-log sheet style.**
- [ ] **Step 5: Run `flutter analyze lib/screens/domba/domba_list_screen.dart` and `flutter test test/models/domba_update_test.dart`.**

### Task 4: Add adjacent ASC/DESC sort control

**Files:**
- Modify: `lib/screens/domba/domba_list_screen.dart`

- [ ] **Step 1: Add a sort button beside the filter button, displaying the active field and ascending/descending icon.**
- [ ] **Step 2: Opening it shows choices for ID, Birth date, and Latest added.**
- [ ] **Step 3: Tapping the direction icon toggles ASC/DESC without resetting active filters.**
- [ ] **Step 4: Run `flutter analyze lib/screens/domba/domba_list_screen.dart` and `flutter test test/models/domba_update_test.dart`.**

### Task 5: Final verification

**Files:**
- Modify: only files changed by Tasks 1-4

- [ ] **Step 1: Run `dart format` on modified Dart files.**
- [ ] **Step 2: Run `flutter analyze` on the modified files.**
- [ ] **Step 3: Run targeted Flutter tests covering domba model/provider behavior.**
- [ ] **Step 4: Run `flutter test test/models/domba_update_test.dart`; expect PASS.**
