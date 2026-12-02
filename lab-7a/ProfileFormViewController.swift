#if canImport(UIKit)
import UIKit

final class ProfileFormViewController: UIViewController, UITextFieldDelegate {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let headingLabel: UILabel = {
        let label = UILabel()
        label.text = "Student Profile"
        label.font = .preferredFont(forTextStyle: .largeTitle)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        return label
    }()

    private lazy var nameField = makeField(
        placeholder: "Full Name",
        keyboard: .default,
        contentType: .name,
        accessibilityLabel: "Full Name",
        returnKey: .next
    )

    private lazy var emailField = makeField(
        placeholder: "Email Address",
        keyboard: .emailAddress,
        contentType: .emailAddress,
        accessibilityLabel: "Email Address",
        returnKey: .next
    )

    private lazy var courseField = makeField(
        placeholder: "Course (e.g., iOS Engineering)",
        keyboard: .default,
        contentType: nil,
        accessibilityLabel: "Course Name",
        returnKey: .done
    )

    private let nameErrorLabel = makeErrorLabel()
    private let emailErrorLabel = makeErrorLabel()
    private let courseErrorLabel = makeErrorLabel()

    private let submitButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Submit Profile"
        let button = UIButton(configuration: config)
        button.accessibilityLabel = "Submit Profile"
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        return button
    }()

    private let resultLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Profile Form"
        setupHierarchyAndConstraints()
        setupKeyboardDismissal()
        submitButton.addTarget(self, action: #selector(handleSubmit), for: .touchUpInside)
    }

    private func makeField(
        placeholder: String,
        keyboard: UIKeyboardType,
        contentType: UITextContentType?,
        accessibilityLabel: String,
        returnKey: UIReturnKeyType
    ) -> UITextField {
        let field = UITextField()
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.keyboardType = keyboard
        field.textContentType = contentType
        field.autocapitalizationType = keyboard == .emailAddress ? .none : .words
        field.autocorrectionType = keyboard == .emailAddress ? .no : .default
        field.returnKeyType = returnKey
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.accessibilityLabel = accessibilityLabel
        field.delegate = self
        return field
    }

    private static func makeErrorLabel() -> UILabel {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .systemRed
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }

    private func setupHierarchyAndConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 10

        [
            headingLabel,
            nameField, nameErrorLabel,
            emailField, emailErrorLabel,
            courseField, courseErrorLabel,
            submitButton,
            resultLabel
        ].forEach { contentStack.addArrangedSubview($0) }

        contentStack.setCustomSpacing(20, after: headingLabel)
        contentStack.setCustomSpacing(18, after: courseErrorLabel)

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40)
        ])
    }

    private func setupKeyboardDismissal() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameField:
            emailField.becomeFirstResponder()
        case emailField:
            courseField.becomeFirstResponder()
        default:
            textField.resignFirstResponder()
            handleSubmit()
        }
        return true
    }

    @objc private func handleSubmit() {
        dismissKeyboard()
        let outcome = ProfileFormValidator.validate(
            name: nameField.text ?? "",
            email: emailField.text ?? "",
            course: courseField.text ?? ""
        )

        updateInlineError(nameErrorLabel, message: outcome.errors.nameError)
        updateInlineError(emailErrorLabel, message: outcome.errors.emailError)
        updateInlineError(courseErrorLabel, message: outcome.errors.courseError)

        guard let valid = outcome.data else {
            resultLabel.text = "Please fix the highlighted fields."
            let alert = UIAlertController(
                title: "Invalid Profile",
                message: "Some required fields are invalid or missing.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        resultLabel.textColor = .systemGreen
        resultLabel.text = "Submitted: \(valid.name) (\(valid.email)) — \(valid.course)"
    }

    private func updateInlineError(_ label: UILabel, message: String?) {
        label.text = message
        label.isHidden = (message == nil)
    }
}
#endif
