import DSKit
import MyPageInterface
import UIKit

public enum AccountWithdrawalPreviewFactory {
  public static func make(step: String) -> UIViewController {
    switch step {
    case "entry-confirmation":
      return AccountWithdrawalOverviewPreviewViewController(alertType: .deactivate)
    case "final-confirmation":
      return AccountWithdrawalOverviewPreviewViewController(alertType: .withdrawalRequest)
    case "completion":
      return WithdrawalCompleteViewController()
    default:
      return AccountWithdrawalOverviewPreviewViewController(alertType: nil)
    }
  }
}

private final class AccountWithdrawalOverviewPreviewViewController: TFBaseViewController {
  typealias CellType = MyPageDefaultTableViewCell

  private let mainView = AccountSettingView<CellType>()
  private let alertType: MyPageAlertType?
  private var didPresentAlert = false

  init(alertType: MyPageAlertType?) {
    self.alertType = alertType
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func loadView() {
    view = mainView
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    mainView.tableView.dataSource = self
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    guard didPresentAlert == false, let alertType else { return }
    didPresentAlert = true
    showAlert(
      title: alertType.title,
      message: alertType.message,
      topActionTitle: alertType.topActionTitle,
      bottomActionTitle: alertType.bottomActonTitle,
      dimColor: DSKitAsset.Color.DimColor.pauseDim.color
    )
  }

  override func navigationSetting() {
    super.navigationSetting()
    title = "계정 관리"
    navigationController?.setNavigationBarHidden(false, animated: false)
  }
}

extension AccountWithdrawalOverviewPreviewViewController: UITableViewDataSource {
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    1
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    guard let cell = tableView.dequeueReusableCell(
      withIdentifier: CellType.reuseIdentifier
    ) as? CellType else {
      return tableView.dequeueFallbackCell()
    }

    cell.containerView.text = "로그아웃"
    cell.containerView.secondaryText = "다음 로그인 때 다시 인증할 수 있어요."
    cell.containerView.accessoryType = .rightArrow
    return cell
  }

  func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    "계정 관리"
  }
}
