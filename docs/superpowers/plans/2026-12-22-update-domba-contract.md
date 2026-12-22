# Update Domba API Contract Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Update the edit-domba flow to match the new `PUT /domba/{id}` parent and foundation-stock contract.

**Architecture:** Keep the existing `EditDombaSheet` and `DombaService`; extract only the update payload and merge rules into small public helpers in `domba_model.dart`, then make the sheet enforce the recorded-birth restriction and normalized payload values.

**Tech Stack:** Flutter, Dart, Riverpod, Dio, flutter_test.

**Spec:** `docs/kontrak-api-smart-breeding.md`, section `PUT /domba/{id}`; `docs/konvensi-proyek-client-flutter.md`, feature-first Flutter structure.

## Global Constraints

- PUT only known fields and send at least one changed field.
- `is_foundation_stock=true` cannot be combined with `sire_id` or `dam_id`.
- Setting a parent normalizes `is_foundation_stock` to `false`.
- Domba with `sumber_entri=kelahiran_tercatat` cannot change sire/dam through update.
- Preserve existing application patterns and names; no new dependency.

## Review Focus

- Foundation-stock and parent selected together must become a valid normalized payload, tested in `buildDombaUpdatePayload`.
- A recorded-birth domba must not allow sire/dam/foundation edits, tested by `canEditDombaParents`.
- An API response that omits unchanged fields must preserve the original domba values, tested with `mergeDombaUpdatePayload`.
- Clearing both parents must send `null` values only for a non-recorded-birth domba.
- Existing edit fields must remain unchanged when a fallback merge receives no corresponding API field.

---

### Task 1: Add failing contract tests

**Files:**
- Create: `test/models/domba_update_test.dart`
- Modify later: `lib/models/domba_model.dart`

**Interfaces:**
- Consumes: `DombaModel`.
- Produces: `canEditDombaParents(DombaModel domba) -> bool`, `buildDombaUpdatePayload(...) -> Map<String, dynamic>`, `mergeDombaUpdatePayload(DombaModel original, Map<String, dynamic> payload) -> DombaModel`.

- [ ] **Step 1: Write tests for normalization and recorded-birth protection**

Create tests that assert:
1. `canEditDombaParents(recordedBirth)` is `false`.
2. `buildDombaUpdatePayload` for a non-recorded domba with `isFoundationStock: true`, `sireId: 12`, `damId: 34` outputs `is_foundation_stock=false`, plus sire/dam only if changed from the original.
3. `buildDombaUpdatePayload` for foundation stock outputs `is_foundation_stock=true` and `sire_id=null`, `dam_id=null` when the original had parents.
4. `buildDombaUpdatePayload` for recorded birth excludes sire/dam/foundation fields.
5. `mergeDombaUpdatePayload(original, {'nama': 'Nama Baru'})` preserves every other original field.

- [ ] **Step 2: Run the test and verify it fails**

Run: `flutter test test/models/domba_update_test.dart`
Expected: FAIL because the three helper functions are not defined.

### Task 2: Implement minimal update helpers

**Files:**
- Modify: `lib/models/domba_model.dart`
- Test: `test/models/domba_update_test.dart`

- [ ] **Step 1: Add `canEditDombaParents(DombaModel domba) -> bool`**

Return false only when `domba.sumberEntri == 'kelahiran_tercatat'`.

- [ ] **Step 2: Add `buildDombaUpdatePayload({...}) -> Map<String, dynamic>`**

Use the exact existing and proposed field values. For recorded birth, omit sire/dam/foundation. Otherwise normalize if sire/dam is non-null: force foundation false and include it only if changed. If foundation is true: set sire/dam null, include both null IDs only when changed from original, and include foundation true if changed.

- [ ] **Step 3: Add `mergeDombaUpdatePayload(DombaModel original, Map<String, dynamic> payload) -> DombaModel`**

Merge original JSON with only payload keys and reconstruct `DombaModel` from the merged map.

- [ ] **Step 4: Run the helper test and verify it passes**

Run: `flutter test test/models/domba_update_test.dart`
Expected: PASS.

### Task 3: Wire helpers into edit sheet

**Files:**
- Modify: `lib/screens/domba/edit_domba_sheet.dart`

- [ ] **Step 1: Replace the hand-built payload in `_submit`**

Call `buildDombaUpdatePayload` with the sheet's original and current values.

- [ ] **Step 2: Enforce the recorded-birth UI**

Initialize foundation stock false for `sumber_entri=kelahiran_tercatat`; disable foundation checkbox and parent tap/clear actions; show a short subtitle that tetua is read-only for recorded births.

- [ ] **Step 3: Replace fallback response construction**

On a successful API response without `data` Map, call `mergeDombaUpdatePayload(widget.domba, payload)`.

- [ ] **Step 4: Run targeted and relevant tests**

Run: `flutter test test/models/domba_update_test.dart && flutter analyze`
Expected: helper tests pass and no new analyzer findings are reported.

### Task 4: Final verification

**Files:**
- Verify: `lib/screens/domba/edit_domba_sheet.dart`
- Verify: `lib/models/domba_model.dart`
- Verify: `test/models/domba_update_test.dart`

- [ ] **Step 1: Run the full Flutter test suite**

Run: `flutter test`
Expected: PASS, or report pre-existing failures by name.

- [ ] **Step 2: Inspect the final diff**

Run: `git --no-pager diff --stat && git --no-pager diff -- lib/models/domba_model.dart lib/screens/domba/edit_domba_sheet.dart test/models/domba_update_test.dart`
Expected: only contract-update code and its test appear.
