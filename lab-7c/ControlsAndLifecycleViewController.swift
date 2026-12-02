#if canImport(UIKit)
import UIKit

final class ControlsAndLifecycleViewController: UIViewController {
    private let scrollView = UIScrollView()

    private let titleField: UITextField = {
        let field = UITextField()
        field.placeholder = "Session Note..."
        field.borderStyle = .roundedRect
        field.accessibilityLabel = "Session Note"
        return field
    }()

    private let reminderSwitch: UISwitch = {
        let toggle = UISwitch()
        toggle.isOn = true
        toggle.accessibilityLabel = "Enable Reminder"
        return toggle
    }()

    private let trackSegment: UISegmentedControl = {
        let control = UISegmentedControl(items: ["Swift", "UIKit", "SwiftUI"])
        control.selectedSegmentIndex = 0
        control.accessibilityLabel = "Study Track"
        return control
    }()

    private let hoursSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 1
        slider.maximumValue = 10
        slider.value = 3
        slider.accessibilityLabel = "Study Hours Per Day"
        return slider
    }()

    private let targetDatePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.accessibilityLabel = "Target Completion Date"
        return picker
    }()

    private let pushCheckScreenButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Push Preview Screen"
        let button = UIButton(configuration: config)
        button.accessibilityLabel = "Push Preview Screen"
        return button
    }()

    private let summaryLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .callout)
        label.textColor = .label
        label.backgroundColor = .secondarySystemBackground
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        return label
    }()

    private var lifecycleEvents: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Controls & Lifecycle"
        logLifecycle("viewDidLoad")
        setupUI()
        registerKeyboardObservers()
        updateSummaryPanel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        logLifecycle("viewWillAppear")
        // Lightweight refresh on every appearance
        updateSummaryPanel()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        logLifecycle("viewDidAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        logLifecycle("viewWillDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        logLifecycle("viewDidDisappear")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        titleField.addTarget(self, action: #selector(controlChanged), for: .editingChanged)
        reminderSwitch.addTarget(self, action: #selector(controlChanged), for: .valueChanged)
        trackSegment.addTarget(self, action: #selector(controlChanged), for: .valueChanged)
        hoursSlider.addTarget(self, action: #selector(controlChanged), for: .valueChanged)
        targetDatePicker.addTarget(self, action: #selector(controlChanged), for: .valueChanged)
        pushCheckScreenButton.addTarget(self, action: #selector(pushSecondScreen), for: .touchUpInside)

        let switchRow = makeLabeledRow(title: "Reminders", control: reminderSwitch)
        let dateRow = makeLabeledRow(title: "Target Date", control: targetDatePicker)

        let stack = UIStackView(arrangedSubviews: [
            titleField,
            switchRow,
            trackSegment,
            hoursSlider,
            dateRow,
            summaryLabel,
            pushCheckScreenButton
        ])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    private func makeLabeledRow(title: String, control: UIView) -> UIStackView {
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .body)
        let row = UIStackView(arrangedSubviews: [label, control])
        row.axis = .horizontal
        row.alignment = .center
        row.distribution = .equalSpacing
        return row
    }

    @objc private func controlChanged() {
        updateSummaryPanel()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func pushSecondScreen() {
        let previewVC = UIViewController()
        previewVC.title = "Summary Preview"
        previewVC.view.backgroundColor = .systemBackground
        navigationController?.pushViewController(previewVC, animated: true)
    }

    private func updateSummaryPanel() {
        let note = (titleField.text ?? "").isEmpty ? "(No note)" : (titleField.text ?? "")
        let track = trackSegment.titleForSegment(at: trackSegment.selectedSegmentIndex) ?? "Swift"
        let hours = Int(hoursSlider.value.rounded())
        let dateText = targetDatePicker.date.formatted(date: .abbreviated, time: .omitted)

        summaryLabel.text = """
        Note: \(note)
        Track: \(track) | Reminders: \(reminderSwitch.isOn ? "ON" : "OFF")
        Daily Goal: \(hours) hrs | Target: \(dateText)
        Lifecycle events: \(lifecycleEvents.joined(separator: " -> "))
        """
    }

    private func logLifecycle(_ method: String) {
        lifecycleEvents.append(method)
        print("[Lab7C] \(method)")
    }

    private func registerKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        scrollView.contentInset.bottom = frame.height + 16
        scrollView.verticalScrollIndicatorInsets.bottom = frame.height + 16
    }

    @objc private func keyboardWillHide() {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
}
#endif
