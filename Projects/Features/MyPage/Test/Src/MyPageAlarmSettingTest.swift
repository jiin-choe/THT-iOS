import XCTest

import Domain
import RxCocoa
import RxSwift

@testable import MyPage

final class MyPageAlarmSettingTest: XCTestCase {
  func testUndecidedSystemPermissionIsOptionalAndExplicit() {
    let presentation = SystemNotificationPermissionPolicy.presentation(for: .notDetermined)

    XCTAssertEqual(presentation.title, "기기 알림은 선택이에요")
    XCTAssertEqual(presentation.actionTitle, "기기 알림 허용")
    XCTAssertTrue(presentation.body.contains("허용하지 않아도"))
  }

  func testDeniedSystemPermissionRoutesToDeviceSettings() {
    let presentation = SystemNotificationPermissionPolicy.presentation(for: .denied)

    XCTAssertEqual(presentation.actionTitle, "기기 설정 열기")
  }

  func testAllowedSystemPermissionDoesNotShowAnotherAction() {
    let presentation = SystemNotificationPermissionPolicy.presentation(for: .allowed)

    XCTAssertNil(presentation.actionTitle)
  }

  func testCheckingSystemPermissionDoesNotShowAnAction() {
    let presentation = SystemNotificationPermissionPolicy.presentation(for: .checking)

    XCTAssertNil(presentation.actionTitle)
  }

  private var disposeBag: DisposeBag!

  override func setUp() {
    super.setUp()
    disposeBag = DisposeBag()
  }

  func testLoadedScreenContainsOnlyFourServiceNotifications() {
    let harness = makeHarness(fetchResults: [.success(makeSetting())])

    harness.initial.accept(())
    drainMainQueue()

    XCTAssertEqual(harness.latestState, .loaded)
    XCTAssertEqual(harness.latestItems.map(\.type), ServiceAlarmType.allCases)
    XCTAssertEqual(harness.latestItems.count, 4)
    XCTAssertFalse(harness.isSaveEnabled)
  }

  func testSavePreservesServerMarketingAgreement() {
    var savedSettings: [AlarmSetting] = []
    let harness = makeHarness(
      fetchResults: [.success(makeSetting(marketingAgreement: true))],
      save: { setting in
        savedSettings.append(setting)
        return .empty()
      }
    )

    harness.initial.accept(())
    harness.toggle.accept(.likeMeAlarm)
    XCTAssertTrue(harness.isSaveEnabled)
    harness.save.accept(())
    drainMainQueue()

    XCTAssertEqual(savedSettings.count, 1)
    XCTAssertEqual(savedSettings.first?.marketingAgreement, true)
    XCTAssertEqual(savedSettings.first?.isEnabled(.likeMeAlarm), false)
    XCTAssertFalse(harness.isSaveEnabled)
  }

  func testSaveFailureRetainsDraftAndRetryAvailability() {
    let harness = makeHarness(
      fetchResults: [.success(makeSetting())],
      save: { _ in .error(TestError.expected) }
    )

    harness.initial.accept(())
    harness.toggle.accept(.newConversationAlarm)
    harness.save.accept(())
    drainMainQueue()

    XCTAssertTrue(harness.isSaveEnabled)
    XCTAssertEqual(
      harness.latestItems.first(where: { $0.type == .newConversationAlarm })?.isOn,
      true
    )
    XCTAssertTrue(harness.toasts.contains { $0.contains("화면에 유지") })
  }

  func testLoadFailureCanRetryWithoutCreatingDefaults() {
    let harness = makeHarness(fetchResults: [
      .failure(TestError.expected),
      .success(makeSetting())
    ])

    harness.initial.accept(())
    drainMainQueue()
    XCTAssertEqual(harness.latestState, .error("알림 설정을 불러오지 못했어요."))
    XCTAssertTrue(harness.latestItems.isEmpty)

    harness.retry.accept(())
    drainMainQueue()
    XCTAssertEqual(harness.latestState, .loaded)
    XCTAssertEqual(harness.latestItems.count, 4)
  }

  func testDomainModelFillsMissingServiceKeysWithFalse() {
    let setting = AlarmSetting(
      serviceSettings: [.likeMeAlarm: true],
      marketingAgreement: false,
      lastUpdated: nil
    )

    XCTAssertTrue(setting.isEnabled(.likeMeAlarm))
    XCTAssertFalse(setting.isEnabled(.newMatchSuccessAlarm))
    XCTAssertFalse(setting.isEnabled(.newConversationAlarm))
    XCTAssertFalse(setting.isEnabled(.talkAlarm))
  }

  private func makeHarness(
    fetchResults: [Result<AlarmSetting, Error>],
    save: @escaping (AlarmSetting) -> Completable = { _ in .empty() }
  ) -> AlarmSettingHarness {
    var results = fetchResults
    let viewModel = AlarmSettingViewModel(
      fetch: {
        guard results.isEmpty == false else { return .error(TestError.exhausted) }
        return Single.create { observer in
          observer(results.removeFirst())
          return Disposables.create()
        }
      },
      save: save
    )
    return AlarmSettingHarness(viewModel: viewModel)
  }

  private func makeSetting(marketingAgreement: Bool = false) -> AlarmSetting {
    AlarmSetting(
      serviceSettings: [
        .newMatchSuccessAlarm: true,
        .likeMeAlarm: true,
        .newConversationAlarm: false,
        .talkAlarm: true
      ],
      marketingAgreement: marketingAgreement,
      lastUpdated: nil
    )
  }

  private func drainMainQueue() {
    RunLoop.main.run(until: Date().addingTimeInterval(0.03))
  }
}

private final class AlarmSettingHarness {
  let initial = PublishRelay<Void>()
  let retry = PublishRelay<Void>()
  let toggle = PublishRelay<ServiceAlarmType>()
  let save = PublishRelay<Void>()

  private(set) var latestItems: [AlarmSettingCellViewModel] = []
  private(set) var latestState: AlarmSettingLoadState = .loading
  private(set) var isSaveEnabled = false
  private(set) var toasts: [String] = []
  private let disposeBag = DisposeBag()

  init(viewModel: AlarmSettingViewModel) {
    let output = viewModel.transform(input: .init(
      initialTrigger: initial.asDriver(onErrorDriveWith: .empty()),
      retryTrigger: retry.asSignal(),
      toggle: toggle.asSignal(),
      saveTrigger: save.asSignal()
    ))

    output.items
      .drive(onNext: { [weak self] in self?.latestItems = $0 })
      .disposed(by: disposeBag)

    output.loadState
      .drive(onNext: { [weak self] in self?.latestState = $0 })
      .disposed(by: disposeBag)

    output.isSaveEnabled
      .drive(onNext: { [weak self] in self?.isSaveEnabled = $0 })
      .disposed(by: disposeBag)

    output.toast
      .emit(onNext: { [weak self] in self?.toasts.append($0) })
      .disposed(by: disposeBag)
  }
}

private enum TestError: Error {
  case expected
  case exhausted
}
