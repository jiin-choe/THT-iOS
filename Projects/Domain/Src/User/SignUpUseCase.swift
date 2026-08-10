//
//  SignUpUseCase.swift
//  SignUpInterface
//
//  Created by kangho lee on 5/1/24.
//

import Foundation
import RxSwift

import Core

public final class SignUpUseCase: SignUpUseCaseInterface {

  private static let draftPhotoRoot = "signup-draft"

  private let repository: SignUpRepositoryInterface
  private let emojiRepository: UserDomainRepositoryInterface
  private let fileRepository: FileRepositoryInterface

  private let contactService: ContactServiceType
  private let authService: TokenServiceType
  private let imageService: ImageServiceType
  private let pendingUserStore: SecureExpiringModelStore<PendingUser>

  public init(
    repository: SignUpRepositoryInterface,
    emojiRepository: UserDomainRepositoryInterface,
    contactService: ContactServiceType,
    authService: TokenServiceType,
    fileRepository: FileRepositoryInterface,
    imageService: ImageServiceType,
    pendingUserStore: SecureExpiringModelStore<PendingUser> = SignupDraftPolicy.makeStore()
  ) {
    self.repository = repository
    self.emojiRepository = emojiRepository
    self.fileRepository = fileRepository
    self.contactService = contactService
    self.authService = authService
    self.imageService = imageService
    self.pendingUserStore = pendingUserStore
    discardLegacyPendingUser()
  }

  public func checkNickname(nickname: String) -> Single<Bool> {
    return repository.checkNickname(nickname: nickname)
  }

  public func block() -> Single<[ContactType]> {
    self.contactService.fetchContact()
      .catch { error in
        return .error(SignUpError.fetchContactsFailed(error))
      }
  }

  public func signUp(_ user: PendingUser, contacts: [ContactType]) -> Single<Void> {
    fetchUserPhotos(key: user.phoneNumber, fileNames: user.photos)
      .flatMap { [unowned self] imageData -> Single<Void> in
        self.imageService.uploadImages(imageDataArray: imageData, bucket: .profile)
          .catch({ error in
            return .error(SignUpError.imageUploadFailed)
          })
          .flatMap { [unowned self] urls in
            self.authService.signUp(user, contacts: contacts, urls: urls)
              .map { _ in }
          }
      }
  }

  public func signUpShort(
    _ user: PendingUser,
    phoneVerificationToken: String,
    profilePhotoBootstrapIds: [String]
  ) -> Single<ShortSignUpResponse> {
    guard let request = ShortSignUpReq(
      pendingUser: user,
      phoneVerificationToken: phoneVerificationToken,
      profilePhotoBootstrapIds: profilePhotoBootstrapIds
    ) else {
      return .error(SignUpError.invalidRequest)
    }
    return authService.signUpShort(request)
  }

  public func savePendingUser(_ userInfo: PendingUser) {
    persistPendingUser(userInfo)
  }

  private func persistPendingUser(_ userInfo: PendingUser) {
    UserDefaultRepository.shared.remove(key: .pendingUser)
    if let previousUser = fetchStoredPendingUser(),
       previousUser.phoneNumber != userInfo.phoneNumber {
      removePendingUserPhotos(previousUser)
    }
    pendingUserStore.save(userInfo)
  }

  public func fetchPendingUser() -> PendingUser? {
    UserDefaultRepository.shared.remove(key: .pendingUser)
    return fetchStoredPendingUser()
  }

  public func removePendingUser() {
    UserDefaultRepository.shared.remove(key: .pendingUser)
    pendingUserStore.remove()
  }

  public func removePendingUserPhotos(_ userInfo: PendingUser) {
    guard let phoneNumber = normalizedPhonePath(userInfo.phoneNumber) else { return }
    fileRepository.delete(path: Self.draftPhotoRoot + "/" + phoneNumber)

    // Remove files created by the former phone-root storage layout.
    userInfo.photos.forEach { fileName in
      guard fileName == URL(fileURLWithPath: fileName).lastPathComponent else { return }
      fileRepository.delete(path: phoneNumber + "/" + fileName)
    }
  }

  public func fetchEmoji(initial: [Int], type domain: DomainType) -> Single<[InputTagItemViewModel]> {
    let emoji: Single<[EmojiType]>

    switch domain {
    case .idealType:
      emoji = emojiRepository.fetchIdealTypeEmoji()
    case .interest:
      emoji = emojiRepository.fetchInterestEmoji()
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
}

// MARK: Policy
extension SignUpUseCase {
  public func fetchPolicy() -> Single<[ServiceAgreementRowViewModel]> {
    let localAgreements = fetchPendingUser()?.userAgreements ?? [:]

    return fetchAgreements()
      .map { agreements in
        let dict = agreements.reduce(into: [String: Bool]()) {
          $0[$1.name] = false
        }.merging(localAgreements) { current, new in new }

        return agreements.map { element in
          return ServiceAgreementRowViewModel(model: element, isSelected: dict[element.name, default: false])
        }
      }
  }
  private func fetchAgreements() -> Single<Agreement> {
    repository.fetchAgreements()
  }

  public func updateMarketingAgreement(isAgree: Bool) {
    UserDefaultRepository.shared.saveModel(
      MarketingInfoAgreement(
        isAgree: isAgree,
        timeStamp: Date().toDateString()),
      key: .marketAgreement)
  }
}


// MARK: Image
extension SignUpUseCase {

  public func uploadImage(_ user: PendingUser, data: [Data]) -> Single<PendingUser> {
    imageService.uploadImages(imageDataArray: data, bucket: .profile)
      .map { urls in
        var pendingUser = user
        pendingUser.photos = urls
        return pendingUser
      }
  }

  public func processImage(_ result: PhotoItem) -> Single<Data> {
    imageService.bind(result, imageSize: .profile)
  }

  public func prepareSyntheticSignupPhotoBootstrap(
    phoneNumber: String,
    phoneVerificationToken: String,
    images: [Data]
  ) -> Single<[String]> {
    let phoneNumber = phoneNumber.filter(\.isNumber)
    let token = phoneVerificationToken.trimmingCharacters(in: .whitespacesAndNewlines)
    guard
      (1...3).contains(images.count),
      phoneNumber.isEmpty == false,
      token.isEmpty == false,
      images.allSatisfy({ $0.isEmpty == false })
    else { return .error(SignUpError.invalidPhotoBootstrap) }

    return Observable.from(Array(images.enumerated()))
      .concatMap { [repository] item -> Single<String> in
        let (index, image) = item
        let requestMutationId = UUID().uuidString
        let request = SignupPhotoUploadRequest(
          phoneVerificationToken: token,
          phoneNumber: phoneNumber,
          clientMutationId: requestMutationId,
          slot: index + 1,
          contentType: .jpeg,
          byteSize: Int64(image.count)
        )
        return repository.requestSignupPhotoUpload(request)
          .flatMap { session -> Single<String> in
            guard SignupPhotoBootstrapContract.accepts(session, request: request) else {
              return .error(SignUpError.invalidPhotoBootstrap)
            }
            let completeRequest = CompleteSignupPhotoUploadRequest(
              phoneVerificationToken: token,
              phoneNumber: phoneNumber,
              clientMutationId: UUID().uuidString
            )
            return repository.completeSignupPhotoUpload(
              uploadId: session.uploadId,
              request: completeRequest
            )
            .flatMap { asset in
              guard let id = SignupPhotoBootstrapContract.bootstrapId(
                from: asset,
                uploadId: session.uploadId
              ) else {
                return .error(SignUpError.invalidPhotoBootstrap)
              }
              return .just(id)
            }
          }
      }
      .toArray()
  }

  public func fetchUserPhotos(key: String, fileNames: [String]) -> Single<[Data]> {
    .create { [weak self] observer in
      guard
        let phoneNumber = self?.normalizedPhonePath(key),
        fileNames.isEmpty == false,
        fileNames.allSatisfy({ $0 == URL(fileURLWithPath: $0).lastPathComponent }),
        let imageData = self?.fileRepository.fetch(
          fileNames: fileNames.map {
            Self.draftPhotoRoot + "/" + phoneNumber + "/" + $0
          }
        ),
        imageData.count == fileNames.count
      else {
        observer(.failure(StorageError.notExisted))
        return Disposables.create()
      }
      observer(.success(imageData))
      return Disposables.create()
    }
  }

  public func saveUserPhotos(_ user: PendingUser, datas: [Data]) -> Single<PendingUser> {
    .create { [weak self] observer in
      guard let phoneNumber = self?.normalizedPhonePath(user.phoneNumber) else {
        observer(.failure(StorageError.notExisted))
        return Disposables.create()
      }
      guard datas.isEmpty == false, let self else {
        observer(.failure(StorageError.notExisted))
        return Disposables.create()
      }

      let urls = self.fileRepository.save(datas.enumerated().map {
        (
          fileName: Self.draftPhotoRoot + "/" + phoneNumber + "/\($0).jpeg",
          data: $1
        )
      })
      guard urls.count == datas.count else {
        self.fileRepository.delete(path: Self.draftPhotoRoot + "/" + phoneNumber)
        observer(.failure(StorageError.notExisted))
        return Disposables.create()
      }

      var pendingUser = user
      pendingUser.photos = urls
      self.persistPendingUser(pendingUser)
      observer(.success(pendingUser))
      return Disposables.create()
    }
  }

  public func savePendingUser(_ user: PendingUser) -> Single<PendingUser> {
    persistPendingUser(user)
    return .just(user)
  }

  private func discardLegacyPendingUser() {
    if let legacyUser = UserDefaultRepository.shared.fetchModel(
      for: .pendingUser,
      type: PendingUser.self
    ) {
      removePendingUserPhotos(legacyUser)
    }
    UserDefaultRepository.shared.remove(key: .pendingUser)

    let defaults = UserDefaults.standard
    guard defaults.bool(forKey: SignupDraftPolicy.initializationMarker) == false else { return }
    _ = fetchStoredPendingUser()
    pendingUserStore.remove()
    defaults.set(true, forKey: SignupDraftPolicy.initializationMarker)
  }

  private func normalizedPhonePath(_ phoneNumber: String) -> String? {
    let normalized = phoneNumber.filter(\.isNumber)
    return normalized.isEmpty ? nil : normalized
  }

  private func fetchStoredPendingUser() -> PendingUser? {
    pendingUserStore.fetch(
      onDiscard: { [weak self] in self?.removePendingUserPhotos($0) },
      onCorrupt: { [weak self] in
        self?.fileRepository.delete(path: Self.draftPhotoRoot)
      }
    )
  }
}
