import Core
import DSKit
import UIKit

final class AlarmSettingView: TFBaseView {
  let tableView: UITableView = {
    let tableView = UITableView(frame: .zero, style: .insetGrouped)
    tableView.backgroundColor = DSKitAsset.Color.neutral700.color
    tableView.separatorStyle = .singleLine
    tableView.separatorColor = DSKitAsset.Color.neutral500.color
    tableView.rowHeight = UITableView.automaticDimension
    tableView.estimatedRowHeight = 92
    tableView.showsVerticalScrollIndicator = false
    tableView.register(cellType: AlarmSettingCell.self)
    tableView.register(cellType: SystemNotificationPermissionCell.self)
    return tableView
  }()

  let retryButton: UIButton = {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.filled()
    configuration.title = "다시 시도"
    configuration.image = UIImage(systemName: "arrow.clockwise")
    configuration.imagePadding = 8
    configuration.cornerStyle = .fixed
    configuration.background.cornerRadius = 8
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
      var attributes = attributes
      attributes.font = UIFontMetrics(forTextStyle: .headline).scaledFont(
        for: .systemFont(ofSize: 17, weight: .semibold),
        maximumPointSize: 28
      )
      return attributes
    }
    button.configuration = configuration
    return button
  }()

  let saveButton: UIButton = {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.filled()
    configuration.title = "변경사항 저장"
    configuration.cornerStyle = .fixed
    configuration.background.cornerRadius = 8
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
      var attributes = attributes
      attributes.font = UIFontMetrics(forTextStyle: .headline).scaledFont(
        for: .systemFont(ofSize: 17, weight: .semibold),
        maximumPointSize: 28
      )
      return attributes
    }
    button.configuration = configuration
    return button
  }()

  private let loadingIndicator = UIActivityIndicatorView(style: .large)

  private let errorLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textAlignment = .center
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private lazy var errorStack = UIStackView(arrangedSubviews: [errorLabel, retryButton])

  override func makeUI() {
    backgroundColor = DSKitAsset.Color.neutral700.color
    loadingIndicator.color = DSKitAsset.Color.primary500.color
    loadingIndicator.hidesWhenStopped = true

    errorStack.axis = .vertical
    errorStack.spacing = 18
    errorStack.alignment = .fill
    errorStack.isHidden = true

    addSubviews(tableView, saveButton, loadingIndicator, errorStack)

    saveButton.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20)
      $0.bottom.equalTo(safeAreaLayoutGuide).inset(12)
      $0.height.greaterThanOrEqualTo(56)
    }

    tableView.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(saveButton.snp.top).offset(-8)
    }

    loadingIndicator.snp.makeConstraints {
      $0.center.equalToSuperview()
    }

    errorStack.snp.makeConstraints {
      $0.center.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(40)
    }

    retryButton.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(52)
    }

    render(.loading)
  }

  func render(_ state: AlarmSettingLoadState) {
    switch state {
    case .loading:
      tableView.isHidden = true
      saveButton.isHidden = true
      errorStack.isHidden = true
      loadingIndicator.startAnimating()
    case .loaded:
      tableView.isHidden = false
      saveButton.isHidden = false
      errorStack.isHidden = true
      loadingIndicator.stopAnimating()
    case let .error(message):
      tableView.isHidden = true
      saveButton.isHidden = true
      errorLabel.text = message
      errorStack.isHidden = false
      loadingIndicator.stopAnimating()
      UIAccessibility.post(notification: .screenChanged, argument: errorLabel)
    }
  }

  func setSaving(_ isSaving: Bool) {
    saveButton.configuration?.showsActivityIndicator = isSaving
    saveButton.configuration?.title = isSaving ? "저장 중" : "변경사항 저장"
    saveButton.accessibilityValue = isSaving ? "진행 중" : nil
  }
}
