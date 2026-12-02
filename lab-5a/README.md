# Lab 5A: GCD, Queues, and Main-Thread UI

## Files
- [GCDDemoViewController.swift](GCDDemoViewController.swift) — Demonstrates `DispatchQueue.global`, `DispatchQueue.asyncAfter`, `DispatchQueue.main`, loading indicator + duplicate-tap prevention, thread/queue logging, and `DispatchGroup` concurrent result collection.

## Why the UI Must Not Be Updated From a Background Queue
UIKit (`UIView`, `UILabel`, `UITableView`, etc.) and AppKit views are **not thread-safe**. Updating UI properties from a background queue causes:
1. **Visual glitches or delayed rendering** (Core Animation transactions expect main-thread synchronization).
2. **Data races and undefined memory corruption** when layout/drawing reads mutate properties simultaneously.
3. **Runtime traps / Main Thread Checker warnings** in Xcode.

Always dispatch heavy or blocking work to `DispatchQueue.global(...)` (or Swift Concurrency background executors) and marshal UI updates back to `DispatchQueue.main.async` (or `@MainActor`).
