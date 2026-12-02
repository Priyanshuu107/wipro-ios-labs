# Lab 9: Project Configuration Audit

## Files
- [Info.plist](Info.plist) — Target metadata including `NSPhotoLibraryUsageDescription` and supported interface orientations.
- [Debug.xcconfig](Debug.xcconfig) / [Release.xcconfig](Release.xcconfig) — Non-secret build configuration templates.
- [ConfigAuditView.swift](ConfigAuditView.swift) — Inspects `Bundle.main` metadata (no permissions needed) and demonstrates graceful handling of denied Photo Library permission.

## Configuration Checklist & Scope

| Setting | Scope | Notes |
|---------|-------|-------|
| Project Name & Organization | **Per-Project** | Shared workspace/project metadata across targets. |
| Deployment Target (`IPHONEOS_DEPLOYMENT_TARGET`) | **Per-Project / Overridden Per-Target** | Sets minimum supported iOS version (`17.0`). |
| Bundle Identifier (`PRODUCT_BUNDLE_IDENTIFIER`) | **Per-Target** (and can vary per build config) | Unique reverse-DNS app ID (e.g., `.dev` suffix in Debug). |
| Version (`MARKETING_VERSION`) & Build (`CURRENT_PROJECT_VERSION`) | **Per-Target** | User-facing version (`1.0.0`) vs App Store / TestFlight build (`1`). |
| Signing & Team | **Per-Target / Per-Build Configuration** | Automatic signing in Debug vs Distribution profile in Release; certificates/keys must **never** be committed. |
| Supported Orientations & Privacy Usage Strings | **Per-Target (`Info.plist`)** | `NSPhotoLibraryUsageDescription` explains why permission is needed. |

## Debug vs. Release Configuration Notes (Extension)
- **Debug (`Debug.xcconfig`)**: Uses `-Onone` (no optimization) for accurate stepping/breakpoints, defines `DEBUG`, enables `ENABLE_TESTABILITY = YES` for `@testable import`, and optionally uses a `.dev` bundle ID so Debug and Release builds can coexist on one device.
- **Release (`Release.xcconfig`)**: Uses `-O` (whole-module/speed optimization), omits `DEBUG`, disables `ENABLE_TESTABILITY`, strips debug symbols, and signs with distribution credentials via Xcode/CI secret management (never stored in git).
