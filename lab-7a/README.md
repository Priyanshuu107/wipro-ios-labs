# Lab 7A: UIKit Profile Form

## Files
- [ProfileFormValidator.swift](ProfileFormValidator.swift) — Pure Swift form validation logic (`ProfileFormData`, `ProfileFormErrors`, `ProfileFormValidator`).
- [ProfileFormViewController.swift](ProfileFormViewController.swift) — Responsive Auto Layout UIKit form inside a `UIScrollView`, supporting keyboard dismissal, `UITextContentType`, `accessibilityLabel`s, Dynamic Type (`adjustsFontForContentSizeCategory`), and semantic Dark Mode colors.

## Validation Test Cases

| Case | Name | Email | Course | Expected Result |
|------|------|-------|--------|-----------------|
| 1 | `"Aarav Sharma"` | `"aarav@wipro.com"` | `"iOS Engineering"` | Valid; green confirmation displayed |
| 2 | `""` | `"aarav@wipro.com"` | `"iOS"` | Inline name error + alert |
| 3 | `"A"` | `"aarav@wipro.com"` | `"iOS"` | Inline name error (< 2 chars) |
| 4 | `"Aarav"` | `"aarav.com"` | `"iOS"` | Inline email error (missing `@`) |
| 5 | `"Aarav"` | `"aarav@.com"` | `"iOS"` | Inline email error (malformed domain) |
| 6 | `"Aarav"` | `"aarav@wipro.com"` | `"   "` | Inline course error |
