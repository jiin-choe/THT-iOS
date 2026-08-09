//
//  ExtraBatchPaywallView.swift
//  Falling
//
//  Created by Codex on 2026/08/01.
//

import SwiftUI

import Core
import DSKit

struct ExtraBatchPaywallView: SwiftUI.View {
  let product: PurchaseProduct
  let onPurchase: () -> Void
  let onRestore: () -> Void
  let onContinue: () -> Void
  let onClose: () -> Void

  var body: some SwiftUI.View {
    VStack(spacing: 0) {
      capsuleView()

      DSKitAsset.Image.Icons.allMet.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(height: 136)
        .padding(.top, 30)
        .padding(.bottom, 28)

      Text(product.displayName)
        .font(weight: 600, size: 20, lineSpacingPercent: 130)
        .foregroundStyle(Color.neutral50)
        .multilineTextAlignment(.center)
        .padding(.bottom, 8)

      Text(product.description)
        .font(weight: 400, size: 14, lineSpacingPercent: 145)
        .foregroundStyle(Color.neutral300)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 12)
        .padding(.bottom, 18)

      Text(product.priceText)
        .font(weight: 600, size: 14, lineSpacingPercent: 140)
        .foregroundStyle(Color.primary500)
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(Color.neutral600)
        .clipShape(Capsule())
        .padding(.bottom, 12)

      Text("결제는 아직 준비 중이라, 지금은 무료로 계속 확인할 수 있어요.")
        .font(weight: 400, size: 13, lineSpacingPercent: 145)
        .foregroundStyle(Color.neutral300)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 10)
        .padding(.bottom, 18)

      Button(action: onContinue) {
        Text("결제 없이 계속 확인하기")
          .font(weight: 700, size: 16, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral600)
          .frame(maxWidth: .infinity)
          .frame(height: 52)
          .background(Color.primary500)
          .clipShape(RoundedRectangle(cornerRadius: 16))
      }
      .buttonStyle(.plain)
      .accessibilityHint("결제 없이 새 무디 확인을 계속합니다.")
      .padding(.bottom, 10)

      Button(action: onPurchase) {
        Text("결제 준비 상태 확인")
          .font(weight: 600, size: 15, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral50)
          .frame(maxWidth: .infinity)
          .frame(height: 48)
          .background(Color.neutral600)
          .clipShape(RoundedRectangle(cornerRadius: 16))
      }
      .buttonStyle(.plain)
      .accessibilityHint("실제 결제는 아직 시작되지 않고 준비 상태만 확인합니다.")
      .padding(.bottom, 8)

      Button(action: onRestore) {
        Text("구매 복원")
          .font(weight: 600, size: 14, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral300)
          .frame(maxWidth: .infinity)
          .frame(height: 38)
      }
      .buttonStyle(.plain)

      Button(action: onClose) {
        Text("나중에")
          .font(weight: 600, size: 15, lineSpacingPercent: 140)
          .foregroundStyle(Color.neutral300)
          .frame(maxWidth: .infinity)
          .frame(height: 44)
      }
      .buttonStyle(.plain)
    }
    .padding(.horizontal, 22)
    .padding(.top, 14)
    .padding(.bottom, 32)
    .background(Color.neutral700)
  }

  private func capsuleView() -> some SwiftUI.View {
    Capsule()
      .fill(Color.neutral500)
      .frame(width: 42, height: 4)
      .accessibilityHidden(true)
  }
}
