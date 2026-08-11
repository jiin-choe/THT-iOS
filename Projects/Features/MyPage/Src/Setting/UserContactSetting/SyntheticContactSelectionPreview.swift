import Core
import DSKit
import SwiftUI
import UIKit

private struct SyntheticContact: Identifiable {
  let id: Int
  let name: String
  let maskedPhone: String
}

final class SyntheticContactSelectionPreviewViewController: SettingBaseViewController {
  private lazy var hostingController = UIHostingController(
    rootView: SyntheticContactSelectionPreview()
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
    title = "연락처 제외"
  }
}

private struct SyntheticContactSelectionPreview: SwiftUI.View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var selectedIDs: Set<Int> = [1, 3]
  @State private var showsConfirmation = false

  private let contacts = [
    SyntheticContact(id: 1, name: "테스트 지인 A", maskedPhone: "010 •••• 0001"),
    SyntheticContact(id: 2, name: "테스트 지인 B", maskedPhone: "010 •••• 0002"),
    SyntheticContact(id: 3, name: "테스트 지인 C", maskedPhone: "010 •••• 0003")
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
          header
          contactList
          privacyBoundary
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 20)
      }

      primaryButton
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 12)
        .background(background)
    }
    .background(background.ignoresSafeArea())
    .preferredColorScheme(.dark)
    .confirmationDialog(
      "선택한 \(selectedIDs.count)명을 제외할까요?",
      isPresented: $showsConfirmation,
      titleVisibility: .visible
    ) {
      Button("합성 데이터로 확인") { }
      Button("취소", role: .cancel) { }
    } message: {
      Text("프리뷰 전용 확인이며 실제 연락처나 서버 데이터는 변경되지 않아요.")
    }
  }

  private var header: some SwiftUI.View {
    VStack(alignment: .leading, spacing: 10) {
      Text(dynamicTypeSize.isAccessibilitySize ? "합성 프리뷰" : "합성 데이터 프리뷰")
        .font(
          dynamicTypeSize.isAccessibilitySize
            ? .caption.weight(.semibold)
            : .subheadline.weight(.semibold)
        )
        .foregroundStyle(accent)

      Text("마주치고 싶지 않은 지인을 선택하세요")
        .font(dynamicTypeSize.isAccessibilitySize ? .headline.bold() : .title.bold())
        .foregroundStyle(primaryText)
        .fixedSize(horizontal: false, vertical: true)

      Text("선택한 연락처만 비교 대상으로 보내는 방식을 검토 중이에요.")
        .font(.body)
        .foregroundStyle(secondaryText)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var contactList: some SwiftUI.View {
    VStack(spacing: 0) {
      ForEach(Array(contacts.enumerated()), id: \.element.id) { index, contact in
        Button {
          toggle(contact.id)
        } label: {
          HStack(spacing: 14) {
            Image(systemName: "person.crop.circle.fill")
              .font(.title2)
              .foregroundStyle(secondaryText)
              .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 3) {
              Text(contact.name)
                .font(.body.weight(.semibold))
                .foregroundStyle(primaryText)
              Text(contact.maskedPhone)
                .font(.subheadline)
                .foregroundStyle(secondaryText)
                .privacySensitive()
            }

            Spacer(minLength: 8)

            Image(systemName: selectedIDs.contains(contact.id) ? "checkmark.circle.fill" : "circle")
              .font(.title2)
              .foregroundStyle(selectedIDs.contains(contact.id) ? accent : secondaryText)
          }
          .frame(minHeight: 68)
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(contact.name), \(selectedIDs.contains(contact.id) ? "선택됨" : "선택 안 됨")")

        if index < contacts.count - 1 {
          Divider()
            .overlay(border)
            .padding(.leading, 50)
        }
      }
    }
    .padding(.horizontal, 16)
    .background(surface)
    .clipShape(RoundedRectangle(cornerRadius: 8))
  }

  private var privacyBoundary: some SwiftUI.View {
    HStack(alignment: .top, spacing: 12) {
      Image(systemName: "lock.shield.fill")
        .font(.headline)
        .foregroundStyle(accent)
        .frame(width: 24, height: 24)

      VStack(alignment: .leading, spacing: 5) {
        Text("프리뷰 안전 경계")
          .font(.body.weight(.semibold))
          .foregroundStyle(primaryText)
        Text("테스트 연락처만 사용하며 기기 주소록을 읽거나 서버로 보내지 않아요.")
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
  }

  private var primaryButton: some SwiftUI.View {
    Button {
      showsConfirmation = true
    } label: {
      Text(primaryButtonTitle)
        .font(dynamicTypeSize.isAccessibilitySize ? .body.bold() : .headline)
        .frame(maxWidth: .infinity, minHeight: 52)
        .foregroundStyle(background)
        .background(selectedIDs.isEmpty ? secondaryText : accent)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
    .disabled(selectedIDs.isEmpty)
  }

  private func toggle(_ id: Int) {
    if selectedIDs.contains(id) {
      selectedIDs.remove(id)
    } else {
      selectedIDs.insert(id)
    }
  }

  private var primaryButtonTitle: String {
    guard selectedIDs.isEmpty == false else { return "지인을 선택하세요" }
    return dynamicTypeSize.isAccessibilitySize
      ? "\(selectedIDs.count)명 제외"
      : "\(selectedIDs.count)명 제외 미리보기"
  }
}
