//
//  UserDomainUseCase.swift
//  Domain
//
//  Created by Kanghos on 7/27/24.
//

import Foundation

import RxSwift

public enum DomainType {
  case idealType
  case interest
}

public protocol UserDomainUseCaseInterface {
  func fetchEmoji(initial: [Int], type: DomainType) -> Single<[InputTagItemViewModel]>
  func userReport(_ action: UserReportType) -> Single<String>
  func user(_ id: String) -> Single<User>
}

public final class DefaultUserDomainUseCase: UserDomainUseCaseInterface {
  private let repository: UserDomainRepositoryInterface
    private let tokenService: TokenServiceType

    public init(
        repository: UserDomainRepositoryInterface,
        tokenService: TokenServiceType
    ) {
    self.repository = repository
    self.tokenService = tokenService
  }

  public func fetchEmoji(initial: [Int], type domain: DomainType) -> Single<[InputTagItemViewModel]> {
    let emoji: Single<[EmojiType]>

    switch domain {
    case .idealType:
      emoji = repository.fetchIdealTypeEmoji()
    case .interest:
      emoji = repository.fetchInterestEmoji()
    }
    return emoji
      .map { $0.map { InputTagItemViewModel(item: $0, isSelected: false) }}
      .map { remote in
        var mutable = remote
        initial.forEach { index in
          if let index = mutable.firstIndex(where: { $0.emojiType.idx == index }) {
            mutable[index].isSelected = true
          }
        }
        return mutable
      }
  }

  public func userReport(_ action: UserReportType) -> Single<String> {
    switch action {
    case let .block(id):
        return repository.block(id: id)
          .map { _ in UserSafetyCopy.blockSuccess }
          .catch { _ in .just(UserSafetyCopy.blockFailure) }
    case let .blockUsers(ids):
      guard let target = ids.first(where: { $0 != tokenService.getToken()?.userUuid }) else {
            return .just(UserSafetyCopy.blockFailure)
        }
      return repository.block(id: target)
        .map { _ in UserSafetyCopy.blockSuccess }
        .catch { _ in .just(UserSafetyCopy.blockFailure) }
        
    case let .report(id, reason):
        return repository.report(id: id, reason: reason)
          .map { _ in UserSafetyCopy.reportSuccess }
          .catch { _ in .just(UserSafetyCopy.reportFailure) }
    case let .reportUsers(ids, reason):
      guard let target = ids.first(where: { $0 != tokenService.getToken()?.userUuid }) else {
         return .just(UserSafetyCopy.reportFailure)
      }
      return repository.report(id: target, reason: reason)
        .map { _ in UserSafetyCopy.reportSuccess }
        .catch { _ in .just(UserSafetyCopy.reportFailure) }
    }
  }

  public func user(_ id: String) -> Single<User> {
    repository.user(id)
  }
}
