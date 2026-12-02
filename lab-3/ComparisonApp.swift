#if canImport(UIKit)
import SwiftUI
import UIKit

/// Extension 1: Embed a UIKit ViewController inside SwiftUI.
struct GreetingUIKitRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> GreetingUIKitViewController {
        GreetingUIKitViewController()
    }

    func updateUIViewController(_ uiViewController: GreetingUIKitViewController, context: Context) {
        // No external SwiftUI state needs pushing into GreetingUIKitViewController in this demo.
    }
}

/// Extension 2: Embed a SwiftUI view inside UIKit via UIHostingController.
final class HostedSwiftUIScreenContainer: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let hostingController = UIHostingController(rootView: GreetingSwiftUIView())
        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hostingController.view)

        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        hostingController.didMove(toParent: self)
    }
}

@main
struct Lab3ComparisonApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack {
                    GreetingSwiftUIView()
                }
                .tabItem {
                    Label("SwiftUI", systemImage: "swift")
                }

                NavigationStack {
                    GreetingUIKitRepresentable()
                        .navigationTitle("UIKit")
                }
                .tabItem {
                    Label("UIKit", systemImage: "square.grid.2x2")
                }
            }
        }
    }
}
#endif
