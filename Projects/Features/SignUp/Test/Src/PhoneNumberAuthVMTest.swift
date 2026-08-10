import XCTest

import RxCocoa
import RxSwift

import AuthInterface
import Domain

@testable import Auth

final class PhoneNumberAuthVMTest: XCTestCase {
  private var disposeBag: DisposeBag!

  override func setUp() {
    super.setUp()
    disposeBag = DisposeBag()
  }

  func testServerVerifiedCodeReturnsProofOnlyAfterAnimationCompletes() {
    let useCase = AuthUseCaseStub()
    let viewModel = PhoneNumberAuthVM(phoneNumber: "01000000000", useCase: useCase)
    let trigger = PublishRelay<Void>()
    let code = PublishRelay<String>()
    let animation = PublishRelay<Void>()
    let verified = expectation(description: "server verification succeeds")
    let completed = expectation(description: "verified phone is forwarded")
    var received: VerifiedPhoneNumber?

    viewModel.onSuccess = {
      received = $0
      completed.fulfill()
    }
    let output = viewModel.transform(input: .init(
      trigger: trigger.asSignal(),
      codeInput: code.asDriver(onErrorJustReturn: ""),
      finishAnimationTrigger: animation.asSignal()
    ))
    output.isCertificated
      .filter { $0 }
      .take(1)
      .subscribe(onNext: { _ in verified.fulfill() })
      .disposed(by: disposeBag)

    trigger.accept(())
    code.accept("123456")
    wait(for: [verified], timeout: 2)
    XCTAssertNil(received)

    animation.accept(())
    wait(for: [completed], timeout: 1)
    XCTAssertEqual(received?.phoneNumber, "01000000000")
    XCTAssertEqual(received?.verificationToken, "synthetic-proof-from-server")
    XCTAssertEqual(useCase.verifiedChallengeIds, ["synthetic-challenge"])
  }

  func testRejectedCodeDoesNotCreateVerifiedPhone() {
    let useCase = AuthUseCaseStub()
    let viewModel = PhoneNumberAuthVM(phoneNumber: "01000000000", useCase: useCase)
    let trigger = PublishRelay<Void>()
    let code = PublishRelay<String>()
    let animation = PublishRelay<Void>()
    let rejected = expectation(description: "server verification rejects code")
    var didComplete = false

    viewModel.onSuccess = { _ in didComplete = true }
    let output = viewModel.transform(input: .init(
      trigger: trigger.asSignal(),
      codeInput: code.asDriver(onErrorJustReturn: ""),
      finishAnimationTrigger: animation.asSignal()
    ))
    output.isCertificated
      .filter { $0 == false }
      .take(1)
      .subscribe(onNext: { _ in rejected.fulfill() })
      .disposed(by: disposeBag)

    trigger.accept(())
    code.accept("000000")
    wait(for: [rejected], timeout: 2)
    animation.accept(())
    XCTAssertFalse(didComplete)
  }

  func testDescriptionMasksPhoneNumber() {
    let viewModel = PhoneNumberAuthVM(
      phoneNumber: "01000000000",
      useCase: AuthUseCaseStub()
    )
    let output = viewModel.transform(input: .init(
      trigger: Signal.empty(),
      codeInput: Driver.empty(),
      finishAnimationTrigger: Signal.empty()
    ))
    var description: String?
    output.description
      .subscribe(onNext: { description = $0 })
      .disposed(by: disposeBag)

    XCTAssertEqual(description, "010-****-0000으로\n전송된 코드를 입력해 주세요.")
    XCTAssertFalse(description?.contains("01000000000") == true)
  }

  func testSyntheticPreviewNeverCallsAuthenticationUseCase() {
    let useCase = AuthUseCaseStub()
    let viewModel = PhoneNumberAuthVM(
      phoneNumber: "01000000000",
      useCase: useCase,
      previewMode: .synthetic
    )
    let trigger = PublishRelay<Void>()
    let code = PublishRelay<String>()
    let verified = expectation(description: "synthetic preview verifies locally")
    let output = viewModel.transform(input: .init(
      trigger: trigger.asSignal(),
      codeInput: code.asDriver(onErrorJustReturn: ""),
      finishAnimationTrigger: Signal.empty()
    ))
    output.isCertificated
      .filter { $0 }
      .take(1)
      .subscribe(onNext: { _ in verified.fulfill() })
      .disposed(by: disposeBag)

    trigger.accept(())
    code.accept("123456")
    wait(for: [verified], timeout: 2)

    XCTAssertTrue(useCase.createdPhoneNumbers.isEmpty)
    XCTAssertTrue(useCase.verifiedChallengeIds.isEmpty)
  }

  func testVerifiedPhoneRoutesNewAccountWithSameProof() throws {
    let repository = AuthRepositoryStub(isSignUp: false)
    let tokenService = TokenServiceStub()
    let useCase = AuthUseCase(
      authRepository: repository,
      tokenService: tokenService,
      socialService: SocialLoginRepositoryStub()
    )
    let verifiedPhone = try XCTUnwrap(VerifiedPhoneNumber(
      phoneNumber: "01000000000",
      verificationToken: "synthetic-proof-from-server"
    ))
    let routed = expectation(description: "new account is routed to signup")

    useCase.authenticate(.verifiedPhone(verifiedPhone))
      .subscribe(onSuccess: { navigation in
        guard case let .verifiedPhoneSignUp(user, verificationToken) = navigation else {
          return XCTFail("Expected verified phone signup navigation")
        }
        XCTAssertEqual(user.phoneNumber, verifiedPhone.phoneNumber)
        XCTAssertEqual(verificationToken, verifiedPhone.verificationToken)
        routed.fulfill()
      })
      .disposed(by: disposeBag)

    wait(for: [routed], timeout: 1)
    XCTAssertEqual(repository.accountStatusPhones, [verifiedPhone])
    XCTAssertTrue(tokenService.secureLoginPhones.isEmpty)
  }

  func testVerifiedPhoneUsesProofBoundLoginForExistingAccount() throws {
    let repository = AuthRepositoryStub(isSignUp: true)
    let tokenService = TokenServiceStub()
    let useCase = AuthUseCase(
      authRepository: repository,
      tokenService: tokenService,
      socialService: SocialLoginRepositoryStub()
    )
    let verifiedPhone = try XCTUnwrap(VerifiedPhoneNumber(
      phoneNumber: "01000000000",
      verificationToken: "synthetic-proof-from-server"
    ))
    let routed = expectation(description: "existing account is routed to main")

    useCase.authenticate(.verifiedPhone(verifiedPhone))
      .subscribe(onSuccess: { navigation in
        guard case .main = navigation else {
          return XCTFail("Expected main navigation")
        }
        routed.fulfill()
      })
      .disposed(by: disposeBag)

    wait(for: [routed], timeout: 1)
    XCTAssertEqual(repository.accountStatusPhones, [verifiedPhone])
    XCTAssertEqual(tokenService.secureLoginPhones, [verifiedPhone])
  }
}

private final class AuthUseCaseStub: AuthUseCaseInterface {
  var createdPhoneNumbers: [String] = []
  var verifiedChallengeIds: [String] = []

  func createPhoneChallenge(phoneNumber: String) -> Single<PhoneAuthChallenge> {
    createdPhoneNumbers.append(phoneNumber)
    return .just(PhoneAuthChallenge(
      challengeId: "synthetic-challenge",
      expiresInSeconds: 180,
      resendAfterSeconds: 0
    ))
  }

  func verifyPhoneChallenge(
    challengeId: String,
    code: String
  ) -> Single<PhoneAuthVerificationResult> {
    verifiedChallengeIds.append(challengeId)
    return .just(PhoneAuthVerificationResult(
      verified: code == "123456",
      verificationToken: code == "123456" ? "synthetic-proof-from-server" : nil
    ))
  }

  func checkUserExists(phoneNumber: String) -> Single<UserSignUpInfoRes> {
    .error(AuthError.internalError)
  }

  func login() -> Single<Void> {
    .error(AuthError.internalError)
  }

  func savePhoneNumber(_ phoneNumber: String) { }

  func fetchPhoneNumber() -> String? { nil }

  func authenticate(_ type: AuthType) -> Single<AuthNavigation> {
    .error(AuthError.internalError)
  }
}

private final class AuthRepositoryStub: AuthRepositoryInterface {
  let isSignUp: Bool
  var accountStatusPhones: [VerifiedPhoneNumber] = []

  init(isSignUp: Bool) {
    self.isSignUp = isSignUp
  }

  func createPhoneChallenge(phoneNumber: String) -> Single<PhoneAuthChallenge> {
    .error(AuthError.internalError)
  }

  func verifyPhoneChallenge(
    challengeId: String,
    code: String
  ) -> Single<PhoneAuthVerificationResult> {
    .error(AuthError.internalError)
  }

  func checkAccountStatus(_ verifiedPhone: VerifiedPhoneNumber) -> Single<UserAccountStatus> {
    accountStatusPhones.append(verifiedPhone)
    return .just(UserAccountStatus(isSignUp: isSignUp))
  }

  func checkUserExist(phoneNumber: String) -> Single<UserSignUpInfoRes> {
    .error(AuthError.internalError)
  }
}

private final class TokenServiceStub: TokenServiceType {
  var secureLoginPhones: [VerifiedPhoneNumber] = []

  func clear() { }

  func login() -> Single<Void> {
    .error(AuthError.internalError)
  }

  func login(_ verifiedPhone: VerifiedPhoneNumber) -> Single<Void> {
    secureLoginPhones.append(verifiedPhone)
    return .just(())
  }

  func loginSNS(_ user: SNSUserInfo) -> Single<Void> {
    .error(AuthError.internalError)
  }

  func signUpSNS(_ user: SNSUserInfo) -> Single<Void> {
    .error(AuthError.internalError)
  }

  func signUp(
    _ user: PendingUser,
    contacts: [ContactType],
    urls: [String]
  ) -> Single<Void> {
    .error(AuthError.internalError)
  }

  func signUpShort(_ request: ShortSignUpReq) -> Single<ShortSignUpResponse> {
    .error(AuthError.internalError)
  }

  func getToken() -> Token? { nil }

  func refreshToken() async throws -> Token {
    throw AuthError.internalError
  }
}

private final class SocialLoginRepositoryStub: SocialLoginRepositoryInterface {
  func kakaoLogin() -> Single<SNSUserInfo> {
    .error(AuthError.internalError)
  }

  func appleLogin() -> Single<SNSUserInfo> {
    .error(AuthError.internalError)
  }
}
