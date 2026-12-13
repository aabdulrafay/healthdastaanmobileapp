# Mobile refinement defects

Reviewed 2026-12-12. This ledger covers mobile C1.

| ID | Mobile disposition | Remaining evidence |
| --- | --- | --- |
| U-09 | Shared action styles provide minimum touch targets. Profile edit uses a 48 dp control. | Physical device sampling across changed flows. |
| U-12 | The existing upload sends the selected file and exposes upload progress. | Verify upload and download with approved storage and a synthetic document. |
| U-17 | C1 uses the bilingual catalogue and request references. Signup renders supported server errors next to their fields. | Check hosted error responses with both app locales. |
| U-21 | C1 adds English and Urdu localization and uses Flutter locale direction. | Verify long labels and RTL navigation at narrow widths and enlarged text. |
| U-24 | Material focus and semantics remain in use, including live announcements for errors and terminal states. | Measure contrast and verify keyboard order in both themes across every changed screen. |
| U-25 | C1 consumes the documented error and feature response shapes and keeps the request reference available. | Confirm deployment compatibility of the backend response catalogue. |
| U-27 | Practitioner authority and country controls use separate full-width rows. Registration step labels wrap. Widget tests cover 410 px at 130% text size in English light mode and Urdu dark mode. | Check both themes and locales on a phone. |
| G4-INFRA-01 | Live storage verification is blocked without an approved test environment. | Exercise signed document access with synthetic data after approval. |
| CR-02-09 | Hard ranges ship from the published contract. | Approve unusual-value warning thresholds and practitioner reference rows before enabling their live acceptance checks. |
