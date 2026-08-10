import DSKit
import UIKit

enum ShortSignupSubmissionRecoveryPolicy {
  static let title = "가입을 완료하지 못했어요"
  static let message = "입력은 그대로 유지돼요. 연결 상태를 확인한 후 다시 시도해주세요."
  static let retryTitle = "다시 시도"
  static let reviewTitle = "선택 내용 확인"

  static func canStartSubmission(isInFlight: Bool) -> Bool {
    isInFlight == false
  }
}

enum ShortSignupPhotoRecoveryPolicy {
  static let title = "사진을 준비하지 못했어요"
  static let message = "선택한 사진은 그대로 유지돼요. 연결 상태를 확인한 후 다시 시도해주세요."
  static let retryTitle = "다시 시도"
  static let reviewTitle = "다른 사진 선택"

  static func canStartPreparation(isInFlight: Bool) -> Bool {
    isInFlight == false
  }
}

enum ShortSignupReauthenticationPolicy {
  static let title = "휴대폰 번호를 다시 확인해주세요"
  static let message = "인증 시간이 지났어요. 입력한 프로필은 이 기기에 최대 7일 보관되며, 다시 인증한 뒤 이어서 사용할 수 있어요."
  static let reauthenticateTitle = "휴대폰 다시 인증"
  static let reviewTitle = "입력 내용 확인"
}

final class ShortSignupSubmissionRecoveryViewController: TFBaseViewController {
  var onRetry: (() -> Void)?
  var onReview: (() -> Void)?

  private let dimView = UIView()
  private let cardView = UIView()
  private let titleLabel = UILabel()
  private let messageLabel = UILabel()
  private let retryButton = UIButton(type: .system)
  private let reviewButton = UIButton(type: .system)
  private let recoveryTitle: String
  private let recoveryMessage: String
  private let retryTitle: String
  private let reviewTitle: String

  init(
    title: String = ShortSignupSubmissionRecoveryPolicy.title,
    message: String = ShortSignupSubmissionRecoveryPolicy.message,
    retryTitle: String = ShortSignupSubmissionRecoveryPolicy.retryTitle,
    reviewTitle: String = ShortSignupSubmissionRecoveryPolicy.reviewTitle
  ) {
    recoveryTitle = title
    recoveryMessage = message
    self.retryTitle = retryTitle
    self.reviewTitle = reviewTitle
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .overFullScreen
    modalTransitionStyle = .crossDissolve
    isModalInPresentation = true
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func makeUI() {
    view.backgroundColor = .clear
    view.accessibilityViewIsModal = true

    dimView.backgroundColor = DSKitAsset.Color.DimColor.default.color

    cardView.backgroundColor = DSKitAsset.Color.neutral600.color
    cardView.layer.cornerRadius = 8
    cardView.clipsToBounds = true
    cardView.accessibilityViewIsModal = true

    titleLabel.text = recoveryTitle
    titleLabel.font = UIFontMetrics(forTextStyle: .title2).scaledFont(for: .thtH5Sb)
    titleLabel.textColor = DSKitAsset.Color.neutral50.color
    titleLabel.numberOfLines = 0
    titleLabel.adjustsFontForContentSizeCategory = true
    titleLabel.accessibilityTraits = .header

    messageLabel.text = recoveryMessage
    messageLabel.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtP1R)
    messageLabel.textColor = DSKitAsset.Color.neutral300.color
    messageLabel.numberOfLines = 0
    messageLabel.adjustsFontForContentSizeCategory = true

    var retryConfiguration = UIButton.Configuration.filled()
    retryConfiguration.title = retryTitle
    retryConfiguration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    retryConfiguration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    retryConfiguration.cornerStyle = .small
    retryConfiguration.contentInsets = NSDirectionalEdgeInsets(
      top: 14,
      leading: 18,
      bottom: 14,
      trailing: 18
    )
    retryButton.configuration = retryConfiguration
    retryButton.titleLabel?.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtSubTitle1B)
    retryButton.titleLabel?.adjustsFontForContentSizeCategory = true
    retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)

    var reviewConfiguration = UIButton.Configuration.plain()
    reviewConfiguration.title = reviewTitle
    reviewConfiguration.baseForegroundColor = DSKitAsset.Color.neutral50.color
    reviewConfiguration.contentInsets = NSDirectionalEdgeInsets(
      top: 14,
      leading: 18,
      bottom: 14,
      trailing: 18
    )
    reviewButton.configuration = reviewConfiguration
    reviewButton.titleLabel?.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtSubTitle2Sb)
    reviewButton.titleLabel?.adjustsFontForContentSizeCategory = true
    reviewButton.addTarget(self, action: #selector(reviewTapped), for: .touchUpInside)

    let copyStack = UIStackView(arrangedSubviews: [titleLabel, messageLabel])
    copyStack.axis = .vertical
    copyStack.spacing = 12

    let actionStack = UIStackView(arrangedSubviews: [retryButton, reviewButton])
    actionStack.axis = .vertical
    actionStack.spacing = 4

    let contentStack = UIStackView(arrangedSubviews: [copyStack, actionStack])
    contentStack.axis = .vertical
    contentStack.spacing = 24

    [dimView, cardView].forEach {
      $0.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview($0)
    }
    contentStack.translatesAutoresizingMaskIntoConstraints = false
    cardView.addSubview(contentStack)

    NSLayoutConstraint.activate([
      dimView.topAnchor.constraint(equalTo: view.topAnchor),
      dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

      cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
      cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
      cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
      cardView.topAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
      cardView.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),

      contentStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
      contentStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
      contentStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
      contentStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),

      retryButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 52),
      reviewButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 52)
    ])
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    UIAccessibility.post(notification: .screenChanged, argument: titleLabel)
  }

  @objc private func retryTapped() {
    setActionsEnabled(false)
    onRetry?()
  }

  @objc private func reviewTapped() {
    setActionsEnabled(false)
    onReview?()
  }

  private func setActionsEnabled(_ isEnabled: Bool) {
    retryButton.isEnabled = isEnabled
    reviewButton.isEnabled = isEnabled
  }
}

public enum ShortSignupSubmissionRecoveryPreviewFactory {
  public static func shortSignupSubmissionRecovery() -> UIViewController {
    let viewController = ShortSignupSubmissionRecoveryViewController()
    viewController.onRetry = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    viewController.onReview = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    return viewController
  }

  public static func shortSignupPhotoRecovery() -> UIViewController {
    let viewController = ShortSignupSubmissionRecoveryViewController(
      title: ShortSignupPhotoRecoveryPolicy.title,
      message: ShortSignupPhotoRecoveryPolicy.message,
      retryTitle: ShortSignupPhotoRecoveryPolicy.retryTitle,
      reviewTitle: ShortSignupPhotoRecoveryPolicy.reviewTitle
    )
    viewController.onRetry = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    viewController.onReview = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    return viewController
  }

  public static func shortSignupReauthentication() -> UIViewController {
    let viewController = ShortSignupSubmissionRecoveryViewController(
      title: ShortSignupReauthenticationPolicy.title,
      message: ShortSignupReauthenticationPolicy.message,
      retryTitle: ShortSignupReauthenticationPolicy.reauthenticateTitle,
      reviewTitle: ShortSignupReauthenticationPolicy.reviewTitle
    )
    viewController.onRetry = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    viewController.onReview = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    return viewController
  }
}
