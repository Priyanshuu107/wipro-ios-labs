#if canImport(UIKit)
import UIKit

final class GreetingUIKitViewController: UIViewController {
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "UIKit Greeting Screen"
        label.font = .preferredFont(forTextStyle: .title2)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let nameTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Enter your name"
        field.borderStyle = .roundedRect
        field.autocorrectionType = .no
        return field
    }()

    private let greetButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Greet"
        return UIButton(configuration: config)
    }()

    private let resultLabel: UILabel = {
        let label = UILabel()
        label.text = "Enter your name and tap Greet."
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "UIKit"
        setupLayout()
        greetButton.addTarget(self, action: #selector(handleGreetTap), for: .touchUpInside)
    }

    private func setupLayout() {
        let stack = UIStackView(arrangedSubviews: [titleLabel, nameTextField, greetButton, resultLabel])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20)
        ])
    }

    @objc private func handleGreetTap() {
        let trimmed = (nameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        resultLabel.text = trimmed.isEmpty
            ? "Please enter a name first."
            : "Hello, \(trimmed)! (Updated imperatively via UILabel)"
    }
}
#endif
