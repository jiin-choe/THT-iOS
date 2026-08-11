//
//  MyPageRepositoryInterface.swift
//  ChatInterface
//
//  Created by SeungMin on 1/16/24.
//

import Foundation

import RxSwift

public protocol UserRepositoryInterface {
  func fetchUser() -> Single<User>
  func fetchProfileCompletion() -> Single<ProfileCompletionStatus>
  func fetchUserContacts() -> Single<Int>
  func updateUserContacts(contacts: [ContactType]) -> Single<Int>
  func fetchAlarmSetting() -> Single<AlarmSetting>
  func updateAlarmSetting(_ alarmSetting: AlarmSetting) -> Single<Void>
  func fetchAgreementCatalog() -> Single<Agreement>
  func updateMarketingConsent(_ update: MarketingConsentUpdate) -> Single<Void>
  func logout() -> Single<Void>
  func withdrawal(reason: String, feedback: String) -> Single<Void>
  func updateLocation(_ location: LocationReq) -> Single<Void>

  func updateReligion(_ religion: Religion?) -> Single<Void>
  func updateSmoking(_ smoking: Frequency?) -> Single<Void>
  func updateDrinking(_ drinking: Frequency?) -> Single<Void>
  func updatePreferGender(_ gender: Gender) -> Single<Void>
  func updateNickname(_ nickname: String) -> Single<Void>
  func updateIntroduction(_ introduction: String) -> Single<Void>
  func updateHeight(_ height: Int?) -> Single<Void>
  func updateIdealType(_ emojies: [EmojiType]) -> Single<Void>
  func updateInterests(_ emojies: [EmojiType]) -> Single<Void>
  func updateProfilePhotos(_ photos: [UserProfilePhoto]) -> Single<Void>
  func updatePhoneNumber(_ phoneNumber: String) -> Single<Void>
  func updateEmail(_ email: String) -> Single<Void>
  func updateDeviceToken(_ deviceKey: String) -> Single<Void>
  
  func inquiry(email: String?, content: String, isEmailAgree: Bool) -> Single<Void>
}
