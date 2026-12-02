#if canImport(XCTest)
import XCTest

final class EnrollmentUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func testValidEnrollmentDisplaysConfirmationResult() {
        let nameField = app.textFields["registration.nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5), "Name field should appear on launch")
        nameField.tap()
        nameField.typeText("Priyanshu")

        let emailField = app.textFields["registration.emailField"]
        XCTAssertTrue(emailField.exists)
        emailField.tap()
        emailField.typeText("priyanshu@wipro.com")

        let submitButton = app.buttons["registration.submitButton"]
        XCTAssertTrue(submitButton.exists)
        submitButton.tap()

        let successLabel = app.staticTexts["registration.successLabel"]
        XCTAssertTrue(successLabel.waitForExistence(timeout: 3), "Expected success confirmation label")
        XCTAssertTrue(successLabel.label.contains("Priyanshu"))
    }

    func testEmptyFormShowsValidationError() {
        let submitButton = app.buttons["registration.submitButton"]
        XCTAssertTrue(submitButton.waitForExistence(timeout: 5))
        submitButton.tap()

        let errorLabel = app.staticTexts["registration.errorLabel"]
        XCTAssertTrue(errorLabel.waitForExistence(timeout: 3), "Validation error should appear when submitting empty form")
        XCTAssertEqual(errorLabel.label, "Please enter a valid name and email.")
    }

    // Extension: List-to-detail navigation journey
    func testCourseListToDetailNavigation() {
        let courseRow = app.buttons["courses.row.IOS-101"]
        XCTAssertTrue(courseRow.waitForExistence(timeout: 5), "Course row IOS-101 should exist")
        courseRow.tap()

        let detailTitle = app.staticTexts["courseDetail.title"]
        XCTAssertTrue(detailTitle.waitForExistence(timeout: 3), "Detail screen title should appear after tap")
        XCTAssertEqual(detailTitle.label, "Swift Foundations")

        let detailCode = app.staticTexts["courseDetail.code"]
        XCTAssertTrue(detailCode.exists)
        XCTAssertEqual(detailCode.label, "Course Code: IOS-101")
    }
}
#endif
