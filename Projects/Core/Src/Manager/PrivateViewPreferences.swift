import UIKit
import LocalAuthentication

public extension Notification.Name {
  static let privateViewPreferenceDidChange = Notification.Name(
    "com.tht.falling.private-view.preference-did-change"
  )
}

public final class PrivateViewPreferences {
  public static let shared = PrivateViewPreferences()

  private enum Key {
    static let isEnabled = "privacy.private-view.enabled.v1"
    static let isReentryLockEnabled = "privacy.private-view.reentry-lock.enabled.v1"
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

  public var isReentryLockEnabled: Bool {
    isEnabled && defaults.bool(forKey: Key.isReentryLockEnabled)
  }

  public func setEnabled(_ isEnabled: Bool) {
    guard self.isEnabled != isEnabled else { return }
    defaults.set(isEnabled, forKey: Key.isEnabled)
    if !isEnabled {
      defaults.set(false, forKey: Key.isReentryLockEnabled)
    }
    notificationCenter.post(name: .privateViewPreferenceDidChange, object: nil)
  }

  @discardableResult
  public func setReentryLockEnabled(_ isEnabled: Bool) -> Bool {
    guard !isEnabled || self.isEnabled else { return false }
    guard self.isReentryLockEnabled != isEnabled else { return true }
    defaults.set(isEnabled, forKey: Key.isReentryLockEnabled)
    notificationCenter.post(name: .privateViewPreferenceDidChange, object: nil)
    return true
  }
}

@MainActor
public final class PrivateViewWindowProtector {
  private weak var window: UIWindow?
  private let preferences: PrivateViewPreferences
  private let notificationCenter: NotificationCenter
  private var observers: [NSObjectProtocol] = []
  private var isSceneInactive = false
  private var isAuthenticationRequired = false
  public var onUnlockRequest: (() -> Void)?

  private let shieldMessageLabel: UILabel = {
    let label = UILabel()
    label.text = "Private View로 화면을 보호하고 있어요."
    label.textColor = UIColor.white.withAlphaComponent(0.62)
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textAlignment = .center
    return label
  }()

  private lazy var unlockButton: UIButton = {
    var configuration = UIButton.Configuration.filled()
    configuration.title = "잠금 해제"
    configuration.image = UIImage(systemName: "lock.open.fill")
    configuration.imagePadding = 8
    configuration.baseForegroundColor = .black
    configuration.baseBackgroundColor = UIColor(
      red: 1,
      green: 0.80,
      blue: 0.13,
      alpha: 1
    )
    configuration.cornerStyle = .medium
    let button = UIButton(configuration: configuration)
    button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
    button.titleLabel?.adjustsFontForContentSizeCategory = true
    button.isHidden = true
    button.addAction(UIAction { [weak self] _ in
      self?.onUnlockRequest?()
    }, for: .touchUpInside)
    return button
  }()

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

    let stack = UIStackView(
      arrangedSubviews: [symbol, title, shieldMessageLabel, unlockButton]
    )
    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 14

    view.addSubview(stack)
    stack.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      symbol.widthAnchor.constraint(equalToConstant: 54),
      symbol.heightAnchor.constraint(equalToConstant: 54),
      unlockButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 50),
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

  public func setAuthenticationRequired(
    _ isRequired: Bool,
    message: String? = nil
  ) {
    isAuthenticationRequired = isRequired
    shieldMessageLabel.text = message ?? (
      isRequired
        ? "계속하려면 기기에서 인증해 주세요."
        : "Private View로 화면을 보호하고 있어요."
    )
    unlockButton.isHidden = !isRequired
    refresh()
  }

  public func refresh() {
    let requiresShield = preferences.isEnabled && (
      isSceneInactive
        || isAuthenticationRequired
        || window?.windowScene?.screen.isCaptured == true
    )
    setShieldVisible(requiresShield)
  }

  private func setShieldVisible(_ isVisible: Bool) {
    guard let window else { return }

    if isVisible {
      if shieldView.superview == nil {
        shieldView.frame = window.bounds
        shieldView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(shieldView)
      }
      window.bringSubviewToFront(shieldView)
    } else {
      shieldView.removeFromSuperview()
    }
  }
}

@MainActor
public final class PrivateViewReentryController {
  public static let graceInterval: TimeInterval = 15

  private let preferences: PrivateViewPreferences
  private let protector: PrivateViewWindowProtector
  private let notificationCenter: NotificationCenter
  private var preferenceObserver: NSObjectProtocol?
  private var backgroundDate: Date?
  private var isAuthenticationRequired: Bool
  private var isAuthenticating = false
  private var wasReentryEnabled: Bool

  public init(
    preferences: PrivateViewPreferences = .shared,
    protector: PrivateViewWindowProtector,
    notificationCenter: NotificationCenter = .default
  ) {
    self.preferences = preferences
    self.protector = protector
    self.notificationCenter = notificationCenter
    self.isAuthenticationRequired = preferences.isReentryLockEnabled
    self.wasReentryEnabled = preferences.isReentryLockEnabled

    protector.onUnlockRequest = { [weak self] in
      self?.authenticate()
    }
    protector.setAuthenticationRequired(isAuthenticationRequired)

    preferenceObserver = notificationCenter.addObserver(
      forName: .privateViewPreferenceDidChange,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      Task { @MainActor in
        self?.handlePreferenceChange()
      }
    }
  }

  deinit {
    if let preferenceObserver {
      notificationCenter.removeObserver(preferenceObserver)
    }
  }

  public func sceneDidEnterBackground(at date: Date = Date()) {
    backgroundDate = date
  }

  public func sceneDidBecomeActive(at date: Date = Date()) {
    guard preferences.isReentryLockEnabled else {
      clearRequirement()
      return
    }

    let exceededGrace = backgroundDate.map {
      date.timeIntervalSince($0) >= Self.graceInterval
    } ?? false

    guard isAuthenticationRequired || exceededGrace else {
      backgroundDate = nil
      return
    }

    requireAuthentication()
    authenticate()
  }

  private func handlePreferenceChange() {
    let isEnabled = preferences.isReentryLockEnabled
    defer { wasReentryEnabled = isEnabled }

    guard isEnabled else {
      clearRequirement()
      return
    }

    if !wasReentryEnabled {
      isAuthenticationRequired = false
      backgroundDate = nil
      protector.setAuthenticationRequired(false)
    }
  }

  private func requireAuthentication(message: String? = nil) {
    isAuthenticationRequired = true
    protector.setAuthenticationRequired(true, message: message)
  }

  private func clearRequirement() {
    isAuthenticationRequired = false
    isAuthenticating = false
    backgroundDate = nil
    protector.setAuthenticationRequired(false)
  }

  private func authenticate() {
    guard preferences.isReentryLockEnabled, !isAuthenticating else { return }

    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
      requireAuthentication(
        message: "이 기기에서 인증을 사용할 수 없어요. 기기 암호 설정을 확인해 주세요."
      )
      return
    }

    isAuthenticating = true
    context.evaluatePolicy(
      .deviceOwnerAuthentication,
      localizedReason: "Private View 잠금을 해제하고 Falling을 계속 사용합니다."
    ) { [weak self] success, _ in
      Task { @MainActor in
        guard let self else { return }
        self.isAuthenticating = false
        if success {
          self.clearRequirement()
        } else {
          self.requireAuthentication(
            message: "인증이 완료되지 않았어요. 잠금 해제를 다시 시도할 수 있어요."
          )
        }
      }
    }
  }
}
