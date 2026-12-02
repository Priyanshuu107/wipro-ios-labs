# Lab 8D: SwiftUI Layout and Form Interaction

## Files
- [EventRegistrationFormView.swift](EventRegistrationFormView.swift) — Declarative event registration `Form` with `Section`s, `TextField`s, `Picker`, `Toggle`s, disabled-state gating, inline validation feedback, confirmation state, and pre-submission `RegistrationReviewSheet`.

## Test Cases

| Case | Scenario | Expected Behaviour |
|------|----------|--------------------|
| 1 | Empty name & email | `"Full name is required."` shown; `Review & Submit` button disabled |
| 2 | Valid name, malformed email (`"abc@"`) | `"Enter a valid email address."` shown; button disabled |
| 3 | Valid name & email, Terms toggle OFF | `"Accept the event code of conduct to proceed."`; button disabled |
| 4 | Long name (120+ chars) on small screen (iPhone SE) | `Form` scrolls smoothly and `LabeledContent` wraps cleanly in review sheet |
| 5 | All fields valid -> Review -> Confirm | Sheet dismisses and green confirmation section appears |
