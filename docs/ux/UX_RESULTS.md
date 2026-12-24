# Mobile UX results

Last updated 2026-12-24

## Slice 1

Clinical cards inset the leading stripe by the corner radius. Five surface levels interpolate between surface and muted surface. Vital units use secondary text.

The shared palette has minimum text contrast of 6.43:1 in light mode and 6.25:1 in dark mode across primary, secondary, accent, status and body text pairs. Borders and focus rings against the three base surfaces reach at least 4.05:1 and 5.02:1 respectively.

Added seven missing bilingual entries from the backend error catalogue for consultation requests and pagination.

## Slice 2

Moved profile and drawer labels into the English and Urdu catalogues. The theme uses padded controls and standard density for 48dp touch targets.

## Slice 3

| ID | Before | After |
| --- | --- | --- |
| UX-04 | Long navigation labels and Home-only availability | Short labels and one availability control across doctor tabs |
| UX-05 | Seven fields in one dialog | Two steps with four fields then three fields |
| UX-06 | Recipient, access and expiry in one form | Three steps with a separate scope label and retained doctor selection |
| UX-10 | Appointments via drawer in two taps | My Visits on Home in one tap |
| UX-11 | Three record segments | Direct access to vital entry from Home. Record segments unchanged |
| UX-15 | Clipped card stripe, muted text and English profile labels | Inset stripe, secondary text and bilingual labels |

From another doctor tab, changing availability takes one tap instead of returning Home and then toggling. Shared patients takes one tap from the tab bar. Schedule takes one tap from Home or two through Profile. Existing deep links remain registered. Complete Profile shows only outstanding groups with server confirmation between them. Extra Next taps on allergy and consent reduce the number of simultaneous inputs.

## Verification

All 229 tests and the 12 screenshot cases passed. Static analysis and both Android debug flavors passed. The records segment redesign in UX-11 remains for FYP-II. [After screenshots](screenshots/after/) use isolated fixtures. A safe live account environment was unavailable.
