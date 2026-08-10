import UIKit

public enum PrivateViewPhotoGuardStyle {
  case compact
  case full
}

public final class PrivateViewPhotoGuard {
  private weak var imageView: UIImageView?
  private let preferences: PrivateViewPreferences
  private let style: PrivateViewPhotoGuardStyle
  private var preferenceObserver: NSObjectProtocol?
  private var isRevealed = false

  private lazy var revealButton: UIButton = {
    let button = UIButton(type: .system)
    button.translatesAutoresizingMaskIntoConstraints = false
    button.backgroundColor = .black
    button.tintColor = UIColor(red: 1, green: 0.80, blue: 0.16, alpha: 1)
    button.accessibilityLabel = "가려진 프로필 사진"
    button.accessibilityHint = "두 번 탭하여 이 사진만 봅니다."
    button.addTarget(self, action: #selector(revealPhoto), for: .touchUpInside)

    var configuration = UIButton.Configuration.plain()
    configuration.image = UIImage(systemName: "lock.shield.fill")
    configuration.imagePlacement = .top
    configuration.imagePadding = 8
    configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
      pointSize: style == .compact ? 17 : 24,
      weight: .semibold
    )
    if style == .full {
      configuration.title = "사진 보기"
      configuration.baseForegroundColor = button.tintColor
    }
    button.configuration = configuration
    return button
  }()

  public init(
    imageView: UIImageView,
    style: PrivateViewPhotoGuardStyle,
    preferences: PrivateViewPreferences = .shared
  ) {
    self.imageView = imageView
    self.style = style
    self.preferences = preferences

    imageView.isUserInteractionEnabled = true
    imageView.addSubview(revealButton)
    NSLayoutConstraint.activate([
      revealButton.leadingAnchor.constraint(equalTo: imageView.leadingAnchor),
      revealButton.trailingAnchor.constraint(equalTo: imageView.trailingAnchor),
      revealButton.topAnchor.constraint(equalTo: imageView.topAnchor),
      revealButton.bottomAnchor.constraint(equalTo: imageView.bottomAnchor)
    ])

    preferenceObserver = NotificationCenter.default.addObserver(
      forName: .privateViewPreferenceDidChange,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.reset()
    }
    refreshVisibility()
  }

  deinit {
    if let preferenceObserver {
      NotificationCenter.default.removeObserver(preferenceObserver)
    }
  }

  public func reset() {
    isRevealed = false
    refreshVisibility()
  }

  public func reveal() {
    isRevealed = true
    refreshVisibility()
  }

  @objc private func revealPhoto() {
    reveal()
  }

  private func refreshVisibility() {
    revealButton.isHidden = !preferences.isEnabled || isRevealed
    revealButton.accessibilityElementsHidden = revealButton.isHidden
  }
}
