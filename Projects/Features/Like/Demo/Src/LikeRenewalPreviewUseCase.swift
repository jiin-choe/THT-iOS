import Domain
import Foundation
import RxSwift

final class LikeRenewalPreviewUseCase: LikeUseCaseInterface {
  private let step: String

  init(step: String) {
    self.step = step
  }

  func fetchList(
    size: Int,
    lastTopicIndex: Int?,
    lastLikeIndex: Int?
  ) -> Single<LikeListinfo> {
    if lastTopicIndex != nil || lastLikeIndex != nil {
      return .just(LikeListinfo(
        likeList: [],
        size: 0,
        lastFallingTopicIdx: nil,
        lastLikeIdx: nil
      ))
    }

    switch step {
    case "loading":
      return .create { _ in Disposables.create() }
    case "error":
      return .error(LikeRenewalPreviewError.syntheticFailure)
    case "empty":
      return .just(LikeListinfo(
        likeList: [],
        size: 0,
        lastFallingTopicIdx: nil,
        lastLikeIdx: nil
      ))
    default:
      let likes = [
        makeLike(index: 301, name: "미리보기 상대 A", topic: "작은 전시"),
        makeLike(index: 302, name: "미리보기 상대 B", topic: "주말 산책"),
        makeLike(index: 303, name: "미리보기 상대 C", topic: "요즘 듣는 음악")
      ]
      return .just(LikeListinfo(
        likeList: likes,
        size: likes.count,
        lastFallingTopicIdx: nil,
        lastLikeIdx: nil
      ))
    }
  }

  func user(id: String) -> Single<UserInfo> {
    .error(LikeRenewalPreviewError.unsupportedAction)
  }

  func reject(index: Int) -> Single<Void> {
    .just(())
  }

  func like(id: String, topicID: String) -> Single<LikeMatching> {
    .just(LikeMatching(isMatching: true, chatRoomIdx: 907))
  }

  func dontLike(id: String, topicIndex: String) -> Single<Void> {
    .error(LikeRenewalPreviewError.unsupportedAction)
  }

  func save(id: Int) {}

  private func makeLike(
    index: Int,
    name: String,
    topic: String
  ) -> Domain.Like {
    Domain.Like(
      dailyFallingIdx: 41,
      likeIdx: index,
      topic: topic,
      issue: "합성 미리보기 주제",
      userUUID: "preview-like-user-\(index)",
      username: name,
      profileURL: "",
      age: 26,
      address: "미리보기 지역",
      receivedTime: Date(timeIntervalSince1970: 1_786_320_000 - Double(index))
    )
  }
}

private enum LikeRenewalPreviewError: Error {
  case syntheticFailure
  case unsupportedAction
}
