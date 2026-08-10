//
//  SignUpFlowPreviewViewController.swift
//  SignUpDemo
//
//  Created by Codex on 7/31/26.
//

import DSKit
import PhotosUI
import SignUp
import UIKit

final class SignUpFlowPreviewViewController: TFBaseViewController {

  private enum Step: Int, CaseIterable {
    case intro
    case phone
    case agreements
    case nickname
    case basics
    case preference
    case photo
    case region
    case complete
    case optionalProfile

    var requiredProgress: Int? {
      switch self {
      case .intro, .complete, .optionalProfile: return nil
      case .phone: return 1
      case .agreements: return 2
      case .nickname: return 3
      case .basics: return 4
      case .preference: return 5
      case .photo: return 6
      case .region: return 7
      }
    }
  }

  private enum FieldTag: Int {
    case phone = 100
    case verificationCode
    case nickname
  }

  private struct Draft {
    var phone = ""
    var verificationCode = ""
    var requiredAgreements = Set<String>()
    var marketingAgreement = false
    var nickname = ""
    var birthday: Date?
    var gender: String?
    var preferredGender: String?
    var profileImage: UIImage?
    var region: String?
    var interests = Set<String>()
    var conversationStyle: String?
  }

  private let requiredAgreementKeys = ["이용약관", "개인정보 처리방침", "커뮤니티 가이드"]
  private let accent = DSKitAsset.Color.primary500.color
  private let background = DSKitAsset.Color.neutral700.color
  private let surface = DSKitAsset.Color.neutral600.color
  private let primaryText = DSKitAsset.Color.neutral50.color
  private let secondaryText = DSKitAsset.Color.neutral300.color

  private var step: Step = .intro
  private var draft = Draft()
  private var isVerificationCodeSent = false

  private let topBar = UIStackView()
  private let navigationBackButton = UIButton(type: .system)
  private let stepLabel = UILabel()
  private let progressBar = SignUpProgressBar(progress: 0)
  private let scrollView = UIScrollView()
  private let contentStack = UIStackView()
  private let bottomBar = UIStackView()
  private let secondaryButton = UIButton(type: .system)
  private let nextButton = UIButton(type: .system)

  override func viewDidLoad() {
    super.viewDidLoad()
    configureView()
    configureLayout()
    applyLaunchOptions()
    render(animated: false)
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
    view.backgroundColor = background

    navigationBackButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
    navigationBackButton.tintColor = primaryText
    navigationBackButton.accessibilityLabel = "이전"
    navigationBackButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)

    stepLabel.font = .preferredFont(forTextStyle: .subheadline)
    stepLabel.textColor = accent
    stepLabel.textAlignment = .right
    stepLabel.adjustsFontForContentSizeCategory = true

    topBar.axis = .horizontal
    topBar.alignment = .center
    topBar.distribution = .equalSpacing

    scrollView.alwaysBounceVertical = true
    scrollView.keyboardDismissMode = .interactive
    scrollView.showsVerticalScrollIndicator = false

    contentStack.axis = .vertical
    contentStack.spacing = 20

    bottomBar.axis = .vertical
    bottomBar.spacing = 10

    configureSecondaryButton()
    configureNextButton()
  }

  private func configureSecondaryButton() {
    var configuration = UIButton.Configuration.plain()
    configuration.title = "프로필 더 채우기"
    configuration.baseForegroundColor = primaryText
    configuration.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)
    secondaryButton.configuration = configuration
    secondaryButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
    secondaryButton.addTarget(self, action: #selector(didTapProfileCompletion), for: .touchUpInside)
  }

  private func configureNextButton() {
    var configuration = UIButton.Configuration.filled()
    configuration.baseBackgroundColor = accent
    configuration.baseForegroundColor = background
    configuration.cornerStyle = .small
    configuration.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 18, bottom: 16, trailing: 18)
    nextButton.configuration = configuration
    nextButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
    nextButton.addTarget(self, action: #selector(didTapNext), for: .touchUpInside)
  }

  private func configureLayout() {
    [navigationBackButton, stepLabel].forEach(topBar.addArrangedSubview)
    [secondaryButton, nextButton].forEach(bottomBar.addArrangedSubview)

    let keyboardBottomConstraint = bottomBar.bottomAnchor.constraint(
      equalTo: view.keyboardLayoutGuide.topAnchor,
      constant: -20
    )
    keyboardBottomConstraint.priority = .defaultHigh

    [topBar, progressBar, scrollView, bottomBar].forEach {
      $0.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview($0)
    }

    scrollView.addSubview(contentStack)
    contentStack.translatesAutoresizingMaskIntoConstraints = false

    NSLayoutConstraint.activate([
      topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
      topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
      topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      topBar.heightAnchor.constraint(equalToConstant: 48),

      navigationBackButton.widthAnchor.constraint(equalToConstant: 48),
      navigationBackButton.heightAnchor.constraint(equalToConstant: 48),

      progressBar.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 4),
      progressBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      progressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      progressBar.heightAnchor.constraint(equalToConstant: 4),

      scrollView.topAnchor.constraint(equalTo: progressBar.bottomAnchor, constant: 18),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor, constant: -12),

      contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
      contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
      contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
      contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -12),

      bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      keyboardBottomConstraint,
      bottomBar.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),

      nextButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 54),
      secondaryButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 48)
    ])
  }

  private func applyLaunchOptions() {
    guard let value = UserDefaults.standard.string(forKey: "signupStep") else { return }
    let mapping: [String: Step] = [
      "intro": .intro,
      "phone": .phone,
      "agreements": .agreements,
      "nickname": .nickname,
      "basics": .basics,
      "preference": .preference,
      "photo": .photo,
      "region": .region,
      "complete": .complete,
      "optional-profile": .optionalProfile
    ]
    step = mapping[value] ?? .intro

    guard UserDefaults.standard.bool(forKey: "signupAutofill") else { return }
    draft.phone = "01000000000"
    draft.verificationCode = "123456"
    draft.requiredAgreements = Set(requiredAgreementKeys)
    draft.nickname = "FallingQA"
    draft.birthday = Calendar.current.date(byAdding: .year, value: -24, to: Date())
    draft.gender = "여성"
    draft.preferredGender = "모두"
    draft.region = "서울 마포구"
  }

  private func render(animated: Bool = true) {
    view.endEditing(true)
    contentStack.arrangedSubviews.forEach { view in
      contentStack.removeArrangedSubview(view)
      view.removeFromSuperview()
    }

    navigationBackButton.isHidden = step == .intro
    secondaryButton.isHidden = step != .complete && step != .optionalProfile
    updateProgress()

    switch step {
    case .intro: renderIntro()
    case .phone: renderPhone()
    case .agreements: renderAgreements()
    case .nickname: renderNickname()
    case .basics: renderBasics()
    case .preference: renderPreference()
    case .photo: renderPhoto()
    case .region: renderRegion()
    case .complete: renderComplete()
    case .optionalProfile: renderOptionalProfile()
    }

    updateCTA()
    scrollView.setContentOffset(.zero, animated: false)

    guard animated else { return }
    contentStack.alpha = 0
    contentStack.transform = CGAffineTransform(translationX: 12, y: 0)
    UIView.animate(
      withDuration: 0.24,
      delay: 0,
      options: [.curveEaseOut, .allowUserInteraction]
    ) {
      self.contentStack.alpha = 1
      self.contentStack.transform = .identity
    }
  }

  private func updateProgress() {
    guard let progress = step.requiredProgress else {
      progressBar.isHidden = true
      switch step {
      case .complete:
        stepLabel.text = "가입 완료"
      case .optionalProfile:
        stepLabel.text = "선택 프로필"
      default:
        stepLabel.text = "FALLING"
      }
      return
    }
    progressBar.isHidden = false
    progressBar.progress = CGFloat(progress) / 7
    stepLabel.text = "필수 가입 \(progress) / 7"
  }

  private func renderIntro() {
    addTitle(
      kicker: "SHORT SIGNUP",
      title: "오늘 대화가 이어질 사람을 만나보세요.",
      body: "계정 보호와 첫 추천에 필요한 정보만 받고, 선택 프로필은 가입 후 천천히 채워요."
    )

    addInfoRow(symbol: "clock", title: "약 5분", body: "필수 단계만 먼저 진행해요.")
    addInfoRow(symbol: "location", title: "생활권만 사용", body: "정확한 위치는 저장하거나 공개하지 않아요.")
    addInfoRow(symbol: "hand.raised", title: "선택 정보는 나중에", body: "관심사와 라이프스타일은 가입을 막지 않아요.")
  }

  private func renderPhone() {
    addTitle(
      kicker: "ACCOUNT SAFETY",
      title: "휴대폰 번호를 확인할게요.",
      body: "중복 가입과 부정 사용을 줄이기 위한 계정 인증에만 사용합니다."
    )

    let phoneField = makeField(
      title: "휴대폰 번호",
      value: draft.phone,
      placeholder: "010 0000 0000",
      tag: .phone,
      keyboardType: .numberPad,
      textContentType: .telephoneNumber
    )
    contentStack.addArrangedSubview(phoneField)

    if isVerificationCodeSent {
      let codeField = makeField(
        title: "인증번호",
        value: draft.verificationCode,
        placeholder: "6자리 숫자",
        tag: .verificationCode,
        keyboardType: .numberPad,
        textContentType: .oneTimeCode
      )
      contentStack.addArrangedSubview(codeField)
      addNotice(symbol: "checkmark.shield", text: "미리보기 인증번호는 123456입니다. 실제 발송은 하지 않습니다.")
    } else {
      addNotice(symbol: "lock", text: "연락처 목록은 읽거나 업로드하지 않습니다.")
    }
  }

  private func renderAgreements() {
    addTitle(
      kicker: "LEGAL",
      title: "필수 동의와 선택 동의를 나눠 확인해요.",
      body: "선택 동의를 거절해도 가입할 수 있습니다."
    )

    contentStack.addArrangedSubview(
      makeAgreementButton(
        title: "필수 약관 전체 동의",
        selected: draft.requiredAgreements.count == requiredAgreementKeys.count
      ) { [weak self] in
        guard let self else { return }
        if draft.requiredAgreements.count == requiredAgreementKeys.count {
          draft.requiredAgreements.removeAll()
        } else {
          draft.requiredAgreements = Set(requiredAgreementKeys)
        }
        render()
      }
    )

    requiredAgreementKeys.forEach { key in
      contentStack.addArrangedSubview(
        makeAgreementRow(title: "필수  \(key)", selected: draft.requiredAgreements.contains(key)) { [weak self] in
          guard let self else { return }
          if draft.requiredAgreements.contains(key) {
            draft.requiredAgreements.remove(key)
          } else {
            draft.requiredAgreements.insert(key)
          }
          render()
        }
      )
    }

    addSectionTitle("선택 동의")
    contentStack.addArrangedSubview(
      makeAgreementRow(title: "선택  마케팅 정보 수신", selected: draft.marketingAgreement) { [weak self] in
        self?.draft.marketingAgreement.toggle()
        self?.render()
      }
    )
  }

  private func renderNickname() {
    addTitle(
      kicker: "PROFILE NAME",
      title: "어떤 이름으로 불러드릴까요?",
      body: "다른 회원에게 공개되는 이름입니다. 실명일 필요는 없어요."
    )

    contentStack.addArrangedSubview(
      makeField(
        title: "닉네임",
        value: draft.nickname,
        placeholder: "2~10자",
        tag: .nickname,
        keyboardType: .default,
        textContentType: .nickname
      )
    )
    addNotice(symbol: "exclamationmark.shield", text: "전화번호, SNS 아이디, 외부 링크는 사용할 수 없어요.")
  }

  private func renderBasics() {
    addTitle(
      kicker: "MATCH BASICS",
      title: "연령과 기본 정보를 확인해주세요.",
      body: "성인 여부와 첫 추천 기준에만 사용하며 생년월일은 공개하지 않습니다."
    )

    addSectionTitle("생년월일")
    let datePicker = UIDatePicker()
    datePicker.datePickerMode = .date
    datePicker.preferredDatePickerStyle = .wheels
    datePicker.calendar = Calendar(identifier: .gregorian)
    datePicker.locale = Locale(identifier: "ko_KR")
    datePicker.maximumDate = Calendar.current.date(byAdding: .year, value: -18, to: Date())
    datePicker.minimumDate = Calendar.current.date(from: DateComponents(year: 1900, month: 1, day: 1))
    datePicker.date = draft.birthday ?? datePicker.maximumDate ?? Date()
    datePicker.tintColor = accent
    datePicker.accessibilityLabel = "생년월일"
    datePicker.heightAnchor.constraint(equalToConstant: 150).isActive = true
    datePicker.addTarget(self, action: #selector(didChangeBirthday(_:)), for: .valueChanged)
    contentStack.addArrangedSubview(datePicker)

    let confirmDate = makeOutlineButton(
      title: draft.birthday == nil ? "이 생년월일로 확인" : formattedBirthday,
      symbol: draft.birthday == nil ? "calendar" : "checkmark.circle.fill"
    )
    confirmDate.addAction(UIAction { [weak self, weak datePicker] _ in
      guard let self, let datePicker else { return }
      draft.birthday = datePicker.date
      render()
    }, for: .touchUpInside)
    contentStack.addArrangedSubview(confirmDate)

    addSectionTitle("성별")
    addChoices(["여성", "남성"], selected: draft.gender) { [weak self] value in
      self?.draft.gender = value
      self?.render()
    }
    addNotice(symbol: "eye.slash", text: "이 정보는 추천에 사용하며 프로필 공개 범위는 설정에서 관리합니다.")
  }

  private func renderPreference() {
    addTitle(
      kicker: "MATCH PREFERENCE",
      title: "어떤 사람을 만나고 싶나요?",
      body: "첫 추천 범위를 정하기 위한 정보이며 언제든 설정에서 바꿀 수 있어요."
    )
    addChoices(["여성", "남성", "모두"], selected: draft.preferredGender) { [weak self] value in
      self?.draft.preferredGender = value
      self?.render()
    }
  }

  private func renderPhoto() {
    addTitle(
      kicker: "TRUST BASELINE",
      title: "대표 사진 한 장을 추가해주세요.",
      body: "상대가 회원님을 알아보는 데 필요한 대표 사진입니다. 가입 후 최대 3장까지 관리할 수 있어요."
    )

    let wrapper = UIView()
    let photoButton = UIButton(type: .system)
    photoButton.translatesAutoresizingMaskIntoConstraints = false
    photoButton.backgroundColor = surface
    photoButton.tintColor = accent
    photoButton.layer.cornerRadius = 8
    photoButton.clipsToBounds = true
    photoButton.imageView?.contentMode = .scaleAspectFill
    photoButton.accessibilityLabel = draft.profileImage == nil ? "대표 사진 추가" : "선택한 대표 사진 변경"
    photoButton.addTarget(self, action: #selector(didTapPhoto), for: .touchUpInside)

    if let image = draft.profileImage {
      photoButton.setImage(image, for: .normal)
    } else {
      photoButton.setImage(UIImage(systemName: "person.crop.square.badge.plus"), for: .normal)
      photoButton.setPreferredSymbolConfiguration(.init(pointSize: 44, weight: .regular), forImageIn: .normal)
    }

    wrapper.addSubview(photoButton)
    NSLayoutConstraint.activate([
      wrapper.heightAnchor.constraint(equalToConstant: 190),
      photoButton.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
      photoButton.topAnchor.constraint(equalTo: wrapper.topAnchor),
      photoButton.widthAnchor.constraint(equalToConstant: 180),
      photoButton.heightAnchor.constraint(equalToConstant: 180)
    ])
    contentStack.addArrangedSubview(wrapper)

    addNotice(symbol: "photo.badge.checkmark", text: "신분증, 연락처, 다른 사람의 얼굴이 포함된 사진은 사용할 수 없어요.")
  }

  private func renderRegion() {
    addTitle(
      kicker: "COARSE REGION",
      title: "주로 만나는 생활권을 선택해주세요.",
      body: "구 단위 지역만 저장하며 정확한 위치나 이동 경로는 수집하지 않습니다."
    )
    addChoices(
      ["서울 강남구", "서울 마포구", "경기 성남시 분당구"],
      selected: draft.region
    ) { [weak self] value in
      self?.draft.region = value
      self?.render()
    }
    addNotice(symbol: "location.slash", text: "위치 권한 없이 직접 선택할 수 있어요.")
  }

  private func renderComplete() {
    secondaryButton.configuration?.title = "프로필 더 채우기"

    let symbol = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
    symbol.tintColor = accent
    symbol.contentMode = .scaleAspectFit
    symbol.heightAnchor.constraint(equalToConstant: 72).isActive = true
    symbol.accessibilityLabel = "필수 가입 완료"
    contentStack.addArrangedSubview(symbol)

    addTitle(
      kicker: "READY",
      title: "필수 프로필이 준비됐어요.",
      body: "이제 추천을 시작할 수 있습니다. 선택 프로필을 더하면 대화가 잘 맞는 사람을 찾는 데 도움이 돼요."
    )
    addInfoRow(symbol: "sparkles", title: "관심사", body: "첫 대화 주제를 찾기 쉬워져요.")
    addInfoRow(symbol: "text.quote", title: "자기소개", body: "나의 분위기와 의도를 더 잘 전할 수 있어요.")
    addInfoRow(symbol: "slider.horizontal.3", title: "라이프스타일", body: "생활 방식이 잘 맞는 추천에 도움이 돼요.")
    addNotice(symbol: "checkmark.shield", text: "모두 선택 사항이며 나중에 설정에서 추가하거나 삭제할 수 있습니다.")
  }

  private func renderOptionalProfile() {
    secondaryButton.configuration?.title = "나중에 할게요"

    addTitle(
      kicker: "OPTIONAL PROFILE",
      title: "대화가 잘 맞는 추천을 조금 더 준비할까요?",
      body: "아무것도 선택하지 않아도 가입과 추천 이용에는 영향이 없습니다."
    )

    addSectionTitle("관심사")
    ["커피", "산책", "전시", "음악", "맛집"].forEach { value in
      let selected = draft.interests.contains(value)
      let button = makeChoiceButton(title: value, selected: selected)
      button.addAction(UIAction { [weak self] _ in
        guard let self else { return }
        if draft.interests.contains(value) {
          draft.interests.remove(value)
        } else {
          draft.interests.insert(value)
        }
        render()
      }, for: .touchUpInside)
      contentStack.addArrangedSubview(button)
    }

    addSectionTitle("선호하는 대화 속도")
    addChoices(
      ["천천히 알아가기", "자주 대화하기"],
      selected: draft.conversationStyle
    ) { [weak self] value in
      self?.draft.conversationStyle = value
      self?.render()
    }

    addNotice(
      symbol: "lock.shield",
      text: "선택한 정보는 프로필 설정에서 언제든 수정하거나 삭제할 수 있습니다. 미리보기에서는 서버에 저장하지 않습니다."
    )
  }

  private func addTitle(kicker: String, title: String, body: String) {
    let kickerLabel = makeLabel(kicker, style: .caption1, color: accent, weight: .bold)
    let titleLabel = makeLabel(title, style: .largeTitle, color: primaryText, weight: .bold)
    let bodyLabel = makeLabel(body, style: .body, color: secondaryText, weight: .regular)
    contentStack.addArrangedSubview(kickerLabel)
    contentStack.setCustomSpacing(8, after: kickerLabel)
    contentStack.addArrangedSubview(titleLabel)
    contentStack.setCustomSpacing(12, after: titleLabel)
    contentStack.addArrangedSubview(bodyLabel)
    contentStack.setCustomSpacing(28, after: bodyLabel)
  }

  private func addSectionTitle(_ title: String) {
    let label = makeLabel(title, style: .headline, color: primaryText, weight: .semibold)
    contentStack.addArrangedSubview(label)
    contentStack.setCustomSpacing(8, after: label)
  }

  private func addChoices(_ values: [String], selected: String?, onSelect: @escaping (String) -> Void) {
    values.forEach { value in
      let button = makeChoiceButton(title: value, selected: value == selected)
      button.addAction(UIAction { _ in onSelect(value) }, for: .touchUpInside)
      contentStack.addArrangedSubview(button)
    }
  }

  private func addInfoRow(symbol: String, title: String, body: String) {
    let row = UIStackView()
    row.axis = .horizontal
    row.alignment = .top
    row.spacing = 14
    row.isLayoutMarginsRelativeArrangement = true
    row.layoutMargins = UIEdgeInsets(top: 14, left: 0, bottom: 14, right: 0)

    let icon = UIImageView(image: UIImage(systemName: symbol))
    icon.tintColor = accent
    icon.contentMode = .scaleAspectFit
    icon.widthAnchor.constraint(equalToConstant: 28).isActive = true
    icon.heightAnchor.constraint(equalToConstant: 28).isActive = true
    icon.isAccessibilityElement = false

    let labels = UIStackView()
    labels.axis = .vertical
    labels.spacing = 4
    labels.addArrangedSubview(makeLabel(title, style: .headline, color: primaryText, weight: .semibold))
    labels.addArrangedSubview(makeLabel(body, style: .subheadline, color: secondaryText, weight: .regular))

    row.addArrangedSubview(icon)
    row.addArrangedSubview(labels)
    contentStack.addArrangedSubview(row)
  }

  private func addNotice(symbol: String, text: String) {
    let box = UIStackView()
    box.axis = .horizontal
    box.alignment = .top
    box.spacing = 10
    box.isLayoutMarginsRelativeArrangement = true
    box.layoutMargins = UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14)
    box.backgroundColor = surface.withAlphaComponent(0.72)
    box.layer.cornerRadius = 8

    let icon = UIImageView(image: UIImage(systemName: symbol))
    icon.tintColor = accent
    icon.contentMode = .scaleAspectFit
    icon.widthAnchor.constraint(equalToConstant: 20).isActive = true
    icon.heightAnchor.constraint(equalToConstant: 20).isActive = true
    icon.isAccessibilityElement = false

    box.addArrangedSubview(icon)
    box.addArrangedSubview(makeLabel(text, style: .footnote, color: secondaryText, weight: .regular))
    contentStack.addArrangedSubview(box)
  }

  private func makeLabel(
    _ text: String,
    style: UIFont.TextStyle,
    color: UIColor,
    weight: UIFont.Weight
  ) -> UILabel {
    let label = UILabel()
    let descriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style)
    label.font = UIFont(descriptor: descriptor, size: 0).withWeight(weight)
    label.text = text
    label.textColor = color
    label.numberOfLines = 0
    label.adjustsFontForContentSizeCategory = true
    return label
  }

  private func makeField(
    title: String,
    value: String,
    placeholder: String,
    tag: FieldTag,
    keyboardType: UIKeyboardType,
    textContentType: UITextContentType?
  ) -> UIView {
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 8
    stack.addArrangedSubview(makeLabel(title, style: .subheadline, color: secondaryText, weight: .semibold))

    let field = UITextField()
    field.tag = tag.rawValue
    field.text = value
    field.placeholder = placeholder
    field.attributedPlaceholder = NSAttributedString(
      string: placeholder,
      attributes: [.foregroundColor: DSKitAsset.Color.neutral400.color]
    )
    field.font = .preferredFont(forTextStyle: .body)
    field.adjustsFontForContentSizeCategory = true
    field.textColor = primaryText
    field.tintColor = accent
    field.backgroundColor = surface
    field.layer.cornerRadius = 8
    field.keyboardType = keyboardType
    field.textContentType = textContentType
    field.clearButtonMode = .whileEditing
    field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
    field.leftViewMode = .always
    field.heightAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true
    field.addTarget(self, action: #selector(didChangeText(_:)), for: .editingChanged)
    stack.addArrangedSubview(field)
    return stack
  }

  private func makeChoiceButton(title: String, selected: Bool) -> UIButton {
    var configuration = UIButton.Configuration.filled()
    configuration.title = title
    configuration.image = UIImage(systemName: selected ? "checkmark.circle.fill" : "circle")
    configuration.imagePlacement = .leading
    configuration.imagePadding = 12
    configuration.baseBackgroundColor = selected ? accent : surface
    configuration.baseForegroundColor = selected ? background : primaryText
    configuration.cornerStyle = .small
    configuration.titleLineBreakMode = .byWordWrapping
    configuration.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

    let button = UIButton(configuration: configuration)
    button.contentHorizontalAlignment = .leading
    button.heightAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true
    button.accessibilityTraits = selected ? [.button, .selected] : .button
    return button
  }

  private func makeOutlineButton(title: String, symbol: String) -> UIButton {
    var configuration = UIButton.Configuration.filled()
    configuration.title = title
    configuration.image = UIImage(systemName: symbol)
    configuration.imagePadding = 10
    configuration.baseBackgroundColor = surface
    configuration.baseForegroundColor = primaryText
    configuration.cornerStyle = .small
    configuration.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)
    let button = UIButton(configuration: configuration)
    button.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
    return button
  }

  private func makeAgreementButton(
    title: String,
    selected: Bool,
    action: @escaping () -> Void
  ) -> UIButton {
    let button = makeChoiceButton(title: title, selected: selected)
    button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    return button
  }

  private func makeAgreementRow(
    title: String,
    selected: Bool,
    action: @escaping () -> Void
  ) -> UIView {
    let row = UIStackView()
    row.axis = .horizontal
    row.alignment = .center
    row.spacing = 8

    var checkConfiguration = UIButton.Configuration.plain()
    checkConfiguration.title = title
    checkConfiguration.image = UIImage(systemName: selected ? "checkmark.square.fill" : "square")
    checkConfiguration.imagePadding = 10
    checkConfiguration.baseForegroundColor = selected ? accent : primaryText
    checkConfiguration.titleLineBreakMode = .byWordWrapping
    checkConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 13, leading: 0, bottom: 13, trailing: 8)
    let checkButton = UIButton(configuration: checkConfiguration)
    checkButton.contentHorizontalAlignment = .leading
    checkButton.accessibilityTraits = selected ? [.button, .selected] : .button
    checkButton.addAction(UIAction { _ in action() }, for: .touchUpInside)

    var detailConfiguration = UIButton.Configuration.plain()
    detailConfiguration.title = "보기"
    detailConfiguration.baseForegroundColor = secondaryText
    detailConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 0)
    let detailButton = UIButton(configuration: detailConfiguration)
    detailButton.accessibilityLabel = "\(title) 전문 보기"
    detailButton.addTarget(self, action: #selector(didTapAgreementDetail), for: .touchUpInside)

    row.addArrangedSubview(checkButton)
    row.addArrangedSubview(detailButton)
    checkButton.setContentHuggingPriority(.defaultLow, for: .horizontal)
    detailButton.setContentHuggingPriority(.required, for: .horizontal)
    return row
  }

  private var formattedBirthday: String {
    guard let birthday = draft.birthday else { return "생년월일 선택" }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ko_KR")
    formatter.dateFormat = "yyyy년 M월 d일 확인됨"
    return formatter.string(from: birthday)
  }

  private var isNicknameValid: Bool {
    let value = draft.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
    guard (2...10).contains(value.count) else { return false }
    let blockedPatterns = ["http://", "https://", "@"]
    guard blockedPatterns.contains(where: value.localizedCaseInsensitiveContains) == false else { return false }
    return value.range(of: #"\d{5,}"#, options: .regularExpression) == nil
  }

  private func updateCTA() {
    let title: String
    let enabled: Bool

    switch step {
    case .intro:
      title = "시작하기"
      enabled = true
    case .phone:
      title = isVerificationCodeSent ? "인증하고 계속" : "인증번호 받기"
      enabled = isVerificationCodeSent
        ? draft.verificationCode.count == 6
        : draft.phone.count == 11 && draft.phone.hasPrefix("010")
    case .agreements:
      title = "동의하고 계속"
      enabled = draft.requiredAgreements.count == requiredAgreementKeys.count
    case .nickname:
      title = "다음"
      enabled = isNicknameValid
    case .basics:
      title = "다음"
      enabled = draft.birthday != nil && draft.gender != nil
    case .preference:
      title = "다음"
      enabled = draft.preferredGender != nil
    case .photo:
      title = "다음"
      enabled = draft.profileImage != nil
    case .region:
      title = "가입 완료하기"
      enabled = draft.region != nil
    case .complete:
      title = "추천 시작하기"
      enabled = true
    case .optionalProfile:
      title = "선택 내용 저장"
      enabled = true
    }

    nextButton.configuration?.title = title
    nextButton.isEnabled = enabled
    nextButton.alpha = enabled ? 1 : 0.38
  }

  @objc private func didChangeText(_ sender: UITextField) {
    switch FieldTag(rawValue: sender.tag) {
    case .phone:
      let digits = sender.text?.filter(\.isNumber).prefix(11) ?? ""
      draft.phone = String(digits)
      if sender.text != draft.phone { sender.text = draft.phone }
    case .verificationCode:
      let digits = sender.text?.filter(\.isNumber).prefix(6) ?? ""
      draft.verificationCode = String(digits)
      if sender.text != draft.verificationCode { sender.text = draft.verificationCode }
    case .nickname:
      draft.nickname = String((sender.text ?? "").prefix(10))
      if sender.text != draft.nickname { sender.text = draft.nickname }
    case .none:
      break
    }
    updateCTA()
  }

  @objc private func didChangeBirthday(_ sender: UIDatePicker) {
    draft.birthday = sender.date
    updateCTA()
  }

  @objc private func didTapAgreementDetail() {
    let alert = UIAlertController(
      title: "약관 전문 연결 전",
      message: "승인된 버전의 약관 전문이 준비되면 이 화면에 연결됩니다. 미리보기에서는 동의 분리와 이동만 확인합니다.",
      preferredStyle: .alert
    )
    alert.addAction(UIAlertAction(title: "확인", style: .default))
    present(alert, animated: true)
  }

  @objc private func didTapPhoto() {
    var configuration = PHPickerConfiguration(photoLibrary: .shared())
    configuration.filter = .images
    configuration.selectionLimit = 1
    let picker = PHPickerViewController(configuration: configuration)
    picker.delegate = self
    present(picker, animated: true)
  }

  @objc private func didTapBack() {
    if step == .phone, isVerificationCodeSent {
      isVerificationCodeSent = false
      draft.verificationCode = ""
      render()
      return
    }
    guard let previous = Step(rawValue: step.rawValue - 1) else { return }
    step = previous
    render()
  }

  @objc private func didTapNext() {
    guard nextButton.isEnabled else { return }

    if step == .complete {
      showMessage(title: "추천 미리보기 준비 완료", message: "실제 계정이나 사용자 데이터는 생성되지 않았습니다.")
      return
    }

    if step == .optionalProfile {
      showMessage(title: "선택 프로필 미리보기 저장", message: "화면 상태만 반영했으며 서버에는 저장하지 않았습니다.")
      return
    }

    if step == .phone, isVerificationCodeSent == false {
      isVerificationCodeSent = true
      render()
      return
    }

    if step == .phone, draft.verificationCode != "123456" {
      showMessage(title: "인증번호를 확인해주세요", message: "미리보기 인증번호는 123456입니다.")
      return
    }

    guard let next = Step(rawValue: step.rawValue + 1) else {
      showMessage(title: "미리보기 완료", message: "실제 계정이나 사용자 데이터는 생성되지 않았습니다.")
      return
    }
    step = next
    render()
  }

  @objc private func didTapProfileCompletion() {
    if step == .complete {
      step = .optionalProfile
      render()
      return
    }

    showMessage(title: "추천 미리보기 준비 완료", message: "선택 프로필은 나중에 설정에서 다시 추가할 수 있습니다.")
  }

  private func showMessage(title: String, message: String) {
    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "확인", style: .default))
    present(alert, animated: true)
  }
}

extension SignUpFlowPreviewViewController: PHPickerViewControllerDelegate {
  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
    provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
      guard let image = object as? UIImage else { return }
      DispatchQueue.main.async {
        self?.draft.profileImage = image
        self?.render()
      }
    }
  }
}

private extension UIFont {
  func withWeight(_ weight: UIFont.Weight) -> UIFont {
    let traits = [UIFontDescriptor.TraitKey.weight: weight]
    return UIFont(descriptor: fontDescriptor.addingAttributes([.traits: traits]), size: pointSize)
  }
}
