//
//  UserDetailResponse.swift
//  Data
//
//  Created by Kanghos on 6/6/24.
//

import Foundation
import Domain

// MARK: - UserDetailRes
extension User {
  struct Res: Decodable {
    let preferGender, username, userUUID: String
    let age: Int
    let introduction: String?
    let address, phoneNumber: String
    let email: String?
    let gender: String
    let tall: Int?
    let smoking, drinking, religion: String?
    let idealTypeList, interestsList: [EmojiType.Res]
    let userProfilePhotos: [UserProfilePhoto.Res]
    let userAgreements: [String: Bool]
    let birthDay: String

    enum CodingKeys: String, CodingKey {
      case preferGender = "prefer_gender"
      case username
      case userUUID = "userUuid"
      case age, introduction, address, phoneNumber, email, gender, tall, smoking, drinking, religion, idealTypeList, interestsList, userProfilePhotos, userAgreements
      case birthDay
    }

    func toDomain() -> User {
      let introduction = self.introduction ?? ""
      let tall = self.tall ?? 0
      let smoking = self.smoking.flatMap(Frequency.init(rawValue:)) ?? .none
      let drinking = self.drinking.flatMap(Frequency.init(rawValue:)) ?? .none
      let religion = self.religion.flatMap(Religion.init(rawValue:)) ?? .none
      return User(birthday: self.birthDay,
           preferGender: Gender(rawValue: self.preferGender)!,
           username: self.username,
           userUUID: self.userUUID,
           age: self.age,
           introduction: introduction,
           address: self.address,
           phoneNumber: self.phoneNumber,
           email: self.email ?? "",
           gender: Gender(rawValue: self.gender)!,
           tall: tall,
           smoking: smoking,
           drinking: drinking,
           religion: religion,
           idealTypeList: self.idealTypeList.map { $0.toDomain() },
           interestsList: self.interestsList.map { $0.toDomain() },
           userProfilePhotos: self.userProfilePhotos.map { $0.toDomain() },
           userAgreements: self.userAgreements,
           optionalProfilePresence: OptionalProfilePresence(
             hasIntroduction: introduction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
             hasHeight: self.tall.map { $0 > 0 } ?? false,
             hasSmoking: self.smoking.flatMap(Frequency.init(rawValue:)) != nil,
             hasDrinking: self.drinking.flatMap(Frequency.init(rawValue:)) != nil,
             hasReligion: self.religion.flatMap(Religion.init(rawValue:)) != nil,
             hasIdealTypes: self.idealTypeList.isEmpty == false,
             hasInterests: self.interestsList.isEmpty == false
           ))
    }
  }
}
