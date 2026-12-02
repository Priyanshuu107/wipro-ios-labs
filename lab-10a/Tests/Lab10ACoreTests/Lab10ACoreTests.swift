import XCTest
@testable import Lab10ACore

private struct MockCourseService: CourseDirectoryServicing {
    let outcome: Result<[String], Error>

    func fetchCourseTitles() async throws -> [String] {
        try outcome.get()
    }
}

final class Lab10ACoreTests: XCTestCase {
    // MARK: - Grade Calculation Tests (Normal, Boundary, Invalid)

    func testGradeCalculationReturnsAPlusForHighAverageAndGoodAttendance() throws {
        let grade = try GradeCalculator.calculateGrade(marks: [95, 92, 90], attendance: 90)
        XCTAssertEqual(grade, "A+")
    }

    func testGradeCalculationBoundaryPassAt40MarksAnd75Attendance() throws {
        let grade = try GradeCalculator.calculateGrade(marks: [40, 40, 40], attendance: 75)
        XCTAssertEqual(grade, "D")
    }

    func testGradeCalculationReturnsFWhenAttendanceBelowMinimum() throws {
        let grade = try GradeCalculator.calculateGrade(marks: [95, 95], attendance: 74.9)
        XCTAssertEqual(grade, "F")
    }

    func testGradeCalculationThrowsForOutOfRangeMark() {
        XCTAssertThrowsError(try GradeCalculator.calculateGrade(marks: [80, 105], attendance: 85)) { error in
            XCTAssertEqual(error as? GradeError, .invalidMark(105))
        }
    }

    func testGradeCalculationThrowsForNegativeAttendance() {
        XCTAssertThrowsError(try GradeCalculator.calculateGrade(marks: [80], attendance: -1)) { error in
            XCTAssertEqual(error as? GradeError, .invalidAttendance(-1))
        }
    }

    // MARK: - Form Validation Tests

    func testFormValidationAcceptsValidNameAndEmail() {
        XCTAssertTrue(FormValidator.isValidRegistration(name: "Priyanshu", email: "priyanshu@wipro.com"))
    }

    func testFormValidationRejectsWhitespaceNameAndMalformedEmail() {
        XCTAssertFalse(FormValidator.isValidRegistration(name: "   ", email: "priyanshu@wipro.com"))
        XCTAssertFalse(FormValidator.isValidRegistration(name: "Priyanshu", email: "invalid-email"))
    }

    // MARK: - ViewModel Tests

    func testViewModelAddAndToggleUpdatesCompletedCount() {
        let vm = StudyTaskViewModel()
        XCTAssertFalse(vm.addTask(title: "   "))
        XCTAssertTrue(vm.addTask(title: "Write XCTest cases"))
        XCTAssertEqual(vm.tasks.count, 1)
        XCTAssertEqual(vm.completedCount(), 0)

        let id = vm.tasks[0].id
        vm.toggleTask(id: id)
        XCTAssertEqual(vm.completedCount(), 1)
    }

    // MARK: - Extension: Async Service with Deterministic Mock

    func testCourseDirectoryLoaderSortsAndCleansMockedTitles() async throws {
        let service = MockCourseService(outcome: .success(["  UIKit ", "", "Async Swift", "SwiftUI"]))
        let loader = CourseDirectoryLoader(service: service)

        let titles = try await loader.loadSortedTitles()

        XCTAssertEqual(titles, ["Async Swift", "SwiftUI", "UIKit"])
    }

    func testCourseDirectoryLoaderPropagatesServiceError() async {
        struct SampleFailure: Error, Equatable {}
        let service = MockCourseService(outcome: .failure(SampleFailure()))
        let loader = CourseDirectoryLoader(service: service)

        do {
            _ = try await loader.loadSortedTitles()
            XCTFail("Expected SampleFailure to be thrown")
        } catch {
            XCTAssertTrue(error is SampleFailure)
        }
    }
}
