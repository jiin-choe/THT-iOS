//
//  SignUpCoordinator.swift
//  SignUpInterface
//
//  Created by Kanghos on 2023/12/06.
//

import Foundation
import UIKit

import Core
import SignUpInterface
import AuthInterface
import DSKit
import Domain
import RxSwift

protocol SignUpCoordinatingActionDelegate: AnyObject {
  func invoke(_ action: SignUpCoordinatingAction, _ pendingUser: PendingUser)
}

public final class SignUpCoordinator: BaseCoordinator, SignUpCoordinating {
  @Injected var useCase: SignUpUseCaseInterface
  @Injected var locationUseCase: LocationUseCaseInterface
  @Injected var analytics: ProductAnalytics

  private let disposeBag = DisposeBag()
  private var flowMode: SignUpFlowMode = .legacy
  private var syntheticBootstrapPhotoIDs: [String] = []
  private var isShortSignupPhotoPreparationInFlight = false
  private var isShortSignupSubmissionInFlight = false
  private var isRoutingResumedDraft = false
  private weak var shortSignupLoadingView: SyntheticShortSignupLoadingView?
  private weak var shortSignupRecoveryViewController: UIViewController?

  public func start(_ user: PendingUser) {
    start(user, phoneVerificationToken: nil)
  }

  public func start(_ user: PendingUser, phoneVerificationToken: String?) {
    flowMode = SignUpFlowMode.resolve(
      phoneVerificationToken: phoneVerificationToken,
      syntheticShortPreviewEnabled: Self.syntheticShortPreviewEnabled
    )
    syntheticBootstrapPhotoIDs = []

    let resumeResult = resumableUser(from: user)
    let resumedUser = resumeResult.user

    if flowMode.isSyntheticShort {
      let step = nextIncompleteShortStep(for: resumedUser)
      isRoutingResumedDraft = resumeResult.didResume && step != .policy
      if isRoutingResumedDraft {
        analytics.track(.signupResumed(step.rawValue))
      }
      routeShort(to: step, user: resumedUser)
      isRoutingResumedDraft = false
      return
    }

    let step = nextIncompleteStep(for: resumedUser)

    if resumeResult.didResume, step != .email {
      analytics.track(.signupResumed(step.rawValue))
    }

    route(to: step, user: resumedUser)
  }

  public weak var delegate: SignUpCoordinatorDelegate?
  public var finishFlow: ((FinishSignUpOption) -> Void)?

  public func locationFlow(user: PendingUser) {
    trackStepViewed(.location)
    let viewModel = LocationInputViewModel(useCase: useCase, locationUseCase: locationUseCase, pendingUser: user)
    viewModel.delegate = self
    let viewController = LocationInputViewController(viewModel: viewModel)
    self.viewControllable.pushViewController(viewController, animated: true)
  }

  public func syntheticCoarseRegionFlow(
    user: PendingUser,
    onSelect: @escaping (PendingUser) -> Void
  ) {
    trackStepViewed(.location)
    let viewController = CoarseRegionPickerViewController(
      options: PreviewCoarseRegionCatalog.options,
      progress: ShortSignUpProgressStep.region.progress
    )
    viewController.onSelect = { [weak self] option in
      guard let self else { return }
      var updatedUser = user
      updatedUser.address = option.shortSignupLocation
      self.useCase.savePendingUser(updatedUser)
      self.trackStepCompleted(.location)
      onSelect(updatedUser)
    }
    self.viewControllable.pushViewController(viewController, animated: true)
  }

  public func emailFlow(user: PendingUser) {
    trackStepViewed(.email)
    let viewModel = EmailInputViewModel(useCase: useCase, pendingUser: user)
    viewModel.delegate = self

    let viewController = EmailInputViewController (viewModel: viewModel)

    self.viewControllable.pushViewController(viewController, animated: true)
  }

  public func nicknameFlow(user: PendingUser) {
    trackStepViewed(.nickname)
    let viewModel = NicknameInputViewModel(useCase: useCase, pendingUser: user)
    viewModel.delegate = self

    let viewController = NicknameInputViewController(
      viewModel: viewModel,
      progress: signupProgress(
        short: .nickname,
        legacy: SignUpProgressStep.nickname
      ),
      requiredProgressStep: shortProgressStep(.nickname),
      showsResumeNotice: isRoutingResumedDraft
    )
    self.viewControllable.pushViewController(viewController, animated: true)
  }

  public func policyFlow(user: PendingUser) {
    trackStepViewed(.policy)
    let viewModel = PolicyAgreementViewModel(useCase: useCase, pendingUser: user)
    viewModel.delegate = self

    let viewController = PolicyAgreementViewController(
      viewModel: viewModel,
      progress: flowMode.isSyntheticShort ? nil : SignUpProgressStep.policy
    )

    self.viewControllable.pushViewController(viewController, animated: true)
  }

  public func genderPickerFlow(user: PendingUser) {
    trackStepViewed(.gender)
    let vm = GenderPickerViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = GenderPickerViewController(
      viewModel: vm,
      progress: signupProgress(
        short: .identity,
        legacy: SignUpProgressStep.gender
      ),
      requiredProgressStep: shortProgressStep(.identity),
      showsResumeNotice: isRoutingResumedDraft
    )

    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func preferGenderPickerFlow(user: PendingUser) {
    trackStepViewed(.preferGender)
    let vm = PreferGenderPickerViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = PreferGenderPickerViewController(
      viewModel: vm,
      progress: signupProgress(
        short: .preference,
        legacy: SignUpProgressStep.preferGender
      ),
      requiredProgressStep: shortProgressStep(.preference),
      showsResumeNotice: isRoutingResumedDraft
    )

    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func photoFlow(user: PendingUser) {
    trackStepViewed(.photo)
    let vm = PhotoInputViewModel(
      useCase: useCase,
      pendingUser: user,
      requiredPhotoCount: 2
    )
    presentPhotoFlow(
      viewModel: vm,
      progress: SignUpProgressStep.photo,
      requiredProgressStep: nil
    ) { [weak self] user in
      self?.heightFlow(user: user)
    }
  }

  private func shortPhotoFlow(user: PendingUser) {
    trackStepViewed(.photo)
    let vm = PhotoInputViewModel(
      useCase: useCase,
      pendingUser: user,
      requiredPhotoCount: 1
    )
    presentPhotoFlow(
      viewModel: vm,
      progress: ShortSignUpProgressStep.photo.progress,
      requiredProgressStep: .photo,
      showsResumeNotice: isRoutingResumedDraft
    ) { [weak self] user in
      self?.prepareShortSignupPhotos(user: user)
    }
  }

  private func presentPhotoFlow(
    viewModel vm: PhotoInputViewModel,
    progress: CGFloat,
    requiredProgressStep: ShortSignUpProgressStep?,
    showsResumeNotice: Bool = false,
    onNext: @escaping (PendingUser) -> Void
  ) {
    let picker = PHPickerControllable()
    vm.onFetchPhoto = { [weak self] handler in
      picker.handelr = handler
      self?.viewControllable.present(picker, animated: true)
    }
    vm.onPhotoEdit = { [weak self] handler in
      let alert = TFAlertBuilder.makePhotoEditAlert(handler)
      alert.modalTransitionStyle = .crossDissolve
      self?.viewControllable.present(alert, animated: true)
    }
    vm.onNext = onNext
    let vc = PhotoInputViewController(
      viewModel: vm,
      progress: progress,
      requiredProgressStep: requiredProgressStep,
      showsResumeNotice: showsResumeNotice
    )
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func heightFlow(user: PendingUser) {
    trackStepViewed(.height)
    let vm = HeightPickerViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = HeightPickerViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func interestFlow(user: PendingUser) {
    trackStepViewed(.interest)
    let vm = InterestPickerVM(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = InterestPickerViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func drinkAndSmokeFlow(user: PendingUser) {
    trackStepViewed(.alcoholTobacco)
    let vm = AlcoholTobaccoPickerViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self

    let vc = AlcoholTobaccoPickerViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func religionFlow(user: PendingUser) {
    trackStepViewed(.religion)
    let vm = ReligionPickerViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = ReligionPickerViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func introduceFlow(user: PendingUser) {
    trackStepViewed(.introduction)
    let vm = IntroduceInputViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self

    let vc = IntroduceInputViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func blockUserFlow(user: PendingUser) {
    trackStepViewed(.hideFriends)
    let vm = UserContactViewModel(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = UserContactViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func signUpCompleteFlow(user: PendingUser) {
    trackStepViewed(.complete)
    let vm = SignUpCompleteViewModel(useCase: useCase, pendingUser: user)

    vm.onNext = { [weak self] in
      self?.finishFlow?(.complete)
    }
    let vc = SignUpCompleteViewController(viewModel: vm)

    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func idealTypeFlow(user: PendingUser) {
    trackStepViewed(.idealType)
    let vm = IdealTypePickerVM(useCase: useCase, pendingUser: user)
    vm.delegate = self
    let vc = IdealTypePickerViewController(viewModel: vm)
    self.viewControllable.pushViewController(vc, animated: true)
  }
  
  func webViewFlow(listener: WebViewDelegate) {
    let vc = PostCodeWebViewController()
    vc.delegate = listener
    vc.modalPresentationStyle = .overFullScreen
    self.viewControllable.present(vc, animated: true)
  }

  private func agreementWebViewFlow(title: String, url: URL) {
    let vc = SignupAgreementDocumentViewController(title: title, url: url)
    let nav = NavigationViewControllable(rootViewControllable: vc)
    self.viewControllable.present(nav, animated: true)
  }
}


extension SignUpCoordinator: SignUpCoordinatingActionDelegate {
  func invoke(_ action: SignUpCoordinatingAction, _ pendingUser: PendingUser) {
    switch action {
    case .loginType:
      break
    case .backAtEmail:
      self.finishFlow?(.back)
    case .nextAtEmail:
      trackStepCompleted(.email)
      policyFlow(user: pendingUser)
    case .nextAtPolicy:
      trackStepCompleted(.policy)
      nicknameFlow(user: pendingUser)
    case .nextAtNickname:
      trackStepCompleted(.nickname)
      genderPickerFlow(user: pendingUser)
    case let .birthdayTap(birthDay, listener):
      pickerBottomSheetFlow(.date(date: birthDay), listener: listener)
    case .nextAtGender:
      trackStepCompleted(.gender)
      preferGenderPickerFlow(user: pendingUser)
    case .nextAtPreferGender:
      trackStepCompleted(.preferGender)
      if flowMode.isSyntheticShort {
        shortPhotoFlow(user: pendingUser)
      } else {
        photoFlow(user: pendingUser)
      }
    case .photoCellTap:
//      photoPickerFlow(handler: handler)
      break
    case .nextAtPhoto:
      trackStepCompleted(.photo)
      if flowMode.isSyntheticShort {
        prepareShortSignupPhotos(user: pendingUser)
      } else {
        heightFlow(user: pendingUser)
      }

    case let .heightLabelTap(height, listener):
      singlePickerBottomSheetFlow(.text(text: String(height)), listener: listener)

    case .nextAtHeight:
      trackStepCompleted(.height)
      drinkAndSmokeFlow(user: pendingUser)

    case .nextAtAlcoholTobacco:
      trackStepCompleted(.alcoholTobacco)
      religionFlow(user: pendingUser)

    case .nextAtReligion:
      trackStepCompleted(.religion)
      interestFlow(user: pendingUser)
    case .nextAtInterest:
      trackStepCompleted(.interest)
      idealTypeFlow(user: pendingUser)

    case .nextAtIdealType:
      trackStepCompleted(.idealType)
      introduceFlow(user: pendingUser)
    case .nextAtIntroduce:
      trackStepCompleted(.introduction)
      locationFlow(user: pendingUser)
    case let .webViewTap(listener):
      webViewFlow(listener: listener)
    case .nextAtLocation:
      trackStepCompleted(.location)
      blockUserFlow(user: pendingUser)
    case .nextAtHideFriends:
      trackStepCompleted(.hideFriends)
      signUpCompleteFlow(user: pendingUser)
    case .nextAtSignUpComplete:
      trackStepCompleted(.complete)
      finishFlow?(.complete)
    case let .agreementWebView(title, url):
      agreementWebViewFlow(title: title, url: url)

    case let .photoEditOrDeleteAlert(listener):
      showTopBottomAlert(listener)
    }
  }
}

private extension SignUpCoordinator {
  enum SignUpStep: String {
    case email
    case policy
    case nickname
    case gender
    case preferGender = "prefer_gender"
    case photo
    case height
    case alcoholTobacco = "alcohol_tobacco"
    case religion
    case interest
    case idealType = "ideal_type"
    case introduction
    case location
    case hideFriends = "hide_friends"
    case complete
  }

  static var syntheticShortPreviewEnabled: Bool {
#if DEBUG
    ProcessInfo.processInfo.arguments.contains("--qa-short-signup")
#else
    false
#endif
  }

  func signupProgress(
    short step: ShortSignUpProgressStep,
    legacy: CGFloat
  ) -> CGFloat {
    flowMode.isSyntheticShort ? step.progress : legacy
  }

  func shortProgressStep(_ step: ShortSignUpProgressStep) -> ShortSignUpProgressStep? {
    flowMode.isSyntheticShort ? step : nil
  }

  func trackStepViewed(_ step: SignUpStep) {
    analytics.track(.signupStepViewed(step.rawValue))
  }

  func trackStepCompleted(_ step: SignUpStep) {
    analytics.track(.signupStepCompleted(step.rawValue))
  }

  func route(to step: SignUpStep, user: PendingUser) {
    switch step {
    case .email:
      emailFlow(user: user)
    case .policy:
      policyFlow(user: user)
    case .nickname:
      nicknameFlow(user: user)
    case .gender:
      genderPickerFlow(user: user)
    case .preferGender:
      preferGenderPickerFlow(user: user)
    case .photo:
      photoFlow(user: user)
    case .height:
      heightFlow(user: user)
    case .alcoholTobacco:
      drinkAndSmokeFlow(user: user)
    case .religion:
      religionFlow(user: user)
    case .interest:
      interestFlow(user: user)
    case .idealType:
      idealTypeFlow(user: user)
    case .introduction:
      introduceFlow(user: user)
    case .location:
      locationFlow(user: user)
    case .hideFriends:
      blockUserFlow(user: user)
    case .complete:
      signUpCompleteFlow(user: user)
    }
  }

  func routeShort(to step: SignUpStep, user: PendingUser) {
    switch step {
    case .policy:
      policyFlow(user: user)
    case .nickname:
      nicknameFlow(user: user)
    case .gender:
      genderPickerFlow(user: user)
    case .preferGender:
      preferGenderPickerFlow(user: user)
    case .photo:
      shortPhotoFlow(user: user)
    default:
      policyFlow(user: user)
    }
  }

  func resumableUser(from user: PendingUser) -> (user: PendingUser, didResume: Bool) {
    guard let savedUser = useCase.fetchPendingUser(), savedUser.phoneNumber == user.phoneNumber else {
      useCase.savePendingUser(user)
      return (user, false)
    }

    let merged = SignupDraftResumePolicy.merge(current: user, saved: savedUser)
    useCase.savePendingUser(merged)
    return (merged, true)
  }

  func nextIncompleteStep(for user: PendingUser) -> SignUpStep {
    if user.email?.isEmpty != false {
      return .email
    }
    if user.userAgreements.isEmpty {
      return .policy
    }
    if user.name?.isEmpty != false {
      return .nickname
    }
    if user.birthday?.isEmpty != false || user.gender == nil {
      return .gender
    }
    if user.preferGender == nil {
      return .preferGender
    }
    if user.photos.count < 2 {
      return .photo
    }
    if user.tall == nil {
      return .height
    }
    if user.smoking == nil || user.drinking == nil {
      return .alcoholTobacco
    }
    if user.religion == nil {
      return .religion
    }
    if user.interestsList.count < 3 {
      return .interest
    }
    if user.idealTypeList.count < 3 {
      return .idealType
    }
    if user.introduction?.isEmpty != false {
      return .introduction
    }
    if user.address == nil {
      return .location
    }
    return .hideFriends
  }

  func nextIncompleteShortStep(for user: PendingUser) -> SignUpStep {
    if ShortSignupProgressPolicy.hasCompleteAgreementEvidence(user) == false {
      return .policy
    }
    if user.name?.isEmpty != false {
      return .nickname
    }
    if user.birthday?.isEmpty != false || user.gender == nil {
      return .gender
    }
    if user.preferGender == nil {
      return .preferGender
    }
    return .photo
  }

  func prepareShortSignupPhotos(user: PendingUser) {
    guard case let .syntheticShort(phoneVerificationToken) = flowMode else {
      showShortSignupToast("전화번호 확인 정보가 없어 다시 인증이 필요해요.")
      return
    }
    guard ShortSignupPhotoRecoveryPolicy.canStartPreparation(
      isInFlight: isShortSignupPhotoPreparationInFlight
    ) else { return }

    isShortSignupPhotoPreparationInFlight = true
    showShortSignupLoading(message: "사진을 안전하게 준비하고 있어요.")
    useCase.fetchUserPhotos(key: user.phoneNumber, fileNames: user.photos)
      .flatMap { [useCase = useCase] images in
        useCase.prepareSyntheticSignupPhotoBootstrap(
          phoneNumber: user.phoneNumber,
          phoneVerificationToken: phoneVerificationToken,
          images: images
        )
      }
      .observe(on: MainScheduler.instance)
      .subscribe(with: self) { owner, bootstrapIDs in
        owner.isShortSignupPhotoPreparationInFlight = false
        owner.hideShortSignupLoading()
        owner.syntheticBootstrapPhotoIDs = bootstrapIDs
        owner.trackStepCompleted(.photo)
        owner.syntheticCoarseRegionFlow(user: user) { [weak owner] updatedUser in
          owner?.submitShortSignup(user: updatedUser)
        }
      } onFailure: { owner, error in
        owner.isShortSignupPhotoPreparationInFlight = false
        owner.hideShortSignupLoading()
        owner.handleShortSignupFailure(
          error,
          user: user,
          fallbackStep: "photo",
          fallbackReason: "photo_bootstrap_failed"
        )
      }
      .disposed(by: disposeBag)
  }

  func showShortSignupPhotoRecovery(user: PendingUser) {
    guard shortSignupRecoveryViewController?.presentingViewController == nil else { return }

    let viewController = ShortSignupSubmissionRecoveryViewController(
      title: ShortSignupPhotoRecoveryPolicy.title,
      message: ShortSignupPhotoRecoveryPolicy.message,
      retryTitle: ShortSignupPhotoRecoveryPolicy.retryTitle,
      reviewTitle: ShortSignupPhotoRecoveryPolicy.reviewTitle
    )
    viewController.onRetry = { [weak self, weak viewController] in
      viewController?.dismiss(animated: true) {
        self?.prepareShortSignupPhotos(user: user)
      }
    }
    viewController.onReview = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    shortSignupRecoveryViewController = viewController
    activeViewController.present(viewController, animated: true)
  }

  func submitShortSignup(user: PendingUser) {
    guard case let .syntheticShort(phoneVerificationToken) = flowMode,
          syntheticBootstrapPhotoIDs.isEmpty == false else {
      showShortSignupToast("가입 준비 정보가 만료되었어요. 사진 단계부터 다시 진행해주세요.")
      return
    }
    guard ShortSignupSubmissionRecoveryPolicy.canStartSubmission(
      isInFlight: isShortSignupSubmissionInFlight
    ) else { return }

    isShortSignupSubmissionInFlight = true
    showShortSignupLoading(message: "필수 정보를 확인하고 있어요.")
    useCase.signUpShort(
      user,
      phoneVerificationToken: phoneVerificationToken,
      profilePhotoBootstrapIds: syntheticBootstrapPhotoIDs
    )
    .observe(on: MainScheduler.instance)
    .subscribe(with: self) { owner, _ in
      owner.isShortSignupSubmissionInFlight = false
      owner.hideShortSignupLoading()
      owner.syntheticBootstrapPhotoIDs = []
      owner.useCase.removePendingUser()
      owner.signUpCompleteFlow(user: user)
    } onFailure: { owner, error in
      owner.isShortSignupSubmissionInFlight = false
      owner.hideShortSignupLoading()
      owner.handleShortSignupFailure(
        error,
        user: user,
        fallbackStep: "complete",
        fallbackReason: "short_signup_failed"
      )
    }
    .disposed(by: disposeBag)
  }

  func showShortSignupSubmissionRecovery(user: PendingUser) {
    guard shortSignupRecoveryViewController?.presentingViewController == nil else { return }

    let viewController = ShortSignupSubmissionRecoveryViewController()
    viewController.onRetry = { [weak self, weak viewController] in
      viewController?.dismiss(animated: true) {
        self?.submitShortSignup(user: user)
      }
    }
    viewController.onReview = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    shortSignupRecoveryViewController = viewController
    activeViewController.present(viewController, animated: true)
  }

  func handleShortSignupFailure(
    _ error: Error,
    user: PendingUser,
    fallbackStep: String,
    fallbackReason: String
  ) {
    if case SignUpError.phoneVerificationRequired = error {
      analytics.track(.signupStepError(
        step: fallbackStep,
        reason: "phone_verification_required"
      ))
      syntheticBootstrapPhotoIDs = []
      useCase.savePendingUser(user)
      showShortSignupReauthentication(user: user)
      return
    }

    analytics.track(.signupStepError(step: fallbackStep, reason: fallbackReason))
    if fallbackStep == "photo" {
      showShortSignupPhotoRecovery(user: user)
    } else {
      showShortSignupSubmissionRecovery(user: user)
    }
  }

  func showShortSignupReauthentication(user: PendingUser) {
    guard shortSignupRecoveryViewController?.presentingViewController == nil else { return }

    let viewController = ShortSignupSubmissionRecoveryViewController(
      title: ShortSignupReauthenticationPolicy.title,
      message: ShortSignupReauthenticationPolicy.message,
      retryTitle: ShortSignupReauthenticationPolicy.reauthenticateTitle,
      reviewTitle: ShortSignupReauthenticationPolicy.reviewTitle
    )
    viewController.onRetry = { [weak self, weak viewController] in
      viewController?.dismiss(animated: true) {
        self?.finishFlow?(.reauthenticatePhone(phoneNumber: user.phoneNumber))
      }
    }
    viewController.onReview = { [weak viewController] in
      viewController?.dismiss(animated: true)
    }
    shortSignupRecoveryViewController = viewController
    activeViewController.present(viewController, animated: true)
  }

  func showShortSignupLoading(message: String) {
    hideShortSignupLoading()
    let loadingView = SyntheticShortSignupLoadingView(message: message)
    loadingView.translatesAutoresizingMaskIntoConstraints = false
    let container = activeViewController.view ?? viewControllable.uiController.view!
    container.addSubview(loadingView)
    NSLayoutConstraint.activate([
      loadingView.topAnchor.constraint(equalTo: container.topAnchor),
      loadingView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
      loadingView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
      loadingView.bottomAnchor.constraint(equalTo: container.bottomAnchor)
    ])
    shortSignupLoadingView = loadingView
  }

  func hideShortSignupLoading() {
    shortSignupLoadingView?.removeFromSuperview()
    shortSignupLoadingView = nil
  }

  func showShortSignupToast(_ message: String) {
    Task { @MainActor in
      TFToast.shared.show(message: message)
    }
  }

  var activeViewController: UIViewController {
    if let navigation = viewControllable.uiController as? UINavigationController,
       let top = navigation.topViewController {
      return top
    }
    return viewControllable.uiController
  }
}

enum SignupDraftResumePolicy {
  static let notice = "이전에 입력한 내용을 불러왔어요. 이어서 가입할 수 있어요."

  static func merge(current: PendingUser, saved: PendingUser) -> PendingUser {
    guard current.phoneNumber == saved.phoneNumber else { return current }

    var merged = current
    merged.name = current.name.nonEmpty ?? saved.name
    merged.birthday = current.birthday.nonEmpty ?? saved.birthday
    merged.introduction = current.introduction.nonEmpty ?? saved.introduction
    merged.address = current.address ?? saved.address
    merged.email = current.email.nonEmpty ?? saved.email
    merged.gender = current.gender ?? saved.gender
    merged.preferGender = current.preferGender ?? saved.preferGender
    merged.tall = current.tall ?? saved.tall
    merged.smoking = current.smoking ?? saved.smoking
    merged.drinking = current.drinking ?? saved.drinking
    merged.religion = current.religion ?? saved.religion
    merged.idealTypeList = current.idealTypeList.isEmpty ? saved.idealTypeList : current.idealTypeList
    merged.interestsList = current.interestsList.isEmpty ? saved.interestsList : current.interestsList
    merged.photos = current.photos.isEmpty ? saved.photos : current.photos
    merged.userAgreements = current.userAgreements.isEmpty ? saved.userAgreements : current.userAgreements
    if current.agreementEvidence?.isEmpty ?? true {
      merged.agreementEvidence = saved.agreementEvidence
    }
    return merged
  }
}

private extension Optional where Wrapped == String {
  var nonEmpty: String? {
    guard let value = self, value.isEmpty == false else { return nil }
    return value
  }
}

extension SignUpCoordinator {
  public func showTopBottomAlert(_ listener: TopBottomAlertListener) {
    let alert = TFAlertBuilder.makePhotoEditOrDeleteAlert(listener: listener)
    alert.modalTransitionStyle = .crossDissolve
    self.viewControllable.present(alert, animated: true)
  }
}

extension SignUpCoordinator: BottomSheetActionDelegate {
  public func sheetInvoke(_ action: BottomSheetViewAction) {
    if case .onDismiss = action {
      self.viewControllable.uiController.dismiss(animated: true)
    }
  }
}
