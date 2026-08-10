import UIKit

public extension Notification.Name {
  static let privateViewPreferenceDidChange = Notification.Name(
    "com.tht.falling.private-view.preference-did-change"
  )
}

public final class PrivateViewPreferences {
  public static let shared = PrivateViewPreferences()

  private enum Key {
    static let isEnabled = "privacy.private-view.enabled.v1"
  }

  private let defaults: UserDefaults
  private let notificationCenter: NotificationCenter

  public init(
    defaults: UserDefaults = .standard,
    notificationCenter: NotificationCenter = .default
  ) {
    self.defaults = defaults
    self.notificationCenter = notificationCenter
  }

  public var isEnabled: Bool {
    defaults.bool(forKey: Key.isEnabled)
  }

  public func setEnabled(_ isEnabled: Bool) {
    guard self.isEnabled != isEnabled else { return }
    defaults.set(isEnabled, forKey: Key.isEnabled)
    notificationCenter.post(name: .privateViewPreferenceDidChange, object: nil)
  }
}

@MainActor
public final class PrivateViewWindowProtector {
  private weak var window: UIWindow?
  private let preferences: PrivateViewPreferences
  private let notificationCenter: NotificationCenter
  private var observers: [NSObjectProtocol] = []
  private var isSceneInactive = false

  private lazy var shieldView: UIView = {
    let view = UIView()
    view.backgroundColor = UIColor(red: 0.075, green: 0.075, blue: 0.075, alpha: 1)
    view.accessibilityViewIsModal = true

    let symbol = UIImageView(image: UIImage(systemName: "lock.shield.fill"))
    symbol.tintColor = UIColor(red: 1, green: 0.80, blue: 0.13, alpha: 1)
    symbol.contentMode = .scaleAspectFit

    let title = UILabel()
    title.text = "Falling"
    title.textColor = .white
    title.font = .systemFont(ofSize: 28, weight: .bold)
    title.textAlignment = .center

    let message = UILabel()
    message.text = "Private View로 화면을 보호하고 있어요."
    message.textColor = UIColor.white.withAlphaComponent(0.62)
    message.font = .preferredFont(forTextStyle: .body)
    message.adjustsFontForContentSizeCategory = true
    message.numberOfLines = 0
    message.textAlignment = .center

    let stack = UIStackView(arrangedSubviews: [symbol, title, message])
    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 14

    view.addSubview(stack)
    stack.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      symbol.widthAnchor.constraint(equalToConstant: 54),
      symbol.heightAnchor.constraint(equalToConstant: 54),
      stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 28),
      stack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -28),
      stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
    ])

    return view
  }()

  public init(
    preferences: PrivateViewPreferences = .shared,
    notificationCenter: NotificationCenter = .default
  ) {
    self.preferences = preferences
    self.notificationCenter = notificationCenter
  }

  deinit {
    observers.forEach(notificationCenter.removeObserver)
  }

  public func connect(to window: UIWindow) {
    self.window = window

    observers.append(
      notificationCenter.addObserver(
        forName: .privateViewPreferenceDidChange,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        Task { @MainActor in
          self?.refresh()
        }
      }
    )

    observers.append(
      notificationCenter.addObserver(
        forName: UIScreen.capturedDidChangeNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        Task { @MainActor in
          self?.refresh()
        }
      }
    )

    refresh()
  }

  public func sceneWillResignActive() {
    isSceneInactive = true
    refresh()
  }

  public func sceneDidBecomeActive() {
    isSceneInactive = false
    refresh()
  }

  public func refresh() {
    let requiresShield = preferences.isEnabled && (
      isSceneInactive || window?.windowScene?.screen.isCaptured == true
    )
    setShieldVisible(requiresShield)
  }

  private func setShieldVisible(_ isVisible: Bool) {
    guard let window else { return }

    if isVisible {
      guard shieldView.superview == nil else { return }
      shieldView.frame = window.bounds
      shieldView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      window.addSubview(shieldView)
      window.bringSubviewToFront(shieldView)
    } else {
      shieldView.removeFromSuperview()
    }
  }
}
