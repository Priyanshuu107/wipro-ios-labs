import Foundation

// MARK: - 1. Value Type (struct) vs Reference Type (class)

struct Course {
    var code: String
    var title: String
    var enrolledCount: Int
}

final class CourseManager {
    var title: String
    var activeStudents: [String]

    init(title: String, activeStudents: [String]) {
        self.title = title
        self.activeStudents = activeStudents
        print("[ARC] CourseManager '\(title)' initialized")
    }

    deinit {
        print("[ARC] CourseManager '\(title)' deinitialized")
    }
}

print("=== Value vs Reference Semantics ===")
var originalCourse = Course(code: "IOS-101", title: "Swift Basics", enrolledCount: 25)
var copiedCourse = originalCourse
copiedCourse.title = "Advanced Swift"
copiedCourse.enrolledCount = 30

print("Original struct: \(originalCourse.title) (\(originalCourse.enrolledCount))")
print("Copied struct:   \(copiedCourse.title) (\(copiedCourse.enrolledCount))")

do {
    let originalManager = CourseManager(title: "Cohort A", activeStudents: ["Aarav", "Diya"])
    let aliasManager = originalManager
    aliasManager.title = "Cohort A (Updated)"
    aliasManager.activeStudents.append("Rohan")

    print("Original class ref: \(originalManager.title) -> \(originalManager.activeStudents)")
    print("Alias class ref:    \(aliasManager.title) -> \(aliasManager.activeStudents)")
}

// MARK: - 2. Teacher & Classroom (Preventing Object Retain Cycles with `weak`)

final class Classroom {
    let roomNumber: String
    // Weak reference: a classroom does not own the teacher; avoids Teacher <-> Classroom cycle.
    weak var assignedTeacher: Teacher?

    init(roomNumber: String) {
        self.roomNumber = roomNumber
        print("[ARC] Classroom \(roomNumber) initialized")
    }

    deinit {
        print("[ARC] Classroom \(roomNumber) deinitialized")
    }
}

final class Teacher {
    let name: String
    var classroom: Classroom?

    // Closure property demonstrating capture-list cycle prevention
    var onLessonComplete: (() -> Void)?

    init(name: String) {
        self.name = name
        print("[ARC] Teacher \(name) initialized")
    }

    func configureSafeClosure() {
        // Using `[weak self]` prevents a strong reference cycle: Teacher -> onLessonComplete -> self
        onLessonComplete = { [weak self] in
            guard let self else {
                print("[Closure] Teacher already released.")
                return
            }
            print("[Closure] Lesson completed by \(self.name)")
        }
    }

    deinit {
        print("[ARC] Teacher \(name) deinitialized")
    }
}

// MARK: - 3. Strong Reference Cycle Demonstration (Before Fix)

final class LeakyNode {
    let name: String
    var partner: LeakyNode?
    var storedAction: (() -> Void)?

    init(name: String) {
        self.name = name
        print("[ARC] LeakyNode \(name) initialized")
    }

    func createClosureCycle() {
        // Strong capture of `self` inside a stored escaping closure creates a retain cycle.
        storedAction = {
            print("Running action for \(self.name)")
        }
    }

    deinit {
        print("[ARC] LeakyNode \(name) deinitialized")
    }
}

print("\n=== Retain Cycle Fix (Teacher <-> Classroom & Closure) ===")
do {
    let teacher = Teacher(name: "Prof. Nair")
    let room = Classroom(roomNumber: "Lab-402")
    teacher.classroom = room
    room.assignedTeacher = teacher
    teacher.configureSafeClosure()
    teacher.onLessonComplete?()
}
print("Exited Teacher/Classroom scope — both deinitialized above.")

print("\n=== Unfixed Retain Cycle Demo (Intentional Leak Observation) ===")
do {
    let nodeA = LeakyNode(name: "Node-A")
    let nodeB = LeakyNode(name: "Node-B")
    nodeA.partner = nodeB
    nodeB.partner = nodeA

    let closureLeaker = LeakyNode(name: "Closure-Leaker")
    closureLeaker.createClosureCycle()
    closureLeaker.storedAction?()
}
print("Exited LeakyNode scope — notice NO deinit logs printed for LeakyNode instances due to strong cycles.")
