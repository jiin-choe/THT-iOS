//
//  SafetyCenterView.swift
//  MyPage
//
//  Created by Codex on 2026/08/01.
//

import UIKit

import DSKit

final class SafetyCenterView: TFBaseView {
  let headerView = HeaderView().then {
    $0.title = "안전센터"
  }

  private let scrollView = UIScrollView().then {
    $0.showsVerticalScrollIndicator = false
  }

  private let contentStackView = UIStackView().then {
    $0.axis = .vertical
    $0.spacing = 12
  }

  private let titleLabel = UILabel().then {
    $0.text = "불편한 순간을 빠르게 멈출 수 있어요"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .thtH2B
    $0.numberOfLines = 2
  }

  private let descriptionLabel = UILabel().then {
    $0.text = "Falling은 신고, 차단, 연락처 차단, 계정 삭제 같은 안전 행동을 결제나 매칭 상태와 관계없이 사용할 수 있게 유지합니다."
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = .thtP2R
    $0.numberOfLines = 0
  }

  private let reportCard = SafetyGuideCard(
    title: "신고·차단",
    description: "프로필이나 채팅에서 불편함을 느끼면 바로 신고하거나 차단하세요. 차단한 상대는 다시 추천되지 않도록 처리됩니다.",
    action: "프로필 더보기 또는 채팅 신고 메뉴에서 진행"
  )

  private let reviewCard = SafetyGuideCard(
    title: "신고 후 처리",
    description: "신고가 접수되면 운영 검토 대상에 올라가며, 위험도가 높은 항목부터 확인합니다. 같은 상황이 반복되면 추가 신고를 남겨주세요.",
    action: "불편한 대화방은 나가기 전 신고·차단 먼저 진행"
  )

  private let contactCard = SafetyGuideCard(
    title: "연락처 차단",
    description: "지인에게 노출되고 싶지 않다면 저장된 연락처 차단을 켜두세요. 연락처는 추천 제외 목적으로만 사용됩니다.",
    action: "설정 관리 > 저장된 연락처 차단하기"
  )

  private let privacyCard = SafetyGuideCard(
    title: "개인정보 보호",
    description: "실명, 학교, 직장, 계좌, 외부 메신저 정보는 충분히 신뢰가 생긴 뒤 공유하세요. 금전 요구나 외부 링크 이동 요청은 응하지 않는 것이 좋아요.",
    action: "의심스러운 요청은 대화방에서 신고"
  )

  private let youthSafetyCard = SafetyGuideCard(
    title: "아동·청소년 안전",
    description: "Falling은 미성년자와 관련된 성적·착취적 표현, 사진, 대화, 외부 연락 유도를 허용하지 않습니다. 의심되는 계정이나 대화는 즉시 신고해주세요.",
    action: "긴급하거나 위험한 상황은 현장 안전을 먼저 확보"
  )

  private let meetCard = SafetyGuideCard(
    title: "만남 전 체크",
    description: "첫 만남은 공개된 장소에서 하고, 일정과 장소를 신뢰할 수 있는 사람에게 공유해두세요. 앱 밖에서 불안한 상황이 생기면 현장 안전을 먼저 확보하세요.",
    action: "만남 전까지 앱 안 대화 기록 유지"
  )

  private let supportCard = SafetyGuideCard(
    title: "도움 요청",
    description: "계정, 신고, 결제, 오류 관련 도움이 필요하면 문의를 남겨주세요. 등록한 이메일로 답변드릴게요.",
    action: "설정 관리 > 문의 및 피드백 보내기"
  )

  let contactBlockButton = SafetyActionButton(title: "연락처 차단 설정")
  let supportButton = SafetyActionButton(title: "문의하기")

  override func makeUI() {
    backgroundColor = DSKitAsset.Color.neutral700.color
    addSubviews(headerView, scrollView)
    scrollView.addSubview(contentStackView)

    contentStackView.addArrangedSubviews([
      titleLabel,
      descriptionLabel,
      reportCard,
      reviewCard,
      contactCard,
      privacyCard,
      youthSafetyCard,
      meetCard,
      supportCard,
      contactBlockButton,
      supportButton
    ])
    contentStackView.setCustomSpacing(24, after: descriptionLabel)
    contentStackView.setCustomSpacing(16, after: supportCard)

    headerView.snp.makeConstraints {
      $0.top.equalTo(safeAreaLayoutGuide)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(56.adjustedH)
    }

    scrollView.snp.makeConstraints {
      $0.top.equalTo(headerView.snp.bottom)
      $0.leading.trailing.bottom.equalToSuperview()
    }

    contentStackView.snp.makeConstraints {
      $0.top.bottom.equalTo(scrollView.contentLayoutGuide).inset(24)
      $0.leading.trailing.equalTo(scrollView.frameLayoutGuide).inset(24)
    }
  }
}

final class SafetyActionButton: UIButton {
  init(title: String) {
    super.init(frame: .zero)
    setTitle(title, for: .normal)
    setTitleColor(DSKitAsset.Color.neutral600.color, for: .normal)
    titleLabel?.font = .thtP1B
    backgroundColor = DSKitAsset.Color.primary500.color
    layer.cornerRadius = 12
    clipsToBounds = true
    accessibilityTraits = .button
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override var isHighlighted: Bool {
    didSet {
      alpha = isHighlighted ? 0.75 : 1
    }
  }

  override var intrinsicContentSize: CGSize {
    CGSize(width: UIView.noIntrinsicMetric, height: 52.adjustedH)
  }
}

private final class SafetyGuideCard: TFBaseView {
  private let title: String
  private let descriptionText: String
  private let actionText: String

  private let titleLabel = UILabel().then {
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .thtP1B
    $0.numberOfLines = 1
  }

  private let descriptionLabel = UILabel().then {
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = .thtP2R
    $0.numberOfLines = 0
  }

  private let actionLabel = UILabel().then {
    $0.textColor = DSKitAsset.Color.primary500.color
    $0.font = .thtP2M
    $0.numberOfLines = 0
  }

  init(title: String, description: String, action: String) {
    self.title = title
    self.descriptionText = description
    self.actionText = action
    super.init(frame: .zero)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func makeUI() {
    backgroundColor = DSKitAsset.Color.neutral600.color
    layer.cornerRadius = 12
    clipsToBounds = true

    titleLabel.text = title
    descriptionLabel.text = descriptionText
    actionLabel.text = actionText

    addSubviews(titleLabel, descriptionLabel, actionLabel)

    titleLabel.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview().inset(18)
    }

    descriptionLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(8)
      $0.leading.trailing.equalTo(titleLabel)
    }

    actionLabel.snp.makeConstraints {
      $0.top.equalTo(descriptionLabel.snp.bottom).offset(12)
      $0.leading.trailing.equalTo(titleLabel)
      $0.bottom.equalToSuperview().inset(18)
    }
  }
}
