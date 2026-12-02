import SwiftUI

enum EventTrack: String, CaseIterable, Identifiable {
    case swift = "Swift Core"
    case uikit = "UIKit"
    case swiftui = "SwiftUI"
    case testing = "Testing & Perf"

    var id: String { rawValue }
}

struct EventRegistrationFormView: View {
    @State private var attendeeName: String = ""
    @State private var attendeeEmail: String = ""
    @State private var selectedTrack: EventTrack = .swiftui
    @State private var needsLaptopSeat: Bool = true
    @State private var agreedToTerms: Bool = false

    @State private var showingReviewSheet: Bool = false
    @State private var confirmationMessage: String?

    private var trimmedName: String {
        attendeeName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedEmail: String {
        attendeeEmail.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var validationError: String? {
        if trimmedName.isEmpty {
            return "Full name is required."
        }
        let parts = trimmedEmail.split(separator: "@", omittingEmptySubsequences: false)
        if parts.count != 2 || parts[0].isEmpty || !parts[1].contains(".") {
            return "Enter a valid email address."
        }
        if !agreedToTerms {
            return "Accept the event code of conduct to proceed."
        }
        return nil
    }

    private var isSubmitDisabled: Bool {
        validationError != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Attendee Details") {
                    TextField("Full Name", text: $attendeeName)
                        .textContentType(.name)
                    TextField("Email Address", text: $attendeeEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Session Preferences") {
                    Picker("Workshop Track", selection: $selectedTrack) {
                        ForEach(EventTrack.allCases) { track in
                            Text(track.rawValue).tag(track)
                        }
                    }

                    Toggle("Reserve Power & Desk Seat", isOn: $needsLaptopSeat)
                    Toggle("Agree to Code of Conduct", isOn: $agreedToTerms)
                }

                if let error = validationError {
                    Section("Validation") {
                        Label(error, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }

                Section {
                    Button("Review & Submit") {
                        showingReviewSheet = true
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .disabled(isSubmitDisabled)
                }

                if let confirmation = confirmationMessage {
                    Section("Confirmation") {
                        Label(confirmation, systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Event Registration")
            .sheet(isPresented: $showingReviewSheet) {
                RegistrationReviewSheet(
                    name: trimmedName,
                    email: trimmedEmail,
                    track: selectedTrack,
                    needsSeat: needsLaptopSeat
                ) {
                    confirmationMessage = "Registered \(trimmedName) for \(selectedTrack.rawValue)."
                    showingReviewSheet = false
                }
            }
        }
    }
}

/// Extension: Review screen presented before final submission.
struct RegistrationReviewSheet: View {
    let name: String
    let email: String
    let track: EventTrack
    let needsSeat: Bool
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Review Your Registration") {
                    LabeledContent("Name", value: name)
                    LabeledContent("Email", value: email)
                    LabeledContent("Track", value: track.rawValue)
                    LabeledContent("Desk Seat", value: needsSeat ? "Yes" : "No")
                }

                Section {
                    Button("Confirm Registration", action: onConfirm)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .navigationTitle("Review")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Edit") { dismiss() }
                }
            }
        }
    }
}
