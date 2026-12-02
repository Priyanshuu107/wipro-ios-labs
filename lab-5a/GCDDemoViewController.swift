#if canImport(UIKit)
import UIKit

final class GCDDemoViewController: UIViewController {
    private let runSingleButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Run Slow Background Job"
        return UIButton(configuration: config)
    }()

    private let runConcurrentButton: UIButton = {
        var config = UIButton.Configuration.tinted()
        config.title = "Run Two Concurrent Jobs (DispatchGroup)"
        return UIButton(configuration: config)
    }()

    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Ready."
        label.numberOfLines = 0
        return label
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

    private var isWorking = false {
        didSet {
            runSingleButton.isEnabled = !isWorking
            runConcurrentButton.isEnabled = !isWorking
            if isWorking {
                activityIndicator.startAnimating()
            } else {
                activityIndicator.stopAnimating()
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lab 5A: GCD"
        view.backgroundColor = .systemBackground
        setupLayout()

        runSingleButton.addTarget(self, action: #selector(didTapSingleJob), for: .touchUpInside)
        runConcurrentButton.addTarget(self, action: #selector(didTapConcurrentJobs), for: .touchUpInside)
    }

    private func setupLayout() {
        let headerRow = UIStackView(arrangedSubviews: [activityIndicator, statusLabel])
        headerRow.axis = .horizontal
        headerRow.spacing = 8

        let stack = UIStackView(arrangedSubviews: [runSingleButton, runConcurrentButton, headerRow, logTextView])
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

    private func appendLog(_ message: String) {
        let threadTag = Thread.isMainThread ? "MAIN" : "BG"
        let queueLabel = String(cString: __dispatch_queue_get_label(nil))
        let formatted = "[\(threadTag) | \(queueLabel)] \(message)"
        print(formatted)

        let updateUI = { [weak self] in
            guard let self else { return }
            self.logTextView.text += (self.logTextView.text.isEmpty ? "" : "\n") + formatted
        }
        if Thread.isMainThread {
            updateUI()
        } else {
            DispatchQueue.main.async(execute: updateUI)
        }
    }

    @objc private func didTapSingleJob() {
        guard !isWorking else { return }
        isWorking = true
        statusLabel.text = "Processing on background queue..."
        appendLog("Tapped Run Slow Background Job (button disabled)")

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.appendLog("Started heavy computation on global queue")
            Thread.sleep(forTimeInterval: 1.5)

            // Simulate delayed network/storage response using asyncAfter
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.6) { [weak self] in
                self?.appendLog("Finished delayed step on utility queue")
                let result = "Computed 42 course metrics"

                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    self.appendLog("Updating UI on DispatchQueue.main")
                    self.statusLabel.text = result
                    self.isWorking = false
                }
            }
        }
    }

    // Extension: Run two independent operations concurrently and collect their results safely
    @objc private func didTapConcurrentJobs() {
        guard !isWorking else { return }
        isWorking = true
        statusLabel.text = "Running 2 concurrent operations..."
        appendLog("Starting DispatchGroup concurrent work")

        let group = DispatchGroup()
        let syncQueue = DispatchQueue(label: "com.wipro.lab5a.resultsSync")
        var profileSummary = ""
        var enrollmentCount = 0

        group.enter()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.appendLog("Job A (fetch profile) running")
            Thread.sleep(forTimeInterval: 1.0)
            syncQueue.sync { profileSummary = "Priyanshu (iOS Track)" }
            group.leave()
        }

        group.enter()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.appendLog("Job B (fetch enrollments) running")
            Thread.sleep(forTimeInterval: 1.2)
            syncQueue.sync { enrollmentCount = 6 }
            group.leave()
        }

        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.appendLog("DispatchGroup notified on main queue")
            self.statusLabel.text = "\(profileSummary) — \(enrollmentCount) courses"
            self.isWorking = false
        }
    }
}
#endif
