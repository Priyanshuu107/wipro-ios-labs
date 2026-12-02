# Lab 4B: App, Scene, and View Lifecycles

## Files
- [LifecycleLogger.swift](LifecycleLogger.swift) — Timestamped in-memory + console event logger.
- [AppAndSceneDelegates.swift](AppAndSceneDelegates.swift) — Logs `AppDelegate` and `SceneDelegate` transitions and triggers draft persistence on backgrounding.
- [LifecycleScreens.swift](LifecycleScreens.swift) — Two pushed `UIViewController`s logging `viewDidLoad`, `viewWillAppear`, `viewDidAppear`, `viewWillDisappear`, and `viewDidDisappear`, plus lightweight refresh and `UserDefaults` draft persistence.

## Expected Event Sequence (Launch -> Push Screen 2 -> Pop Back)
1. `AppDelegate -> didFinishLaunchingWithOptions`
2. `AppDelegate -> configurationForConnecting`
3. `SceneDelegate -> scene(_:willConnectTo:)`
4. `Screen 1 -> viewDidLoad` (fires **once** for this instance)
5. `Screen 1 -> viewWillAppear (count: 1)`
6. `SceneDelegate -> sceneWillEnterForeground` -> `sceneDidBecomeActive`
7. `Screen 1 -> viewDidAppear`
8. *User taps "Navigate to Screen 2"*:
   - `Screen 2 -> viewDidLoad`
   - `Screen 1 -> viewWillDisappear`
   - `Screen 2 -> viewWillAppear`
   - `Screen 1 -> viewDidDisappear`
   - `Screen 2 -> viewDidAppear`
9. *User taps Back*:
   - `Screen 2 -> viewWillDisappear`
   - `Screen 1 -> viewWillAppear (count: 2)` *(note `viewDidLoad` does NOT fire again)*
   - `Screen 2 -> viewDidDisappear`
   - `Screen 1 -> viewDidAppear`

## Why Lightweight Refresh Belongs in `viewWillAppear`
- `viewDidLoad` only runs once when the view hierarchy is loaded into memory. One-time setup (creating subviews, setting Auto Layout constraints, registering targets) belongs here.
- `viewWillAppear` runs every time the screen becomes visible again (including returning from Screen 2), making it the right place for lightweight UI refreshes (`refreshSummary()`), while avoiding heavy synchronous I/O that could stutter navigation transitions.
