> Status: Current | Last updated: 2026-12-06

# Mobile design implementation

## Earlier design baseline

[AppTheme](../lib/app/theme/app_theme.dart) previously defined Material 3 light and dark schemes and the ClinicalVitalityColors extension. Light colors include surface `#F7F9FF`, container `#E4EFFD`, navy `#002654`, teal `#006B5F`, emerald `#00875A` and error `#BA1A1A`. The brand accent is gold `#D29538`. The gradient runs navy through teal to emerald. Dark uses canvas `#0B131E`, container `#111C2A`, elevated surface `#162436`, border `#1E3046`, primary `#8DA8DE`, secondary `#9CEFDF`, tertiary `#86B299`, and error `#FF6B6B`.

Typography used GoogleFonts Plus Jakarta Sans, with a 28 logical-pixel display-large style and progressively smaller headline, title, body and label styles. The former theme applied 16-pixel card radii and 12-pixel radii for filled/outlined buttons and fields. Former buttons used 20 × 14 padding, fields 16 × 14, and chips 12 × 6. The app uses Flutter Material icons, navigation, cards, fields and chips with feature-specific clinical status styling. [Theme state](../lib/app/theme/theme_provider.dart) starts in light mode and switches the MaterialApp theme through Riverpod.

Reuse [shared widgets](../lib/core/widgets/app_design_system_components.dart) for cards, section headers, primary and secondary actions, status badges, empty and error states, and bottom sheets. The primary and secondary action widgets default to a 48 dp height.

## S2-3 mobile components

`design_tokens.dart` holds shared palette, typography, spacing, radius and shadow values. The themes use bundled Plus Jakarta Sans and Noto Nastaliq Urdu. `app_form_components.dart` supplies shared fields, OTP, file upload, page headings, loading feedback and confirmations. Status chips use canonical status values by domain. API errors resolve through the error catalogue in both ARB files.
