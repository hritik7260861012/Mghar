# MGARH — Project Audit (Phase 1)

> Historical audit from the pre-Supabase implementation. Firebase references
> below describe the state at that time; see
> [SUPABASE_SETUP.md](SUPABASE_SETUP.md) for the current backend.

Date: 10 December 2026
Auditor: implementation agent
Scope: pre-implementation audit, constraints, decisions and delivered inventory

## 1. Executive summary

MGARH is a Flutter application for the Indian room-rental market. Phase 1
delivers a real, runnable application foundation — public discovery, complete
authentication screens, role-aware dashboards, localization (English/Hindi),
responsive Android/web layouts, Firebase wiring, security rules and tests — but
it does **not** yet contain production Firebase credentials, live listings,
booking workflows or payment features.

No demo users, listings or sessions are fabricated. When Firebase is not
configured, the app starts in a clearly labelled fail-closed state and shows a
localized banner instead of pretending to be connected.

## 2. Starting point

| Item | Finding |
| --- | --- |
| Working directory | `E:\MGhar` (the originally referenced `D:\MGhar` path is ACL-locked on this machine) |
| Unrelated project | `D:\saafrGo` exists; it was inspected only for path safety and **not modified** |
| Existing code | Flutter starter template (`main.dart` counter app, default `widget_test.dart`, stock platform folders) |
| Project identity | `pubspec.yaml` name `mgarh`, description “MGARH - Indian Room Rental Marketplace” — preserved |
| Firebase configuration | None; no `google-services.json`, no `GoogleService-Info.plist`, no options file |
| Documentation | Stock Flutter README only |
| CI / scripts | None |

The user chose to scaffold the real application in place (option 1) and to use
placeholder Firebase options with a documented owner setup (option 1), rather
than blocking on credentials that were not available.

## 3. Toolchain observed

| Tool | Version |
| --- | --- |
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Java (for Android builds) | OpenJDK 25.0.4.1 (Android Studio JBR) |
| Android SDK | Installed at `C:\Users\princ\AppData\Local\Android\Sdk` |
| Node.js | 26.14.0 (used only for the Functions scaffold) |
| npm | 11.21.3 |
| Firebase CLI | Installed |
| OS | Windows (win32), PowerShell |

The default shell does not export `JAVA_HOME`. Android builds in this
repository require:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
```

## 4. Constraints honoured

- Existing project identity preserved; no nested project was created.
- No fake authentication, fake users, fake bookings or fake listings.
- No Google Maps SDK or Maps API. Location actions open external HTTPS map
  links through `url_launcher`; coordinates are optional data fields.
- No public administrator registration. Administrator access requires the
  trusted `admin` custom claim, never a profile role alone.
- Client code never trusts a role claim for authorization on its own:
  Firestore and Storage rules enforce the same boundaries.
- No secrets are committed. Firebase client keys are placeholders; backend
  bootstrap values live in environment variables/secrets.
- The product term is **RENTER** (never “TENANT”) throughout the UI, models,
  routes and documentation.
- Phase 2 was not started beyond interface seams, placeholders and clearly
  labelled “coming in Phase 2” screens.

## 5. Delivered inventory

| Area | Count / detail |
| --- | --- |
| Dart files under `lib/` | 89 |
| Screen classes | 33 |
| Test files | 5 |
| Tests | 33 (all passing at the time of the final report) |
| Localized strings | 338 getters per locale (English, Hindi) |
| Roles | Renter, owner, admin |
| Locales | `en`, `hi` |
| Platforms built | Android debug APK, web release |

Key delivered areas:

- Splash + diagnostics, first-run onboarding, legal pages, unauthorized and
  not-found screens.
- Public home, search with filters, property details with share/favorite/map
  actions.
- Email/password login and registration, password reset, phone OTP sign-in,
  phone linking, email verification entry points.
- Renter dashboard, favorites, bookings placeholder.
- Owner dashboard, property list, add-property and verification placeholders.
- Admin dashboard, users, properties, verifications, reports, audit logs and
  settings/notifications placeholders. Admin areas are claim-gated.
- Profile, profile editing with image upload, settings, appearance, language,
  notification preferences, help, notifications feed.
- Firebase bootstrap with fail-closed placeholder validation, Auth, Firestore,
  Storage, Messaging and App Check wiring.
- Firestore rules, Storage rules, composite indexes, Functions scaffold,
  Firebase project configuration, `.env.example`.
- Branded vector logo widget plus generated launcher/PWA icons.

## 6. Deliberate gaps (Phase 1 boundaries)

| Gap | Reason / owner action |
| --- | --- |
| Real Firebase project | Owner must run `flutterfire configure` and enable services |
| OTP/SMS delivery | Requires Blaze plan, phone provider configuration and test numbers |
| Live listings CRUD | Phase 2; owner add/edit screens are intentionally placeholders |
| Bookings, chat, payments | Phase 2/3; routes render explanatory placeholders |
| Push delivery | Device-token registration is implemented; server send is Phase 2 |
| Admin claim assignment | Functions scaffold exists; must be deployed and bootstrapped |
| Rules deployment | Requires a real Firebase project |
| Store signing / release APK | Owner keystore and Play Console setup |
| iOS build | Phase 1 targets Android and web only |
| End-to-end Firebase tests | Blocked by placeholder credentials |
| Maps SDK | Explicitly excluded by requirements |

## 7. Risks identified

1. **Placeholder Firebase options** — mitigated by runtime validation, a visible
   banner and unavailable repositories; the app cannot silently authenticate.
2. **Admin escalation** — mitigated by custom claims, admin-only callable
   functions, audit logging, and rules that reject role changes.
3. **Rules drift** — the rules are checked into source control next to the
   models; they must be deployed and tested against the emulator before Phase 2.
4. **Android build reliability on Windows** — Kotlin incremental cache failures
   were observed once; `kotlin.incremental=false` and `org.gradle.caching=false`
   were added to `android/gradle.properties`.
5. **`material_ui` fork** — the project intentionally uses
   `package:material_ui/material_ui.dart` everywhere; mixing it with
   `package:flutter/material.dart` causes type conflicts.
6. **App Check enforcement** — activation is implemented but enforcement must
   only be enabled after observing production traffic, otherwise legitimate
   clients may be locked out.

## 8. Readiness statement

Phase 1 is **development complete and locally verified** (analyzer clean, 33
tests passing, Android debug APK and web release built). It is **not production
ready**: real Firebase credentials, service enablement, rules deployment,
function deployment, OTP testing and store signing remain owner actions. See
`docs/PHASE_1_REPORT.md` for exact evidence.
