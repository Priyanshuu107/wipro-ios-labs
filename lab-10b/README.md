# Lab 10B: UI Automation with XCUITest

## Files
- [EnrollmentAutomationRootView.swift](EnrollmentAutomationRootView.swift) — SwiftUI screen exposing deterministic `.accessibilityIdentifier`s on text fields, buttons, validation/confirmation labels, and course rows.
- [EnrollmentUITests.swift](EnrollmentUITests.swift) — `XCUIApplication` tests for valid form submission, empty-form validation error, and list-to-detail navigation using `waitForExistence(timeout:)` instead of fixed sleeps.

## Unit Test vs. UI Test

| Aspect | Unit Test (`XCTest`) | UI Test (`XCUITest`) |
|--------|----------------------|----------------------|
| **Scope** | Isolated pure logic (models, validators, view models, mocked services) | End-to-end app launch, accessibility tree interactions, navigation, and rendered output |
| **Speed & Reliability** | Milliseconds; deterministic without animations or simulator UI timing | Slower (seconds per test); launches the app process and queries accessibility elements |
| **Access** | Direct `@testable import` access to internal types and functions | Black-box access only through `XCUIElement` queries (`accessibilityIdentifier`, labels, roles) |
