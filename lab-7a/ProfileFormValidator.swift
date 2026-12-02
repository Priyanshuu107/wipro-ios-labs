import Foundation

struct ProfileFormData: Equatable {
    let name: String
    let email: String
    let course: String
}

struct ProfileFormErrors: Equatable {
    var nameError: String?
    var emailError: String?
    var courseError: String?

    var isValid: Bool {
        nameError == nil && emailError == nil && courseError == nil
    }
}

enum ProfileFormValidator {
    static func validate(name: String, email: String, course: String) -> (data: ProfileFormData?, errors: ProfileFormErrors) {
        var errors = ProfileFormErrors()

        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanName.count < 2 {
            errors.nameError = "Enter a full name (at least 2 characters)."
        }

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailParts = cleanEmail.split(separator: "@", omittingEmptySubsequences: false)
        let validEmail = emailParts.count == 2
            && !emailParts[0].isEmpty
            && emailParts[1].contains(".")
            && !emailParts[1].hasPrefix(".")
            && !emailParts[1].hasSuffix(".")
            && !cleanEmail.contains(" ")
        if !validEmail {
            errors.emailError = "Enter a valid email address (e.g. name@domain.com)."
        }

        let cleanCourse = course.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanCourse.isEmpty {
            errors.courseError = "Course name is required."
        }

        guard errors.isValid else {
            return (nil, errors)
        }
        return (ProfileFormData(name: cleanName, email: cleanEmail, course: cleanCourse), errors)
    }
}
