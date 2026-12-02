import SwiftUI

struct Lab10BCourse: Identifiable, Hashable {
    let id: String
    let title: String
}

struct EnrollmentAutomationRootView: View {
    @State private var nameInput: String = ""
    @State private var emailInput: String = ""
    @State private var resultText: String = ""
    @State private var hasError: Bool = false

    private let courses: [Lab10BCourse] = [
        Lab10BCourse(id: "IOS-101", title: "Swift Foundations"),
        Lab10BCourse(id: "IOS-102", title: "UIKit & Auto Layout")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Registration") {
                    TextField("Student Name", text: $nameInput)
                        .accessibilityIdentifier("registration.nameField")

                    TextField("Email Address", text: $emailInput)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("registration.emailField")

                    Button("Submit Enrollment") {
                        submit()
                    }
                    .accessibilityIdentifier("registration.submitButton")
                }

                if !resultText.isEmpty {
                    Section("Status") {
                        Text(resultText)
                            .foregroundStyle(hasError ? .red : .green)
                            .accessibilityIdentifier(hasError ? "registration.errorLabel" : "registration.successLabel")
                    }
                }

                Section("Courses") {
                    ForEach(courses) { course in
                        NavigationLink(value: course) {
                            Text(course.title)
                        }
                        .accessibilityIdentifier("courses.row.\(course.id)")
                    }
                }
            }
            .navigationTitle("Enrollment")
            .navigationDestination(for: Lab10BCourse.self) { course in
                VStack(spacing: 12) {
                    Text(course.title)
                        .font(.title.bold())
                        .accessibilityIdentifier("courseDetail.title")
                    Text("Course Code: \(course.id)")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("courseDetail.code")
                }
                .padding()
                .navigationTitle(course.id)
            }
        }
    }

    private func submit() {
        let trimmedName = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = emailInput.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty, trimmedEmail.contains("@"), trimmedEmail.contains(".") else {
            hasError = true
            resultText = "Please enter a valid name and email."
            return
        }

        hasError = false
        resultText = "Enrolled \(trimmedName) (\(trimmedEmail))"
    }
}
