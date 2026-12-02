import Photos
import SwiftUI

struct AppMetadataInspector {
    let displayName: String
    let bundleID: String
    let version: String
    let buildNumber: String

    static func current(bundle: Bundle = .main) -> AppMetadataInspector {
        let info = bundle.infoDictionary ?? [:]
        return AppMetadataInspector(
            displayName: (info["CFBundleDisplayName"] as? String) ?? (info["CFBundleName"] as? String) ?? "Unknown",
            bundleID: bundle.bundleIdentifier ?? "Unconfigured",
            version: (info["CFBundleShortVersionString"] as? String) ?? "0.0.0",
            buildNumber: (info["CFBundleVersion"] as? String) ?? "0"
        )
    }
}

struct ConfigAuditView: View {
    private let metadata = AppMetadataInspector.current()
    @State private var photoStatusText: String = "Not requested"

    var body: some View {
        NavigationStack {
            Form {
                // Non-sensitive feature: inspect bundle metadata safely without permissions
                Section("Bundle Metadata (No Sensitive Permission)") {
                    LabeledContent("Display Name", value: metadata.displayName)
                    LabeledContent("Bundle Identifier", value: metadata.bundleID)
                    LabeledContent("Version", value: metadata.version)
                    LabeledContent("Build Number", value: metadata.buildNumber)
                    #if DEBUG
                    LabeledContent("Build Config", value: "Debug")
                    #else
                    LabeledContent("Build Config", value: "Release")
                    #endif
                }

                // Optional permission-backed check handling denied state gracefully
                Section("Optional Photo Library Permission") {
                    LabeledContent("Authorization Status", value: photoStatusText)
                    Button("Check / Request Photo Access") {
                        Task { await requestPhotoPermission() }
                    }
                    if photoStatusText.contains("Denied") || photoStatusText.contains("Restricted") {
                        Text("Access was denied. You can continue using the app normally or enable Photo access in Settings.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Project Audit")
            .onAppear {
                photoStatusText = label(for: PHPhotoLibrary.authorizationStatus(for: .readWrite))
            }
        }
    }

    @MainActor
    private func requestPhotoPermission() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        photoStatusText = label(for: status)
    }

    private func label(for status: PHAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "Authorized"
        case .limited: return "Limited Access"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        case .notDetermined: return "Not Determined"
        @unknown default: return "Unknown"
        }
    }
}
