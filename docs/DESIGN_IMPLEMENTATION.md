> Status: Current | Last updated: 2026-12-08

# Mobile design implementation

The Doctor and patient registration links on sign-in use the active theme’s secondary text colour.
Urdu appointment ranges keep the clock and PKT marker in a left-to-right span alongside the localized date.

## Earlier design baseline

[AppTheme](../lib/app/theme/app_theme.dart) previously defined Material 3 light and dark schemes and the ClinicalVitalityColors extension. Light colors include surface `#F7F9FF`, container `#E4EFFD`, navy `#002654`, teal `#006B5F`, emerald `#00875A` and error `#BA1A1A`. The brand accent is gold `#D29538`. The gradient runs navy through teal to emerald. Dark uses canvas `#0B131E`, container `#111C2A`, elevated surface `#162436`, border `#1E3046`, primary `#8DA8DE`, secondary `#9CEFDF`, tertiary `#86B299`, and error `#FF6B6B`.

Typography used GoogleFonts Plus Jakarta Sans, with a 28 logical-pixel display-large style and progressively smaller headline, title, body and label styles. The former theme applied 16-pixel card radii and 12-pixel radii for filled/outlined buttons and fields. Former buttons used 20 × 14 padding, fields 16 × 14, and chips 12 × 6. The app uses Flutter Material icons, navigation, cards, fields and chips with feature-specific clinical status styling. [Theme state](../lib/app/theme/theme_provider.dart) starts in light mode and switches the MaterialApp theme through Riverpod.

Reuse [shared widgets](../lib/core/widgets/app_design_system_components.dart) for cards, section headers, primary and secondary actions, status badges, empty and error states, and bottom sheets. The primary and secondary action widgets default to a 48 dp height.

## S2-3 mobile components

`design_tokens.dart` holds shared palette, typography, spacing, radius and shadow values. The themes use bundled Plus Jakarta Sans and Noto Nastaliq Urdu. `app_form_components.dart` supplies shared fields, OTP, file upload, page headings, loading feedback and confirmations. Status chips use canonical status values by domain. API errors resolve through the error catalogue in both ARB files.

## U2 mobile design pass

Presentation spacing and corner radii now reuse named design tokens across authentication, onboarding, home, PHR, consent, profile and system status. The shared skeleton follows the active palette and honours reduced motion. Inline retry errors announce failure through a live region. Consent details and sent consent rows use catalogue labels.

Splash, onboarding, mental health, audit activity and drawer navigation use the English and Urdu catalogues for the migrated copy. Mental health screening stays in memory and shows a not-saved label. The overview identifies persistence as planned and omits the sample score. The dashboard shows recorded vital values and leaves unrecorded blood types unspecified.

### U2 continuation

Auth, consent, practitioner directory, profile and PHR forms now use shared labelled fields for their form inputs. The paired ARBs include the migrated workflow labels, field validation, filter options and status copy. Consent rows use the catalogue chip for state and localized labels for access scopes, purposes and grantee types. Conditions display record verification, and medication and allergy rows use the shared chip for clinical status. Sent and received consent dates use the common presentation formatter. Date-only values retain their calendar date, while instant-based overview and audit values are displayed for Pakistan workflows.

The shared destructive dialog requires a nonblank withdrawal reason. If submission fails, it keeps the reason and displays a localized inline error. Confirmed withdrawals and explicit status refreshes display localized feedback.

### Final label mappings

- Authentication examples use localized sentence templates with left-to-right email, phone and registration identifiers. Password-strength announcements and reset validation use the active locale.
- Profile names still prefer the user's supplied name. Name and contact fallbacks use localized role labels, mask phone numbers and label identifiers consistently across Home, the profile tab and the drawer.
- Document kinds and supported observation codes resolve to localized clinical labels. Unknown observations retain their server-provided descriptions or codes. Recorded values, units and request fields keep their existing meanings.
- Shared patients show localized age, gender, consent scope and access. Shared result cards resolve known observation codes, allergy severity and condition statuses. They leave undocumented severity and condition statuses unspecified.
- Audit rows resolve known actions, resources and actor roles to localized labels. Names supplied by the server remain visible. Timestamps continue to show Pakistan time.

### Device verification pending for S2-6 and U4

| Follow-up | Pending verification |
| --- | --- |
| S2-6 | Run the debug build on an Android device and verify sign-in, the drawer and representative data and consent screens with TalkBack. Check focus order, announcements and touch targets. |
| U4 | Review English and Urdu screens with the bundled fonts at 130 percent text scaling in both themes. Check reflow, signed-off contrast pairs, directional navigation and device accessibility, including VoiceOver on iOS. |

Existing goldens and widget tests cover shared styling, localized rendering and retry behaviour. Device-dependent checks remain pending.

The final label pass verified 684 paired English and Urdu messages. Flutter analysis reported zero issues, all 103 tests passed, and the emulator-targeted dev debug APK built successfully. The widget suite includes Urdu mapping tests for auth examples, clinical descriptors, shared-patient age, profile masking and audit actions and actors.

## C1 refinement controls

Practitioner registration puts authority and country on separate rows so long labels can wrap or use the full field width. Searchable reference pickers use the server's active options and category mappings. Account verification groups each code, status and resend control by contact channel. Clinical and payment actions use localized labels, semantic error announcements and the shared theme.
