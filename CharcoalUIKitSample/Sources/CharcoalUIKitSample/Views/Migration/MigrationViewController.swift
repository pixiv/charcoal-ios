import Charcoal
import UIKit

/// 廃止予定のコンポーネントと、移行先の標準 API の挙動を比較する画面の一覧
final class MigrationViewController: UIViewController {
    private enum Item: String, CaseIterable {
        case hints = "Hints"
        case balloon = "Balloon"
        case tooltip = "Tooltip"
        case spinner = "Spinner"
        case textField = "TextField"

        func makeViewController() -> UIViewController {
            switch self {
            case .hints:
                return HintMigrationViewController()
            case .balloon:
                return BalloonMigrationViewController()
            case .tooltip:
                return TooltipMigrationViewController()
            case .spinner:
                return SpinnerMigrationViewController()
            case .textField:
                return TextFieldMigrationViewController()
            }
        }
    }

    private lazy var tableView: UITableView = {
        let view = UITableView(frame: .zero, style: .insetGrouped)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.dataSource = self
        view.delegate = self
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

extension MigrationViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        Item.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell") ?? UITableViewCell(style: .default, reuseIdentifier: "Cell")
        cell.textLabel?.text = Item.allCases[indexPath.row].rawValue
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_: UITableView, titleForFooterInSection _: Int) -> String? {
        "各画面で、廃止予定の Charcoal コンポーネントと移行先の標準 API を並べて比較できます。Modal には UIKit 版がないため、SwiftUI のサンプルで確認してください。"
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = Item.allCases[indexPath.row]
        let viewController = item.makeViewController()
        viewController.title = item.rawValue
        navigationController?.pushViewController(viewController, animated: true)
    }
}
