# Lab 7C: UI Controls and View Lifecycle

## Files
- [ControlsAndLifecycleViewController.swift](ControlsAndLifecycleViewController.swift) — Uses `UITextField`, `UISwitch`, `UISegmentedControl`, `UISlider`, `UIDatePicker`, and `UIButton` to update a live summary panel, logs all five view lifecycle callbacks, and adjusts `UIScrollView.contentInset` for keyboard presentation/dismissal.

## `viewDidLoad` vs. `viewWillAppear`
- **`viewDidLoad`**: Runs **once** when the view hierarchy is loaded. Belongs to one-time initialization: creating subviews, activating Auto Layout constraints, attaching target-actions, and registering keyboard notification observers.
- **`viewWillAppear`**: Runs **every time** the screen is about to appear (including after popping back from `Summary Preview`). Belongs to lightweight UI state refreshes (`updateSummaryPanel()`).

## Accessibility Audit (Extension)
- Assigned descriptive `accessibilityLabel`s on all interactive controls (`titleField`, `reminderSwitch`, `trackSegment`, `hoursSlider`, `targetDatePicker`, `pushCheckScreenButton`).
- Used semantic dynamic colors (`.label`, `.systemBackground`, `.secondarySystemBackground`) so contrast adapts automatically across Light and Dark modes.
