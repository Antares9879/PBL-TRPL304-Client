# Domba List Filter and Sort Design

## Intent
Make the domba list easier to narrow and inspect by matching the audit-log filter-sheet pattern.

## Goals
- Add filter controls for gender, status, verification status, breed, and birth-date range.
- Put the filter control beside an ASC/DESC sort control.
- Add a sort-field control with ID as the default, plus birth date and latest added.
- Keep existing search and pagination behavior intact.
- Use existing API filter parameters where supported.

## Non-goals
- No server/API contract changes.
- No redesign outside the domba list screen.
- No new sort fields beyond ID, birth date, and `created_at`.

## Approach
Use a modal bottom sheet similar to the audit log screen. Choices are applied when the user taps "Terapkan Filter"; the active-filter summary remains visible on the list with reset support.

Sorting is local to the currently loaded list:
- ID: ascending or descending numeric ID.
- Birth date: ascending or descending date.
- Latest added: descending by `created_at` for newest or ascending for oldest.

An adjacent compact button toggles ASC/DESC and displays the active sort field.
