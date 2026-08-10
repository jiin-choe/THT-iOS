import Core
import DSKit
import UIKit

final class PrivateViewPhotoGuardPreviewViewController: UIViewController {
  private let previewPreferences: PrivateViewPreferences
  private var photoGuards: [PrivateViewPhotoGuard] = []

  private let scrollView = UIScrollView()
  private let stackView = UIStackView()
  private let fullImageView = UIImageView()
  private let avatarImageView = UIImageView()
  private let privateViewSwitch = UISwitch()

  init() {
    let suiteName = "falling.private-view-photo-preview"
    let defaults = UserDefaults(suiteName: suiteName) ?? .standard
    defaults.removePersistentDomain(forName: suiteName)
    previewPreferences = PrivateViewPreferences(defaults: defaults)
    previewPreferences.setEnabled(true)
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    configureViews()
    configureLayout()
    configurePhotoGuards()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    DispatchQueue.main.async { [weak self] in
      self?.scrollView.setContentOffset(.zero, animated: false)
    }
  }

  private func configureViews() {
    view.backgroundColor = DSKitAsset.Color.neutral700.color

    scrollView.translatesAutoresizingMaskIntoConstraints = false
    stackView.translatesAutoresizingMaskIntoConstraints = false
    stackView.axis = .vertical
    stackView.spacing = 20

    let titleLabel = makeLabel(
      text: "사진 보호",
      font: .preferredFont(forTextStyle: .largeTitle),
      color: DSKitAsset.Color.neutral50.color
    )
    titleLabel.font = .systemFont(ofSize: titleLabel.font.pointSize, weight: .bold)
    let subtitleLabel = makeLabel(
      text: "타인의 사진은 직접 보기 전까지 가려요.",
      font: .preferredFont(forTextStyle: .body),
      color: DSKitAsset.Color.neutral300.color
    )

    let settingRow = UIStackView()
    settingRow.axis = .horizontal
    settingRow.alignment = .center
    settingRow.spacing = 12
    settingRow.addArrangedSubview(makeLabel(
      text: "Private View",
      font: .preferredFont(forTextStyle: .headline),
      color: DSKitAsset.Color.neutral50.color
    ))
    settingRow.addArrangedSubview(UIView())
    privateViewSwitch.isOn = true
    privateViewSwitch.onTintColor = DSKitAsset.Color.primary500.color
    privateViewSwitch.accessibilityLabel = "Private View 사진 보호"
    privateViewSwitch.addTarget(self, action: #selector(togglePrivateView), for: .valueChanged)
    settingRow.addArrangedSubview(privateViewSwitch)

    fullImageView.image = makeSyntheticArtwork(size: CGSize(width: 700, height: 620))
    fullImageView.contentMode = .scaleAspectFill
    fullImageView.clipsToBounds = true
    fullImageView.layer.cornerRadius = 8
    fullImageView.accessibilityLabel = "합성 추천 프로필 그림"

    let listRow = UIStackView()
    let usesVerticalListLayout = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
    listRow.axis = usesVerticalListLayout ? .vertical : .horizontal
    listRow.alignment = usesVerticalListLayout ? .leading : .center
    listRow.spacing = 14
    listRow.isLayoutMarginsRelativeArrangement = true
    listRow.layoutMargins = UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14)
    listRow.backgroundColor = DSKitAsset.Color.neutral600.color
    listRow.layer.cornerRadius = 8

    avatarImageView.image = makeSyntheticArtwork(size: CGSize(width: 180, height: 180))
    avatarImageView.contentMode = .scaleAspectFill
    avatarImageView.clipsToBounds = true
    avatarImageView.layer.cornerRadius = 8
    avatarImageView.accessibilityLabel = "합성 채팅 상대 그림"

    let listText = UIStackView()
    listText.axis = .vertical
    listText.spacing = 4
    listText.addArrangedSubview(makeLabel(
      text: "미리보기 상대 A",
      font: .preferredFont(forTextStyle: .headline),
      color: DSKitAsset.Color.neutral50.color
    ))
    listText.addArrangedSubview(makeLabel(
      text: "대화 내용은 그대로 확인할 수 있어요.",
      font: .preferredFont(forTextStyle: .subheadline),
      color: DSKitAsset.Color.neutral300.color
    ))
    listRow.addArrangedSubview(avatarImageView)
    listRow.addArrangedSubview(listText)

    let resetButton = UIButton(type: .system)
    var configuration = UIButton.Configuration.filled()
    configuration.title = "사진 다시 가리기"
    configuration.image = UIImage(systemName: "lock.rotation")
    configuration.imagePadding = 8
    configuration.cornerStyle = .fixed
    configuration.background.cornerRadius = 8
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    resetButton.configuration = configuration
    resetButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
    resetButton.addTarget(self, action: #selector(resetGuards), for: .touchUpInside)

    let noticeLabel = makeLabel(
      text: "공개 상태는 이 실행 중인 화면에만 남고, 셀 재사용과 설정 변경 시 초기화돼요.",
      font: .preferredFont(forTextStyle: .footnote),
      color: DSKitAsset.Color.neutral300.color
    )

    [titleLabel, subtitleLabel, settingRow, fullImageView, listRow, resetButton, noticeLabel]
      .forEach(stackView.addArrangedSubview)

    fullImageView.heightAnchor.constraint(equalTo: fullImageView.widthAnchor, multiplier: 0.88).isActive = true
    avatarImageView.widthAnchor.constraint(equalToConstant: 58).isActive = true
    avatarImageView.heightAnchor.constraint(equalTo: avatarImageView.widthAnchor).isActive = true
    resetButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
  }

  private func configureLayout() {
    view.addSubview(scrollView)
    scrollView.addSubview(stackView)
    NSLayoutConstraint.activate([
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      stackView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
      stackView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
      stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
      stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
      stackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40)
    ])
  }

  private func configurePhotoGuards() {
    photoGuards = [
      PrivateViewPhotoGuard(
        imageView: fullImageView,
        style: .full,
        preferences: previewPreferences
      ),
      PrivateViewPhotoGuard(
        imageView: avatarImageView,
        style: .compact,
        preferences: previewPreferences
      )
    ]

    if UserDefaults.standard.string(forKey: "privatePhotoGuardStep") == "revealed" {
      photoGuards.forEach { $0.reveal() }
    }
  }

  private func makeLabel(text: String, font: UIFont, color: UIColor) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = font
    label.textColor = color
    label.numberOfLines = 0
    label.adjustsFontForContentSizeCategory = true
    return label
  }

  private func makeSyntheticArtwork(size: CGSize) -> UIImage {
    UIGraphicsImageRenderer(size: size).image { context in
      DSKitAsset.Color.neutral500.color.setFill()
      context.cgContext.fill(CGRect(origin: .zero, size: size))

      DSKitAsset.Color.primary500.color.setFill()
      let diameter = min(size.width, size.height) * 0.42
      context.cgContext.fillEllipse(in: CGRect(
        x: (size.width - diameter) / 2,
        y: size.height * 0.18,
        width: diameter,
        height: diameter
      ))

      DSKitAsset.Color.neutral700.color.setFill()
      context.cgContext.fillEllipse(in: CGRect(
        x: size.width * 0.18,
        y: size.height * 0.57,
        width: size.width * 0.64,
        height: size.height * 0.42
      ))
    }
  }

  @objc private func togglePrivateView() {
    previewPreferences.setEnabled(privateViewSwitch.isOn)
  }

  @objc private func resetGuards() {
    photoGuards.forEach { $0.reset() }
  }
}
