import SwiftUI

struct GreetingSwiftUIView: View {
    @State private var nameInput: String = ""
    @State private var greetingResult: String = "Enter your name and tap Greet."

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("SwiftUI Greeting Screen")
                .font(.title2.bold())

            TextField("Enter your name", text: $nameInput)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()

            Button("Greet") {
                let trimmed = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
                greetingResult = trimmed.isEmpty
                    ? "Please enter a name first."
                    : "Hello, \(trimmed)! (Updated via @State)"
            }
            .buttonStyle(.borderedProminent)

            Text(greetingResult)
                .font(.body)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(20)
        .navigationTitle("SwiftUI")
    }
}

#Preview {
    NavigationStack {
        GreetingSwiftUIView()
    }
}
