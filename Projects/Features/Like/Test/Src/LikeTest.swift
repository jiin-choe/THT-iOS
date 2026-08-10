import XCTest

import Core
import Domain
import LikeInterface
import RxCocoa
import RxSwift

@testable import Like

final class LikeTest: XCTestCase {
  private var disposeBag: DisposeBag!

  override func setUp() {
    super.setUp()
    disposeBag = DisposeBag()
    DIContainer.shared.register(interface: ProductAnalytics.self) {
      ConsoleProductAnalytics()
    }
  }

  func testListCursorPreservesServerEndState() {
    let ended = LikeListinfo(
      likeList: [],
      size: 0,
      lastFallingTopicIdx: nil,
      lastLikeIdx: nil
    )
    let active = LikeListinfo(
      likeList: [],
      size: 0,
      lastFallingTopicIdx: 7,
      lastLikeIdx: 31
    )

    XCTAssertNil(ended.nextCursor)
    XCTAssertEqual(
      active.nextCursor,
      LikeListCursor(fallingTopicIndex: 7, likeIndex: 31)
    )
  }

  func testRefreshAlwaysRequestsFirstPage() {
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [
      .success(listInfo([makeLike(index: 1)], cursor: (7, 31))),
      .success(listInfo([makeLike(index: 2)], cursor: nil))
    ]
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.refresh.accept(())
    drainMainQueue()

    XCTAssertEqual(useCase.fetchRequests.count, 2)
    XCTAssertNil(useCase.fetchRequests[0].topic)
    XCTAssertNil(useCase.fetchRequests[0].like)
    XCTAssertNil(useCase.fetchRequests[1].topic)
    XCTAssertNil(useCase.fetchRequests[1].like)
    XCTAssertEqual(harness.latestItems.map(\.likeIdx), [2])
  }

  func testPagingFailureRetainsItemsAndRetriesSameCursor() {
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [
      .success(listInfo([makeLike(index: 1)], cursor: (7, 31))),
      .failure(TestError.expected),
      .success(listInfo([makeLike(index: 2)], cursor: nil))
    ]
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.paging.accept(())
    harness.paging.accept(())
    drainMainQueue()

    XCTAssertEqual(useCase.fetchRequests.count, 3)
    XCTAssertEqual(useCase.fetchRequests[1].topic, 7)
    XCTAssertEqual(useCase.fetchRequests[1].like, 31)
    XCTAssertEqual(useCase.fetchRequests[2].topic, 7)
    XCTAssertEqual(useCase.fetchRequests[2].like, 31)
    XCTAssertEqual(Set(harness.latestItems.map(\.likeIdx)), [1, 2])
    XCTAssertTrue(harness.toasts.contains { $0.contains("더 불러오지 못했어요") })
  }

  func testRejectFailureKeepsRowAndUnlocksActions() {
    let item = makeLike(index: 11)
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [.success(listInfo([item], cursor: nil))]
    useCase.rejectResults = [.failure(TestError.expected)]
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.actions.accept(.reject(item))
    drainMainQueue()

    XCTAssertEqual(harness.latestItems.map(\.likeIdx), [11])
    XCTAssertEqual(harness.latestPending, [])
    XCTAssertTrue(harness.toasts.contains { $0.contains("목록을 유지합니다") })
  }

  func testRejectSuccessRemovesRowOnlyAfterServerSuccess() {
    let item = makeLike(index: 12)
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [.success(listInfo([item], cursor: nil))]
    useCase.rejectResults = [.success(())]
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.actions.accept(.reject(item))
    drainMainQueue()

    XCTAssertTrue(harness.latestItems.isEmpty)
    XCTAssertEqual(useCase.rejectedIndices, [12])
    XCTAssertEqual(harness.latestPending, [])
  }

  func testAcceptWithoutPositiveServerRoomKeepsRow() {
    let item = makeLike(index: 21)
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [.success(listInfo([item], cursor: nil))]
    useCase.likeResults = [
      .success(LikeMatching(isMatching: true, chatRoomIdx: 0))
    ]
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.actions.accept(.chat(item))
    drainMainQueue()

    XCTAssertEqual(harness.latestItems.map(\.likeIdx), [21])
    XCTAssertTrue(harness.openedRooms.isEmpty)
    XCTAssertTrue(harness.toasts.contains { $0.contains("매칭 정보를 확인하지 못했어요") })
  }

  func testAcceptSuccessRemovesRowAndUsesServerRoom() {
    let item = makeLike(index: 22)
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [.success(listInfo([item], cursor: nil))]
    useCase.likeResults = [
      .success(LikeMatching(isMatching: true, chatRoomIdx: 907))
    ]
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.actions.accept(.chat(item))
    drainMainQueue()

    XCTAssertTrue(harness.latestItems.isEmpty)
    XCTAssertEqual(harness.openedRooms, ["907"])
    XCTAssertEqual(harness.latestPending, [])
  }

  func testSecondDecisionIsIgnoredWhileFirstDecisionIsPending() {
    let first = makeLike(index: 31)
    let second = makeLike(index: 32)
    let pendingResult = PublishSubject<LikeMatching>()
    let useCase = LikeUseCaseMock()
    useCase.fetchResults = [.success(listInfo([first, second], cursor: nil))]
    useCase.likeHandler = { _, _ in pendingResult.asSingle() }
    let harness = makeHarness(useCase)

    harness.initial.accept(())
    harness.actions.accept(.chat(first))
    harness.actions.accept(.chat(second))
    drainMainQueue()

    XCTAssertEqual(useCase.likedIDs, [first.userUUID])
    XCTAssertEqual(harness.latestPending, [31])
    XCTAssertEqual(Set(harness.latestItems.map(\.likeIdx)), [31, 32])

    pendingResult.onNext(LikeMatching(isMatching: true, chatRoomIdx: 908))
    pendingResult.onCompleted()
    drainMainQueue()

    XCTAssertEqual(harness.latestPending, [])
    XCTAssertEqual(harness.openedRooms, ["908"])
  }

  private func makeHarness(_ useCase: LikeUseCaseMock) -> LikeHarness {
    LikeHarness(viewModel: LikeHomeViewModel(likeUseCase: useCase))
  }

  private func listInfo(
    _ items: [Domain.Like],
    cursor: (Int, Int)?
  ) -> LikeListinfo {
    LikeListinfo(
      likeList: items,
      size: items.count,
      lastFallingTopicIdx: cursor?.0,
      lastLikeIdx: cursor?.1
    )
  }

  private func makeLike(index: Int) -> Domain.Like {
    Domain.Like(
      dailyFallingIdx: 3,
      likeIdx: index,
      topic: "합성 대화 주제",
      issue: "합성 이슈",
      userUUID: "preview-like-user-\(index)",
      username: "미리보기 상대 \(index)",
      profileURL: "",
      age: 26,
      address: "미리보기 지역",
      receivedTime: Date(timeIntervalSince1970: 1_700_000_000 + Double(index))
    )
  }

  private func drainMainQueue() {
    RunLoop.main.run(until: Date().addingTimeInterval(0.03))
  }
}

private final class LikeHarness {
  let initial = PublishRelay<Void>()
  let refresh = PublishRelay<Void>()
  let retry = PublishRelay<Void>()
  let paging = PublishRelay<Void>()
  let actions = PublishRelay<LikeCellButtonAction>()
  let updates = PublishRelay<Domain.Like>()

  private(set) var latestItems: [Domain.Like] = []
  private(set) var latestPending = Set<Int>()
  private(set) var toasts: [String] = []
  private(set) var openedRooms: [String] = []
  private let disposeBag = DisposeBag()
  private let viewModel: LikeHomeViewModel

  init(viewModel: LikeHomeViewModel) {
    self.viewModel = viewModel
    viewModel.onChatRoom = { [weak self] room in
      self?.openedRooms.append(room)
    }

    let output = viewModel.transform(input: .init(
      initialTrigger: initial.asDriver(onErrorDriveWith: .empty()),
      refreshTrigger: refresh.asDriver(onErrorDriveWith: .empty()),
      retryTrigger: retry.asDriver(onErrorDriveWith: .empty()),
      cellButtonAction: actions.asDriver(onErrorDriveWith: .empty()),
      pagingTrigger: paging.asDriver(onErrorDriveWith: .empty()),
      cellUpdateTrigger: updates.asSignal()
    ))

    output.likeList
      .drive(onNext: { [weak self] sections in
        self?.latestItems = sections.flatMap(\.1)
      })
      .disposed(by: disposeBag)

    output.pendingLikeIndices
      .drive(onNext: { [weak self] pending in
        self?.latestPending = pending
      })
      .disposed(by: disposeBag)

    output.toast
      .emit(onNext: { [weak self] message in
        self?.toasts.append(message)
      })
      .disposed(by: disposeBag)
  }
}

private final class LikeUseCaseMock: LikeUseCaseInterface {
  struct FetchRequest {
    let size: Int
    let topic: Int?
    let like: Int?
  }

  var fetchResults: [Result<LikeListinfo, Error>] = []
  var rejectResults: [Result<Void, Error>] = []
  var likeResults: [Result<LikeMatching, Error>] = []
  var likeHandler: ((String, String) -> Single<LikeMatching>)?
  private(set) var fetchRequests: [FetchRequest] = []
  private(set) var rejectedIndices: [Int] = []
  private(set) var likedIDs: [String] = []

  func fetchList(
    size: Int,
    lastTopicIndex: Int?,
    lastLikeIndex: Int?
  ) -> Single<LikeListinfo> {
    fetchRequests.append(.init(
      size: size,
      topic: lastTopicIndex,
      like: lastLikeIndex
    ))
    return single(from: &fetchResults)
  }

  func user(id: String) -> Single<UserInfo> {
    .error(TestError.unused)
  }

  func reject(index: Int) -> Single<Void> {
    rejectedIndices.append(index)
    return single(from: &rejectResults)
  }

  func like(id: String, topicID: String) -> Single<LikeMatching> {
    likedIDs.append(id)
    if let likeHandler {
      return likeHandler(id, topicID)
    }
    return single(from: &likeResults)
  }

  func dontLike(id: String, topicIndex: String) -> Single<Void> {
    .error(TestError.unused)
  }

  func save(id: Int) {}

  private func single<Value>(
    from results: inout [Result<Value, Error>]
  ) -> Single<Value> {
    guard results.isEmpty == false else {
      return .error(TestError.missingResult)
    }
    switch results.removeFirst() {
    case let .success(value):
      return .just(value)
    case let .failure(error):
      return .error(error)
    }
  }
}

private enum TestError: Error {
  case expected
  case missingResult
  case unused
}
