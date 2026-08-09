//
//  SignUpFlowPreviewViewController.swift
//  SignUpDemo
//
//  Created by Codex on 7/31/26.
//

import DSKit
import SignUp
import UIKit

final class SignUpFlowPreviewViewController: TFBaseViewController {

  // Backend contract notes for this shortened flow:
  // Projects/Features/SignUp/README.md

  private enum StepStyle {
    case welcome
    case input
    case consent
    case choice
    case photo
    case safety
  }

  private struct Step {
    let eyebrow: String
    let title: String
    let description: String
    let options: [String]
    let helper: String
    let ctaTitle: String
    let style: StepStyle
    let allowsMultipleSelection: Bool
    let inputPlaceholder: String?
    let heroTitle: String
    let heroSubtitle: String
  }

  private let steps: [Step] = [
    Step(
      eyebrow: "01",
      title: "필수 정보만 받고 바로 시작할게요.",
      description: "가입 중에는 연령 확인, 필수 동의, 기본 프로필, 안전 장치만 확인합니다.",
      options: [],
      helper: "키, 종교, 음주/흡연, 관심사, 자기소개는 가입 후 설정에서 선택적으로 채울 수 있어야 합니다.",
      ctaTitle: "시작하기",
      style: .welcome,
      allowsMultipleSelection: false,
      inputPlaceholder: nil,
      heroTitle: "Quick Start",
      heroSubtitle: "필수 가입은 짧게, 프로필 완성은 나중에"
    ),
    Step(
      eyebrow: "02",
      title: "만 18세 이상인지 확인해주세요.",
      description: "데이팅 서비스의 안전한 이용을 위해 생년월일 확인과 필수 동의가 필요해요.",
      options: ["필수: 만 18세 이상", "필수: 이용약관", "필수: 개인정보 처리방침", "필수: 커뮤니티 가이드", "선택: 마케팅 수신"],
      helper: "선택 동의는 거절해도 가입할 수 있어야 하며, 필수 약관은 동의 전 전문 확인이 가능해야 합니다.",
      ctaTitle: "필수 동의하고 계속",
      style: .consent,
      allowsMultipleSelection: true,
      inputPlaceholder: "YYYY.MM.DD",
      heroTitle: "Legal Check",
      heroSubtitle: "연령 확인과 필수 동의를 한 화면에서"
    ),
    Step(
      eyebrow: "03",
      title: "계정을 안전하게 보호할게요.",
      description: "중복 가입과 부정 사용을 줄이기 위해 인증 수단을 확인합니다.",
      options: ["휴대폰 번호로 계속", "Apple로 계속"],
      helper: "연락처 접근은 가입 필수 권한으로 요청하지 않고, 아는 사람 차단 기능에서 따로 설명합니다.",
      ctaTitle: "계속",
      style: .choice,
      allowsMultipleSelection: false,
      inputPlaceholder: nil,
      heroTitle: "Secure Account",
      heroSubtitle: "인증 정보는 계정 보호에만 사용"
    ),
    Step(
      eyebrow: "04",
      title: "프로필에서 보일 이름을 정해주세요.",
      description: "실명일 필요는 없지만, 사칭이나 연락처 정보는 사용할 수 없어요.",
      options: [],
      helper: "전화번호, SNS ID, 외부 링크가 포함된 닉네임은 제한됩니다.",
      ctaTitle: "다음",
      style: .input,
      allowsMultipleSelection: false,
      inputPlaceholder: "닉네임",
      heroTitle: "Profile Name",
      heroSubtitle: "나를 편하게 부르는 이름"
    ),
    Step(
      eyebrow: "05",
      title: "추천에 꼭 필요한 기준만 선택해주세요.",
      description: "성별과 관심 성별은 첫 추천 품질을 위해 사용돼요.",
      options: ["여성", "남성", "논바이너리", "직접 입력", "공개 안 함"],
      helper: "민감하게 느껴질 수 있는 정보는 공개 여부와 변경 가능성을 명확히 알려야 합니다.",
      ctaTitle: "다음",
      style: .choice,
      allowsMultipleSelection: false,
      inputPlaceholder: nil,
      heroTitle: "Match Basics",
      heroSubtitle: "첫 추천에 필요한 최소 기준"
    ),
    Step(
      eyebrow: "06",
      title: "첫 추천을 위해 지역과 사진만 확인할게요.",
      description: "정확한 위치는 공개하지 않고, 대표 사진은 신뢰도와 안전을 위해 확인해요.",
      options: ["지역 선택", "대표 사진 2장"],
      helper: "위치 권한은 필요한 순간에만 요청하고, 다른 사람 사진이나 연락처가 보이는 사진은 제한합니다.",
      ctaTitle: "가입 완료하기",
      style: .photo,
      allowsMultipleSelection: true,
      inputPlaceholder: "예: 서울 강남구",
      heroTitle: "Ready to Match",
      heroSubtitle: "가까운 생활권과 실제 프로필 사진"
    ),
    Step(
      eyebrow: "07",
      title: "가입 완료! 프로필을 채우면 추천이 더 좋아져요.",
      description: "키, 관심사, 자기소개, 라이프스타일은 지금 건너뛰고 설정에서 천천히 채울 수 있어요.",
      options: ["관심사 추가: 대화 시작이 쉬워져요", "자기소개 추가: 호감 신호가 늘어요", "라이프스타일 추가: 더 잘 맞는 사람을 찾아요"],
      helper: "이 단계는 선택 유도입니다. 법적으로 필수인 것처럼 보이거나, 건너뛰기를 숨기면 안 됩니다.",
      ctaTitle: "홈으로 가기",
      style: .safety,
      allowsMultipleSelection: true,
      inputPlaceholder: nil,
      heroTitle: "Profile Boost",
      heroSubtitle: "당신의 소울메이트를 만나는 데 더 도움이 돼요"
    )
  ]

  private var currentIndex = 0
  private var selectedOptions: [Int: Set<String>] = [:]
  private var optionButtons: [UIButton] = []

  private let topLabel = UILabel()
  // 리디자인: 실제 화면과 동일한 글로우 진행바
  private let progressBar = SignUpProgressBar(progress: 0)
  private let scrollView = UIScrollView()
  private let contentStack = UIStackView()
  private let heroCard = GradientPanelView()
  private let heroMetaLabel = UILabel()
  private let heroTitleLabel = UILabel()
  private let heroSubtitleLabel = UILabel()
  private let heroPeopleStack = UIStackView()
  private let titleLabel = UILabel()
  private let descriptionLabel = UILabel()
  private let inputField = UITextField()
  private let optionsStack = UIStackView()
  private let helperBox = UIView()
  private let helperLabel = UILabel()
  private let previousButton = UIButton(type: .system)
  private let nextButton = UIButton(type: .system)

  override func viewDidLoad() {
    super.viewDidLoad()
    configureView()
    configureLayout()
    renderStep(animated: false)
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    navigationController?.setNavigationBarHidden(true, animated: animated)
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    navigationController?.setNavigationBarHidden(false, animated: animated)
  }

  private func configureView() {
    view.backgroundColor = DSKitAsset.Color.neutral700.color

    topLabel.font = .thtCaption1B
    topLabel.textColor = DSKitAsset.Color.primary500.color

    scrollView.alwaysBounceVertical = true
    scrollView.showsVerticalScrollIndicator = false

    contentStack.axis = .vertical
    contentStack.spacing = 20

    configureHero()

    titleLabel.font = .thtH1B
    titleLabel.textColor = DSKitAsset.Color.neutral50.color
    titleLabel.numberOfLines = 0

    descriptionLabel.font = .thtH5R
    descriptionLabel.textColor = DSKitAsset.Color.neutral300.color
    descriptionLabel.numberOfLines = 0

    inputField.backgroundColor = DSKitAsset.Color.neutral600.color
    inputField.textColor = DSKitAsset.Color.neutral50.color
    inputField.tintColor = DSKitAsset.Color.primary500.color
    inputField.font = .thtH3B
    inputField.layer.cornerRadius = 14
    inputField.layer.borderWidth = 1
    inputField.layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor
    inputField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 18, height: 1))
    inputField.leftViewMode = .always
    inputField.heightAnchor.constraint(equalToConstant: 58).isActive = true

    optionsStack.axis = .vertical
    optionsStack.spacing = 10

    helperBox.backgroundColor = DSKitAsset.Color.neutral600.color.withAlphaComponent(0.5)
    helperBox.layer.cornerRadius = 16
    helperBox.layer.borderWidth = 1
    helperBox.layer.borderColor = UIColor.white.withAlphaComponent(0.06).cgColor

    helperLabel.font = .thtCaption1M
    helperLabel.textColor = DSKitAsset.Color.neutral300.color
    helperLabel.numberOfLines = 0

    previousButton.setTitle("이전", for: .normal)
    previousButton.setTitleColor(DSKitAsset.Color.neutral300.color, for: .normal)
    previousButton.titleLabel?.font = .thtH5B
    previousButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)

    nextButton.setTitleColor(DSKitAsset.Color.neutral700.color, for: .normal)
    nextButton.titleLabel?.font = .thtH2B
    nextButton.backgroundColor = DSKitAsset.Color.primary500.color
    nextButton.layer.cornerRadius = 14
    nextButton.addTarget(self, action: #selector(didTapNext), for: .touchUpInside)
  }

  private func configureHero() {
    heroCard.layer.cornerRadius = 22
    heroCard.clipsToBounds = true

    heroMetaLabel.font = .thtCaption2B
    heroMetaLabel.textColor = DSKitAsset.Color.neutral700.color
    heroMetaLabel.backgroundColor = DSKitAsset.Color.primary500.color
    heroMetaLabel.layer.cornerRadius = 12
    heroMetaLabel.clipsToBounds = true
    heroMetaLabel.textAlignment = .center

    heroTitleLabel.font = .thtH2B
    heroTitleLabel.textColor = DSKitAsset.Color.neutral50.color
    heroTitleLabel.numberOfLines = 0

    heroSubtitleLabel.font = .thtH5M
    heroSubtitleLabel.textColor = DSKitAsset.Color.neutral300.color
    heroSubtitleLabel.numberOfLines = 0

    heroPeopleStack.axis = .horizontal
    heroPeopleStack.spacing = -8
  }

  private func configureLayout() {
    [topLabel, progressBar, scrollView, previousButton, nextButton].forEach {
      $0.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview($0)
    }

    scrollView.addSubview(contentStack)
    contentStack.translatesAutoresizingMaskIntoConstraints = false

    [heroCard, titleLabel, descriptionLabel, inputField, optionsStack, helperBox].forEach {
      contentStack.addArrangedSubview($0)
    }

    [heroMetaLabel, heroTitleLabel, heroSubtitleLabel, heroPeopleStack].forEach {
      $0.translatesAutoresizingMaskIntoConstraints = false
      heroCard.addSubview($0)
    }

    helperBox.addSubview(helperLabel)
    helperLabel.translatesAutoresizingMaskIntoConstraints = false

    NSLayoutConstraint.activate([
      topLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
      topLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

      progressBar.centerYAnchor.constraint(equalTo: topLabel.centerYAnchor),
      progressBar.leadingAnchor.constraint(equalTo: topLabel.trailingAnchor, constant: 14),
      progressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      progressBar.heightAnchor.constraint(equalToConstant: 4),

      scrollView.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 28),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -18),

      contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
      contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
      contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
      contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),

      heroCard.heightAnchor.constraint(equalToConstant: 188),
      heroMetaLabel.topAnchor.constraint(equalTo: heroCard.topAnchor, constant: 18),
      heroMetaLabel.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor, constant: 18),
      heroMetaLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 70),
      heroMetaLabel.heightAnchor.constraint(equalToConstant: 24),

      heroPeopleStack.topAnchor.constraint(equalTo: heroCard.topAnchor, constant: 22),
      heroPeopleStack.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor, constant: -18),
      heroPeopleStack.heightAnchor.constraint(equalToConstant: 44),

      heroTitleLabel.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor, constant: 18),
      heroTitleLabel.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor, constant: -18),
      heroTitleLabel.bottomAnchor.constraint(equalTo: heroSubtitleLabel.topAnchor, constant: -8),

      heroSubtitleLabel.leadingAnchor.constraint(equalTo: heroTitleLabel.leadingAnchor),
      heroSubtitleLabel.trailingAnchor.constraint(equalTo: heroTitleLabel.trailingAnchor),
      heroSubtitleLabel.bottomAnchor.constraint(equalTo: heroCard.bottomAnchor, constant: -20),

      helperLabel.topAnchor.constraint(equalTo: helperBox.topAnchor, constant: 14),
      helperLabel.leadingAnchor.constraint(equalTo: helperBox.leadingAnchor, constant: 14),
      helperLabel.trailingAnchor.constraint(equalTo: helperBox.trailingAnchor, constant: -14),
      helperLabel.bottomAnchor.constraint(equalTo: helperBox.bottomAnchor, constant: -14),

      previousButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      previousButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
      previousButton.widthAnchor.constraint(equalToConstant: 64),
      previousButton.heightAnchor.constraint(equalToConstant: 52),

      nextButton.leadingAnchor.constraint(equalTo: previousButton.trailingAnchor, constant: 12),
      nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
      nextButton.heightAnchor.constraint(equalToConstant: 52)
    ])
  }

  private func renderStep(animated: Bool = true) {
    let step = steps[currentIndex]
    topLabel.text = "\(step.eyebrow) / \(String(format: "%02d", steps.count))"
    titleLabel.text = step.title
    descriptionLabel.text = step.description
    helperLabel.text = step.helper
    heroMetaLabel.text = heroMetaText(for: step.style)
    heroTitleLabel.text = step.heroTitle
    heroSubtitleLabel.text = step.heroSubtitle
    nextButton.setTitle(step.ctaTitle, for: .normal)
    previousButton.isHidden = currentIndex == 0

    inputField.isHidden = step.inputPlaceholder == nil
    inputField.placeholder = step.inputPlaceholder
    inputField.attributedPlaceholder = NSAttributedString(
      string: step.inputPlaceholder ?? "",
      attributes: [.foregroundColor: DSKitAsset.Color.neutral400.color]
    )

    optionButtons.forEach { $0.removeFromSuperview() }
    optionButtons.removeAll()
    heroPeopleStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

    makeHeroBadges(style: step.style).forEach {
      heroPeopleStack.addArrangedSubview($0)
    }

    step.options.forEach { title in
      let isSelected = selectedOptions[currentIndex]?.contains(title) == true
      let button = makeOptionButton(title: title, isSelected: isSelected, style: step.style)
      optionsStack.addArrangedSubview(button)
      optionButtons.append(button)
    }
    optionsStack.isHidden = step.options.isEmpty

    progressBar.progress = CGFloat(currentIndex + 1) / CGFloat(steps.count)

    let changes = {
      self.heroCard.alpha = 1
      self.view.layoutIfNeeded()
    }

    if animated {
      heroCard.alpha = 0.65
      UIView.animate(withDuration: 0.22, animations: changes)
    } else {
      changes()
    }
  }

  private func makeOptionButton(title: String, isSelected: Bool, style: StepStyle) -> UIButton {
    var configuration = UIButton.Configuration.filled()
    configuration.title = title
    configuration.contentInsets = NSDirectionalEdgeInsets(top: 15, leading: 16, bottom: 15, trailing: 16)
    configuration.baseBackgroundColor = isSelected ? DSKitAsset.Color.primary500.color : DSKitAsset.Color.neutral600.color
    configuration.baseForegroundColor = isSelected ? DSKitAsset.Color.neutral700.color : DSKitAsset.Color.neutral50.color
    configuration.cornerStyle = .medium

    if style == .consent || style == .safety {
      configuration.image = UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle")
      configuration.imagePadding = 10
    }

    let button = UIButton(configuration: configuration)
    button.contentHorizontalAlignment = .leading
    button.layer.cornerRadius = 16
    button.layer.borderWidth = 1
    button.layer.borderColor = UIColor.white.withAlphaComponent(isSelected ? 0 : 0.07).cgColor
    button.heightAnchor.constraint(greaterThanOrEqualToConstant: 54).isActive = true
    button.addTarget(self, action: #selector(didTapOption(_:)), for: .touchUpInside)
    return button
  }

  private func makeHeroBadges(style: StepStyle) -> [UIView] {
    switch style {
    case .welcome:
      return ["J", "H", "M"].map { makeAvatar(text: $0) }
    case .input:
      return ["✓", "18+"].map { makePill(text: $0) }
    case .consent:
      return ["필수", "선택"].map { makePill(text: $0) }
    case .choice:
      return ["1", "2"].map { makeAvatar(text: $0) }
    case .photo:
      return ["+", "✓", "3"].map { makeAvatar(text: $0) }
    case .safety:
      return ["!", "✓"].map { makePill(text: $0) }
    }
  }

  private func makeAvatar(text: String) -> UILabel {
    let label = UILabel()
    label.text = text
    label.textAlignment = .center
    label.font = .systemFont(ofSize: 15, weight: .bold)
    label.textColor = DSKitAsset.Color.neutral700.color
    label.backgroundColor = DSKitAsset.Color.primary500.color
    label.layer.cornerRadius = 22
    label.layer.borderWidth = 2
    label.layer.borderColor = DSKitAsset.Color.neutral700.color.cgColor
    label.clipsToBounds = true
    label.widthAnchor.constraint(equalToConstant: 44).isActive = true
    label.heightAnchor.constraint(equalToConstant: 44).isActive = true
    return label
  }

  private func makePill(text: String) -> UILabel {
    let label = UILabel()
    label.text = text
    label.textAlignment = .center
    label.font = .systemFont(ofSize: 13, weight: .bold)
    label.textColor = DSKitAsset.Color.neutral700.color
    label.backgroundColor = DSKitAsset.Color.primary500.color
    label.layer.cornerRadius = 18
    label.clipsToBounds = true
    label.widthAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
    label.heightAnchor.constraint(equalToConstant: 36).isActive = true
    return label
  }

  private func heroMetaText(for style: StepStyle) -> String {
    switch style {
    case .welcome: return "MATCH"
    case .input: return "PRIVATE"
    case .consent: return "LEGAL"
    case .choice: return "PICK"
    case .photo: return "PROFILE"
    case .safety: return "SAFETY"
    }
  }

  @objc private func didTapOption(_ sender: UIButton) {
    guard let title = sender.configuration?.title else { return }
    let step = steps[currentIndex]

    if step.allowsMultipleSelection {
      var selected = selectedOptions[currentIndex] ?? []
      if selected.contains(title) {
        selected.remove(title)
      } else {
        selected.insert(title)
      }
      selectedOptions[currentIndex] = selected
    } else {
      selectedOptions[currentIndex] = [title]
    }

    renderStep()
  }

  @objc private func didTapBack() {
    currentIndex = max(0, currentIndex - 1)
    renderStep()
  }

  @objc private func didTapNext() {
    guard currentIndex < steps.count - 1 else { return }
    currentIndex += 1
    renderStep()
  }
}

private final class GradientPanelView: UIView {

  private let gradientLayer = CAGradientLayer()

  override init(frame: CGRect) {
    super.init(frame: frame)
    gradientLayer.colors = [
      DSKitAsset.Color.neutral600.color.cgColor,
      UIColor(red: 0.11, green: 0.11, blue: 0.10, alpha: 1).cgColor,
      UIColor(red: 0.27, green: 0.22, blue: 0.05, alpha: 1).cgColor
    ]
    gradientLayer.locations = [0, 0.58, 1]
    gradientLayer.startPoint = CGPoint(x: 0.05, y: 0)
    gradientLayer.endPoint = CGPoint(x: 1, y: 1)
    layer.insertSublayer(gradientLayer, at: 0)
    layer.borderWidth = 1
    layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    gradientLayer.frame = bounds
  }
}
