# Lab 1C: Collections and Enums

## Files
- [main.swift](main.swift) — Demonstrates `Array`, `Set`, `Dictionary`, `enum` with `switch`, and `APIResult<Value>` with associated values.

## How to Run
```bash
swift main.swift
```

## When to Use `Array`, `Set`, or `Dictionary`
- **`Array`**: Best when **order matters** and **duplicates are allowed** (e.g., an ordered syllabus of course names, UI lists, or chronologically ordered logs). Supports positional indexing, sorting, and sequence transformations.
- **`Set`**: Best when **uniqueness is required** and **order does not matter** (e.g., deduplicating enrolled student IDs or checking fast $O(1)$ membership).
- **`Dictionary`**: Best when you need **key-value associations** for fast lookup by a unique identifier (e.g., mapping `studentID -> marks` or caching responses by ID).

## Extension
`APIResult<Value>` uses associated values (`.success(data:statusCode:)` and `.failure(message:statusCode:)`) to carry strongly typed payloads per case without optional properties that could fall out of sync.
