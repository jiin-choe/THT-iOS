import DSKit
import UIKit

final class LegalDocumentView: TFBaseView {
  let webContainer = UIView()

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
    button.configuration = configuration
    return button
  }()

  private let loadingIndicator = UIActivityIndicatorView(style: .large)

  private let stateIcon: UIImageView = {
    let view = UIImageView(image: UIImage(systemName: "doc.text.magnifyingglass"))
    view.tintColor = DSKitAsset.Color.primary500.color
    view.contentMode = .scaleAspectFit
    view.isAccessibilityElement = false
    return view
  }()

  private let stateLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textAlignment = .center
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private lazy var stateStack = UIStackView(arrangedSubviews: [stateIcon, stateLabel, retryButton])

  override func makeUI() {
    backgroundColor = DSKitAsset.Color.neutral700.color
    webContainer.backgroundColor = DSKitAsset.Color.neutral700.color
    loadingIndicator.color = DSKitAsset.Color.primary500.color
    loadingIndicator.hidesWhenStopped = true
    stateStack.axis = .vertical
    stateStack.spacing = 18
    stateStack.alignment = .fill
    stateStack.isHidden = true

    addSubviews(webContainer, loadingIndicator, stateStack)

    webContainer.snp.makeConstraints { $0.edges.equalTo(safeAreaLayoutGuide) }
    loadingIndicator.snp.makeConstraints { $0.center.equalToSuperview() }
    stateStack.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(40)
    }
    stateIcon.snp.makeConstraints { $0.height.equalTo(36) }
    retryButton.snp.makeConstraints { $0.height.greaterThanOrEqualTo(52) }
  }

  func render(_ state: LegalDocumentLoadState) {
    switch state {
    case .loading:
      webContainer.isHidden = true
      stateStack.isHidden = true
      loadingIndicator.startAnimating()
    case .loaded:
      webContainer.isHidden = false
      stateStack.isHidden = true
      loadingIndicator.stopAnimating()
    case let .unavailable(message), let .error(message):
      webContainer.isHidden = true
      stateLabel.text = message
      stateStack.isHidden = false
      loadingIndicator.stopAnimating()
      UIAccessibility.post(notification: .screenChanged, argument: stateLabel)
    }
  }
}
