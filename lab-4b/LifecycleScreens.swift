#if canImport(UIKit)
import UIKit

final class PrimaryLifecycleViewController: UIViewController {
    private static let draftStorageKey = "lab4b.notesDraft"

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    private let draftTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Type a draft note (auto-saved on background)..."
        field.borderStyle = .roundedRect
        return field
    }()

    private let pushSecondButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Navigate to Screen 2"
        return UIButton(configuration: config)
    }()

    private let logTextView: UITextView = {
        let tv = UITextView()
        tv.isEditable = false
        tv.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.separator.cgColor
        tv.layer.cornerRadius = 8
        return tv
    }()

    private var appearanceCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Screen 1 (Lifecycle)"
        view.backgroundColor = .systemBackground
        LifecycleLogger.shared.log("Screen 1 -> viewDidLoad (called once per VC instance)")

        setupLayout()
        restoreDraftIfPresent()

        pushSecondButton.addTarget(self, action: #selector(openSecondScreen), for: .touchUpInside)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(saveDraftOnBackground),
            name: .persistDraftRequested,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        appearanceCount += 1
        LifecycleLogger.shared.log("Screen 1 -> viewWillAppear (count: \(appearanceCount))")
        // Lightweight refresh placed in viewWillAppear rather than viewDidLoad
        // so returning from Screen 2 updates the displayed count and event log.
        refreshSummary()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        LifecycleLogger.shared.log("Screen 1 -> viewDidAppear")
        logTextView.text = LifecycleLogger.shared.dumpLog()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        LifecycleLogger.shared.log("Screen 1 -> viewWillDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        LifecycleLogger.shared.log("Screen 1 -> viewDidDisappear")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupLayout() {
        let stack = UIStackView(arrangedSubviews: [statusLabel, draftTextField, pushSecondButton, logTextView])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    private func refreshSummary() {
        statusLabel.text = "Screen 1 appearances: \(appearanceCount) | Last refreshed: \(Date().formatted(date: .omitted, time: .standard))"
        logTextView.text = LifecycleLogger.shared.dumpLog()
    }

    @objc private func openSecondScreen() {
        navigationController?.pushViewController(SecondaryLifecycleViewController(), animated: true)
    }

    // Extension: Persist draft on background and restore on return/launch
    @objc private func saveDraftOnBackground() {
        UserDefaults.standard.set(draftTextField.text ?? "", forKey: Self.draftStorageKey)
        LifecycleLogger.shared.log("Screen 1 -> Persisted draft to UserDefaults")
    }

    private func restoreDraftIfPresent() {
        if let saved = UserDefaults.standard.string(forKey: Self.draftStorageKey), !saved.isEmpty {
            draftTextField.text = saved
            LifecycleLogger.shared.log("Screen 1 -> Restored draft from UserDefaults")
        }
    }
}

final class SecondaryLifecycleViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Screen 2"
        view.backgroundColor = .secondarySystemBackground
        LifecycleLogger.shared.log("Screen 2 -> viewDidLoad")

        let label = UILabel()
        label.text = "Pop back to observe repeated Screen 1 appearance callbacks."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        LifecycleLogger.shared.log("Screen 2 -> viewWillAppear")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        LifecycleLogger.shared.log("Screen 2 -> viewDidAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        LifecycleLogger.shared.log("Screen 2 -> viewWillDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        LifecycleLogger.shared.log("Screen 2 -> viewDidDisappear")
    }
}
#endif
