import Core
import DSKit
import UIKit

final class MarketingConsentView: TFBaseView {
  let consentSwitch: UISwitch = {
    let control = UISwitch()
    control.onTintColor = DSKitAsset.Color.primary500.color
    control.accessibilityLabel = "마케팅 정보 수신"
    return control
  }()

  let documentButton: UIButton = {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.plain()
    configuration.title = "동의 문서 확인"
    configuration.image = UIImage(systemName: "chevron.right")
    configuration.imagePlacement = .trailing
    configuration.imagePadding = 8
    configuration.baseForegroundColor = DSKitAsset.Color.neutral50.color
    configuration.contentInsets = .zero
    button.configuration = configuration
    button.contentHorizontalAlignment = .leading
    button.accessibilityHint = "현재 적용되는 동의 문서를 엽니다."
    return button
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
    button.configuration = configuration
    return button
  }()

  private let scrollView = UIScrollView()
  private let contentView = UIView()
  private let loadingIndicator = UIActivityIndicatorView(style: .large)

  private let eyebrowLabel: UILabel = {
    let label = UILabel()
    label.text = "선택"
    label.font = .preferredFont(forTextStyle: .caption1)
    label.adjustsFontForContentSizeCategory = true
    label.textColor = DSKitAsset.Color.primary500.color
    return label
  }()

  private let titleLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .headline)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral50.color
    return label
  }()

  private let descriptionLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let switchTitleLabel: UILabel = {
    let label = UILabel()
    label.text = "혜택·이벤트 알림 받기"
    label.font = .preferredFont(forTextStyle: .headline)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral50.color
    return label
  }()

  private let switchDescriptionLabel: UILabel = {
    let label = UILabel()
    label.text = "동의하지 않아도 서비스 이용에는 영향이 없어요."
    label.font = .preferredFont(forTextStyle: .subheadline)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let versionLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .footnote)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let footerLabel: UILabel = {
    let label = UILabel()
    label.text = "이 설정은 서비스 이용에 필요한 알림과 별도로 관리됩니다. 변경 결과는 서버 확인 후에만 저장됩니다."
    label.font = .preferredFont(forTextStyle: .footnote)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let stateIcon: UIImageView = {
    let view = UIImageView(image: UIImage(systemName: "exclamationmark.shield"))
    view.tintColor = DSKitAsset.Color.primary500.color
    view.contentMode = .scaleAspectFit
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

  private lazy var titleStack = UIStackView(arrangedSubviews: [eyebrowLabel, titleLabel, descriptionLabel])
  private lazy var switchTextStack = UIStackView(arrangedSubviews: [switchTitleLabel, switchDescriptionLabel])
  private lazy var switchRow = UIStackView(arrangedSubviews: [switchTextStack, consentSwitch])
  private lazy var documentStack = UIStackView(arrangedSubviews: [documentButton, versionLabel])
  private lazy var mainStack = UIStackView(arrangedSubviews: [titleStack, separator(), switchRow, separator(), documentStack, footerLabel])
  private lazy var stateStack = UIStackView(arrangedSubviews: [stateIcon, stateLabel, retryButton])

  override func makeUI() {
    backgroundColor = DSKitAsset.Color.neutral700.color

    scrollView.alwaysBounceVertical = true
    scrollView.showsVerticalScrollIndicator = false
    titleStack.axis = .vertical
    titleStack.spacing = 10
    switchTextStack.axis = .vertical
    switchTextStack.spacing = 6
    switchRow.axis = .horizontal
    switchRow.alignment = .center
    switchRow.spacing = 20
    documentStack.axis = .vertical
    documentStack.alignment = .fill
    documentStack.spacing = 8
    mainStack.axis = .vertical
    mainStack.spacing = 24
    stateStack.axis = .vertical
    stateStack.alignment = .fill
    stateStack.spacing = 18
    stateStack.isHidden = true
    loadingIndicator.color = DSKitAsset.Color.primary500.color
    loadingIndicator.hidesWhenStopped = true

    addSubviews(scrollView, saveButton, loadingIndicator, stateStack)
    scrollView.addSubview(contentView)
    contentView.addSubview(mainStack)

    saveButton.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(20)
      $0.bottom.equalTo(safeAreaLayoutGuide).inset(12)
      $0.height.greaterThanOrEqualTo(56)
    }

    scrollView.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(saveButton.snp.top).offset(-8)
    }

    contentView.snp.makeConstraints {
      $0.edges.equalTo(scrollView.contentLayoutGuide)
      $0.width.equalTo(scrollView.frameLayoutGuide)
    }

    mainStack.snp.makeConstraints {
      $0.top.equalToSuperview().inset(28)
      $0.leading.trailing.equalToSuperview().inset(24)
      $0.bottom.equalToSuperview().inset(32)
    }

    consentSwitch.snp.makeConstraints {
      $0.width.greaterThanOrEqualTo(51)
    }

    loadingIndicator.snp.makeConstraints {
      $0.center.equalToSuperview()
    }

    stateStack.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(40)
    }

    stateIcon.snp.makeConstraints {
      $0.height.equalTo(36)
    }

    retryButton.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(52)
    }

    render(.loading)
    updateAccessibilityLayout()
    registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) {
      (view: Self, _: UITraitCollection) in
      view.updateAccessibilityLayout()
    }
  }

  func configure(_ content: MarketingConsentContent) {
    titleLabel.text = content.title
    descriptionLabel.text = content.description
    descriptionLabel.isHidden = content.description?.isEmpty != false
    versionLabel.text = content.versionText
    consentSwitch.setOn(content.isAgreed, animated: true)
    consentSwitch.accessibilityValue = content.isAgreed ? "동의" : "미동의"
  }

  func render(_ state: MarketingConsentLoadState) {
    switch state {
    case .loading:
      scrollView.isHidden = true
      saveButton.isHidden = true
      stateStack.isHidden = true
      loadingIndicator.startAnimating()
    case .loaded:
      scrollView.isHidden = false
      saveButton.isHidden = false
      stateStack.isHidden = true
      loadingIndicator.stopAnimating()
    case let .unavailable(message), let .error(message):
      scrollView.isHidden = true
      saveButton.isHidden = true
      stateLabel.text = message
      stateStack.isHidden = false
      loadingIndicator.stopAnimating()
      UIAccessibility.post(notification: .screenChanged, argument: stateLabel)
    }
  }

  func setSaving(_ isSaving: Bool) {
    consentSwitch.isEnabled = isSaving == false
    documentButton.isEnabled = isSaving == false
    saveButton.configuration?.showsActivityIndicator = isSaving
    saveButton.configuration?.title = isSaving ? "저장 중" : "변경사항 저장"
    saveButton.accessibilityValue = isSaving ? "진행 중" : nil
  }

  private func separator() -> UIView {
    let view = UIView()
    view.backgroundColor = DSKitAsset.Color.neutral500.color
    view.snp.makeConstraints { $0.height.equalTo(1) }
    return view
  }

  private func updateAccessibilityLayout() {
    if traitCollection.preferredContentSizeCategory.isAccessibilityCategory {
      switchRow.axis = .vertical
      switchRow.alignment = .leading
      switchRow.spacing = 16
    } else {
      switchRow.axis = .horizontal
      switchRow.alignment = .center
      switchRow.spacing = 20
    }
  }
}
