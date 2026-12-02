# Lab 1E: Classes, Structs, ARC, and Memory

## Files
- [main.swift](main.swift) — Compares `Course` (`struct`) vs `CourseManager` (`class`), models `Teacher` and `Classroom` with `weak` references and `[weak self]` capture lists, logs `deinit` events, and contrasts against an unfixed strong cycle (`LeakyNode`).

## How to Run
```bash
swift main.swift
```

## Observed Value vs. Reference Behaviour
- **`Course` (`struct`, value type)**: Assigning `var copiedCourse = originalCourse` creates an independent copy. Mutating `copiedCourse.title` and `copiedCourse.enrolledCount` leaves `originalCourse` untouched.
- **`CourseManager` (`class`, reference type)**: Assigning `let aliasManager = originalManager` copies the *reference*, not the instance. Modifying `aliasManager` mutates the single shared instance visible through `originalManager`.

## Stack vs. Heap Oversimplifications (Important Distinction)
Saying "structs always live on the stack and classes always live on the heap" is an oversimplification:
- **Semantics vs. storage**: `struct` guarantees **value semantics** (independent copies on assignment/mutation) and `class` guarantees **reference semantics** (shared identity managed by ARC).
- **Where structs can live on the heap**: A `struct` stored inside a `class` property, captured by an escaping closure, boxed in a protocol existential beyond its inline buffer, or stored inside a large collection (`Array` buffer uses heap storage with copy-on-write) resides on the heap.
- **Compiler optimizations**: Swift's optimizer may also promote short-lived class allocations to the stack if they do not escape.
- Focus on **value/reference semantics and ARC ownership**, not assumed memory addresses.

## Retain Cycle Prevention
- **Object cycle (`Teacher` <-> `Classroom`)**: `Teacher` holds a strong `classroom: Classroom?`, while `Classroom` holds `weak var assignedTeacher: Teacher?`. When the scope ends, reference counts drop to zero and both `deinit` blocks run.
- **Closure cycle (`Teacher.onLessonComplete`)**: Capturing `[weak self]` breaks the `Teacher -> closure -> Teacher` strong cycle. By contrast, `LeakyNode` demonstrates that strong mutual references or unguarded `self` captures prevent `deinit` from ever firing.
