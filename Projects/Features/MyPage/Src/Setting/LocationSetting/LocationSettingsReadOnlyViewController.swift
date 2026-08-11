import Core
import DSKit
import SwiftUI
import UIKit

final class LocationSettingsReadOnlyViewController: SettingBaseViewController {
  private let presentation: LocationSettingsPresentation
  private lazy var hostingController = UIHostingController(
    rootView: LocationSettingsReadOnlyView(presentation: presentation)
  )

  init(presentation: LocationSettingsPresentation) {
    self.presentation = presentation
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    addChild(hostingController)
    view.addSubview(hostingController.view)
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
    hostingController.didMove(toParent: self)
  }

  override func navigationSetting() {
    super.navigationSetting()
    title = "지역 설정"
  }
}

private struct LocationSettingsReadOnlyView: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  let presentation: LocationSettingsPresentation

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  var body: some SwiftUI.View {
    ScrollView(showsIndicators: false) {
      VStack(alignment: .leading, spacing: 20) {
        VStack(alignment: .leading, spacing: 8) {
          Text("현재 추천 지역")
            .font(dynamicTypeSize.isAccessibilitySize ? .title3.bold() : .title.bold())
            .foregroundStyle(primaryText)
          Text(presentation.purposeText)
            .font(.body)
            .foregroundStyle(secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }

        HStack(spacing: 14) {
          Image(systemName: "mappin.and.ellipse")
            .font(.title3.weight(.semibold))
            .foregroundStyle(accent)
            .frame(width: 44, height: 44)
            .background(accent.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 8))

          VStack(alignment: .leading, spacing: 5) {
            Text(presentation.displayedRegion)
              .font(.body.weight(.semibold))
              .foregroundStyle(primaryText)
              .fixedSize(horizontal: false, vertical: true)
              .privacySensitive()
            Text("지역 단위 · 읽기 전용")
              .font(.caption.weight(.semibold))
              .foregroundStyle(secondaryText)
          }
          Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)

        HStack(alignment: .top, spacing: 12) {
          Image(systemName: "location.slash.fill")
            .font(.headline)
            .foregroundStyle(accent)
            .frame(width: 24, height: 24)
          VStack(alignment: .leading, spacing: 5) {
            Text("정밀 위치를 사용하지 않아요")
              .font(.body.weight(.semibold))
              .foregroundStyle(primaryText)
            Text(presentation.boundaryText)
              .font(.footnote)
              .foregroundStyle(secondaryText)
              .fixedSize(horizontal: false, vertical: true)
          }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)

        Text("지역 변경 준비 중")
          .font(.headline)
          .frame(maxWidth: .infinity, minHeight: 52)
          .foregroundStyle(secondaryText)
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))
          .accessibilityLabel("지역 변경은 현재 사용할 수 없음")
      }
      .padding(.horizontal, 20)
      .padding(.top, 24)
      .padding(.bottom, 32)
    }
    .background(background.ignoresSafeArea())
    .preferredColorScheme(.dark)
  }
}

public enum LocationSettingsPreviewFactory {
  public static func make(step: String) -> UIViewController {
    if step == "selection" {
      return SyntheticRegionSelectionPreviewViewController()
    }

    let address = step == "missing" ? nil : "서울특별시 마포구 합정동 000"
    return LocationSettingsReadOnlyViewController(
      presentation: LocationSettingsSafetyPolicy.make(address: address)
    )
  }
}

private final class SyntheticRegionSelectionPreviewViewController: SettingBaseViewController {
  private lazy var hostingController = UIHostingController(
    rootView: SyntheticRegionSelectionPreview()
  )

  override func viewDidLoad() {
    super.viewDidLoad()
    addChild(hostingController)
    view.addSubview(hostingController.view)
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
    hostingController.didMove(toParent: self)
  }

  override func navigationSetting() {
    super.navigationSetting()
    title = "지역 선택"
  }
}

private struct SyntheticRegionSelectionPreview: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var selectedRegion = "서울특별시 마포구"
  @State private var isConfirmationPresented = false

  private let regions = [
    "서울특별시 마포구",
    "서울특별시 성동구",
    "부산광역시 수영구"
  ]

  private let accent = Color(asset: DSKitAsset.Color.primary500)
  private let background = Color(asset: DSKitAsset.Color.neutral700)
  private let surface = Color(asset: DSKitAsset.Color.neutral600)
  private let border = Color(asset: DSKitAsset.Color.neutral500)
  private let primaryText = Color(asset: DSKitAsset.Color.neutral50)
  private let secondaryText = Color(asset: DSKitAsset.Color.neutral300)

  var body: some SwiftUI.View {
    VStack(spacing: 0) {
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 20) {
          VStack(alignment: .leading, spacing: 10) {
            Text(dynamicTypeSize.isAccessibilitySize ? "합성 프리뷰" : "합성 지역 프리뷰")
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(accent)
            Text("활동할 지역을 선택하세요")
              .font(dynamicTypeSize.isAccessibilitySize ? .headline.bold() : .title.bold())
              .foregroundStyle(primaryText)
              .fixedSize(horizontal: false, vertical: true)
            Text("지역 단위 선택만 검토하며 현재 위치나 정밀 좌표는 사용하지 않아요.")
              .font(.body)
              .foregroundStyle(secondaryText)
              .fixedSize(horizontal: false, vertical: true)
          }

          VStack(spacing: 0) {
            ForEach(Array(regions.enumerated()), id: \.element) { index, region in
              Button {
                selectedRegion = region
              } label: {
                HStack(spacing: 14) {
                  Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundStyle(secondaryText)
                    .frame(width: 36, height: 36)
                  Text(region)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(primaryText)
                    .fixedSize(horizontal: false, vertical: true)
                  Spacer(minLength: 8)
                  Image(systemName: selectedRegion == region ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(selectedRegion == region ? accent : secondaryText)
                }
                .frame(minHeight: 68)
                .contentShape(Rectangle())
              }
              .buttonStyle(.plain)

              if index < regions.count - 1 {
                Divider()
                  .overlay(border)
                  .padding(.leading, 50)
              }
            }
          }
          .padding(.horizontal, 16)
          .background(surface)
          .clipShape(RoundedRectangle(cornerRadius: 8))

          Label(
            "프리뷰 선택은 기기에 저장되거나 서버로 전송되지 않아요.",
            systemImage: "lock.shield.fill"
          )
          .font(.footnote)
          .foregroundStyle(secondaryText)
          .fixedSize(horizontal: false, vertical: true)
          .padding(16)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(accent.opacity(0.10))
          .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 20)
      }

      Button {
        isConfirmationPresented = true
      } label: {
        Text(dynamicTypeSize.isAccessibilitySize ? "지역 선택" : "이 지역 선택 미리보기")
          .font(dynamicTypeSize.isAccessibilitySize ? .body.bold() : .headline)
          .frame(maxWidth: .infinity, minHeight: 52)
          .foregroundStyle(background)
          .background(accent)
          .clipShape(RoundedRectangle(cornerRadius: 8))
      }
      .buttonStyle(.plain)
      .padding(.horizontal, 20)
      .padding(.vertical, 12)
      .accessibilityHint("선택 결과만 확인하며 저장하거나 전송하지 않음")
    }
    .background(background.ignoresSafeArea())
    .preferredColorScheme(.dark)
    .alert("선택 미리보기", isPresented: $isConfirmationPresented) {
      Button("확인", role: .cancel) {}
    } message: {
      Text("\(selectedRegion)을 선택한 화면이에요. 이 결과는 저장되거나 서버로 전송되지 않아요.")
    }
  }
}
