import Core
import DSKit
import LocalAuthentication
import SwiftUI
import UIKit

final class PrivateViewSettingsViewController: TFBaseViewController {
  private let hostingController = UIHostingController(
    rootView: PrivateViewSettingsContent()
  )

  override func viewDidLoad() {
    super.viewDidLoad()

    addChild(hostingController)
    view.addSubview(hostingController.view)
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.topAnchor.constraint(
        equalTo: view.safeAreaLayoutGuide.topAnchor,
        constant: 56
      ),
      hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
    hostingController.didMove(toParent: self)
  }

  override func navigationSetting() {
    super.navigationSetting()
    setBackButton()

    let titleLabel = UILabel()
    titleLabel.text = "Private View"
    titleLabel.textColor = DSKitAsset.Color.neutral50.color
    titleLabel.font = .thtH4Sb
    view.addSubview(titleLabel)
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
      titleLabel.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 16)
    ])
  }
}

public struct PrivateViewSettingsContent: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var isEnabled: Bool
  @State private var isReentryLockEnabled: Bool

  private let persistsChanges: Bool
  private let preferences: PrivateViewPreferences
  private let authenticationAvailable: Bool

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let elevatedSurface = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  public init(
    initialEnabled: Bool? = nil,
    initialReentryLockEnabled: Bool? = nil,
    authenticationAvailable: Bool? = nil,
    persistsChanges: Bool = true,
    preferences: PrivateViewPreferences = .shared
  ) {
    self.preferences = preferences
    self.persistsChanges = persistsChanges
    let resolvedEnabled = initialEnabled ?? preferences.isEnabled
    let resolvedReentry = initialReentryLockEnabled
      ?? preferences.isReentryLockEnabled
    _isEnabled = State(initialValue: resolvedEnabled)
    _isReentryLockEnabled = State(
      initialValue: resolvedEnabled && resolvedReentry
    )
    self.authenticationAvailable = authenticationAvailable
      ?? Self.canUseDeviceAuthentication()
  }

  public var body: some SwiftUI.View {
    ScrollViewReader { proxy in
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 18) {
          Text("")
            .frame(height: 0)
            .id("private-view-top")
          intro
          masterToggle
          reentryToggle
          protectionScope
          limitation
          storageBoundary
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 28)
      }
      .onAppear {
        DispatchQueue.main.async {
          proxy.scrollTo("private-view-top", anchor: .top)
        }
      }
    }
    .background(background.ignoresSafeArea())
    .preferredColorScheme(.dark)
  }

  private var intro: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 8) {
      Text("공공장소에서 화면 노출을 줄여요")
        .font(dynamicTypeSize.isAccessibilitySize ? .title2.bold() : .title.bold())
        .foregroundStyle(primaryText)
      Text("Falling의 모습은 그대로 유지하면서 앱 전환 화면과 화면 공유 중 민감한 내용을 가려요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var masterToggle: some SwiftUI.View {
    Toggle(isOn: Binding(
      get: { isEnabled },
      set: { newValue in
        isEnabled = newValue
        if !newValue {
          isReentryLockEnabled = false
        }
        if persistsChanges {
          preferences.setEnabled(newValue)
        }
      }
    )) {
      VStack(alignment: .leading, spacing: 5) {
        Text("Private View")
          .font(.headline)
          .foregroundStyle(primaryText)
        Text(isEnabled ? "이 기기에서 켜짐" : "기본값은 꺼짐")
          .font(.footnote)
          .foregroundStyle(secondaryText)
      }
    }
    .tint(accent)
    .padding(16)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityValue(isEnabled ? "켜짐" : "꺼짐")
  }

  private var reentryToggle: some SwiftUI.View {
    Toggle(isOn: Binding(
      get: { isReentryLockEnabled },
      set: { newValue in
        guard isEnabled, authenticationAvailable else { return }
        isReentryLockEnabled = newValue
        if persistsChanges {
          _ = preferences.setReentryLockEnabled(newValue)
        }
      }
    )) {
      VStack(alignment: .leading, spacing: 5) {
        Text("앱 재진입 잠금")
          .font(.headline)
          .foregroundStyle(primaryText)
        Text(reentryDescription)
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .tint(accent)
    .disabled(!isEnabled || !authenticationAvailable)
    .opacity(!isEnabled || !authenticationAvailable ? 0.58 : 1)
    .padding(16)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityValue(isReentryLockEnabled ? "켜짐" : "꺼짐")
  }

  private var reentryDescription: String {
    if !authenticationAvailable {
      return "기기 암호 또는 생체인증을 먼저 설정해 주세요."
    }
    if !isEnabled {
      return "Private View를 켜면 선택할 수 있어요."
    }
    return "15초 이상 자리를 비우거나 앱이 다시 시작되면 기기 인증을 요청해요."
  }

  private var protectionScope: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 0) {
      sectionTitle("보호 범위")
      scopeRow(
        symbol: "rectangle.on.rectangle.slash",
        title: "앱 전환 화면",
        detail: "다른 앱으로 이동할 때 Falling의 중립 화면으로 가려요.",
        protected: isEnabled
      )
      Divider().overlay(elevatedSurface)
      scopeRow(
        symbol: "rectangle.inset.filled.and.person.filled",
        title: "화면 녹화 및 미러링",
        detail: "iOS가 캡처 중임을 알리는 동안 앱 내용을 가려요.",
        protected: isEnabled
      )
      Divider().overlay(elevatedSurface)
      scopeRow(
        symbol: "photo.on.rectangle.angled",
        title: "상대 프로필 사진",
        detail: "지원 화면에서 직접 보기 전까지 사진을 가려요.",
        protected: isEnabled
      )
      Divider().overlay(elevatedSurface)
      scopeRow(
        symbol: "bell.slash.fill",
        title: "알림 미리보기",
        detail: "지원되는 앱 알림의 제목과 내용을 일반 문구로 바꿔요.",
        protected: isEnabled
      )
    }
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private func scopeRow(
    symbol: String,
    title: String,
    detail: String,
    protected: Bool
  ) -> some SwiftUI.View {
    HStack(alignment: .top, spacing: 13) {
      Image(systemName: symbol)
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 28, height: 28)

      VStack(alignment: .leading, spacing: 4) {
        Text(title)
          .font(.body.weight(.semibold))
          .foregroundStyle(primaryText)
        Text(detail)
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }

      Spacer(minLength: 8)

      Text(protected ? "보호" : "꺼짐")
        .font(.caption.bold())
        .foregroundStyle(protected ? background : secondaryText)
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(protected ? accent : elevatedSurface)
        .clipShape(Capsule())
    }
    .padding(16)
    .accessibilityElement(children: .combine)
  }

  private var limitation: some SwiftUI.View {
    HStack(alignment: .top, spacing: 12) {
      Image(systemName: "info.circle.fill")
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 24, height: 24)
      VStack(alignment: .leading, spacing: 5) {
        Text("스크린샷은 차단할 수 없어요")
          .font(.body.weight(.semibold))
          .foregroundStyle(primaryText)
        Text("iOS 정책상 일반 스크린샷 촬영 자체는 앱이 막을 수 없어요. 공유 전 사진 앱에서 내용을 확인해 주세요.")
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .padding(16)
    .background(accent.opacity(0.10))
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .accessibilityElement(children: .combine)
  }

  private var storageBoundary: some SwiftUI.View {
    Label {
      Text("이 기기에 보호와 재진입 잠금의 켜짐/꺼짐 값만 저장해요. 프로필, 사진, 생체정보, 기기 암호는 저장하거나 서버로 보내지 않아요.")
        .fixedSize(horizontal: false, vertical: true)
    } icon: {
      Image(systemName: "lock.shield")
    }
    .font(.footnote)
    .foregroundStyle(secondaryText)
    .padding(.horizontal, 4)
    .accessibilityElement(children: .combine)
  }

  private func sectionTitle(_ title: String) -> some SwiftUI.View {
    Text(title)
      .font(.caption.weight(.semibold))
      .foregroundStyle(secondaryText)
      .textCase(.uppercase)
      .padding(.horizontal, 16)
      .padding(.top, 14)
      .padding(.bottom, 8)
  }

  private static func canUseDeviceAuthentication() -> Bool {
    let context = LAContext()
    var error: NSError?
    return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
  }
}
