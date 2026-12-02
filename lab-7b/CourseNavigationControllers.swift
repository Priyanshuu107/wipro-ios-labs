#if canImport(UIKit)
import UIKit

struct CourseRecord {
    let code: String
    let title: String
    let instructor: String
    let credits: Int
    let summary: String
}

final class CourseTableViewCell: UITableViewCell {
    static let reuseIdentifier = "CourseTableViewCell"

    private let codeBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .systemBlue
        return label
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator
        setupCellLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported; instantiate programmatically.")
    }

    private func setupCellLayout() {
        let stack = UIStackView(arrangedSubviews: [codeBadgeLabel, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor)
        ])
    }

    func configure(with course: CourseRecord) {
        codeBadgeLabel.text = "\(course.code) • \(course.credits) Credits"
        titleLabel.text = course.title
        subtitleLabel.text = "Instructor: \(course.instructor)"
    }
}

final class CourseListViewController: UIViewController {
    private var courses: [CourseRecord]
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No courses available.\nTap + or Reset to load sample courses."
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    init(courses: [CourseRecord] = CourseListViewController.sampleCourses) {
        self.courses = courses
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported.")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Courses"
        view.backgroundColor = .systemBackground

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Toggle Empty",
            style: .plain,
            target: self,
            action: #selector(toggleSampleData)
        )

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CourseTableViewCell.self, forCellReuseIdentifier: CourseTableViewCell.reuseIdentifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])

        refreshEmptyState()
    }

    @objc private func toggleSampleData() {
        courses = courses.isEmpty ? Self.sampleCourses : []
        tableView.reloadData()
        refreshEmptyState()
    }

    private func refreshEmptyState() {
        emptyStateLabel.isHidden = !courses.isEmpty
    }

    static let sampleCourses: [CourseRecord] = [
        CourseRecord(code: "IOS-701", title: "UIKit Auto Layout", instructor: "Prof. Nair", credits: 4, summary: "Master constraint-based layouts and adaptive stacks."),
        CourseRecord(code: "IOS-702", title: "Navigation & Hierarchy", instructor: "Prof. Rao", credits: 3, summary: "Build multi-screen flows with UINavigationController."),
        CourseRecord(code: "IOS-703", title: "Networking & Codable", instructor: "Prof. Sen", credits: 4, summary: "Fetch, decode, and test JSON APIs safely.")
    ]
}

extension CourseListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        courses.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CourseTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? CourseTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(with: courses[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let selectedCourse = courses[indexPath.row]
        // Pass model directly via initializer injection (no globals or force-unwrapped outlets).
        let detailVC = CourseDetailViewController(course: selectedCourse)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

final class CourseDetailViewController: UIViewController {
    private let course: CourseRecord

    init(course: CourseRecord) {
        self.course = course
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported.")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = course.code
        view.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.text = course.title
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.numberOfLines = 0

        let metaLabel = UILabel()
        metaLabel.text = "Instructor: \(course.instructor) • \(course.credits) Credits"
        metaLabel.font = .preferredFont(forTextStyle: .subheadline)
        metaLabel.textColor = .secondaryLabel

        let summaryLabel = UILabel()
        summaryLabel.text = course.summary
        summaryLabel.font = .preferredFont(forTextStyle: .body)
        summaryLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, metaLabel, summaryLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20)
        ])
    }
}
#endif
