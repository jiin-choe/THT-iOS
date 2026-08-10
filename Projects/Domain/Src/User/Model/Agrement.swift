//
//  Agrement.swift
//  SignUpInterface
//
//  Created by Kanghos on 2024/04/25.
//

import Foundation

// MARK: - AgreementElement
public struct AgreementElement: Codable {
    public let name, subject: String
    public let isRequired: Bool
    public let description: String?
    public let detailLink: String?
    public let documentVersion: String?
    public let locale: String?
    public let effectiveAt: String?

    public init(
      name: String,
      subject: String,
      isRequired: Bool,
      description: String?,
      detailLink: String?,
      documentVersion: String? = nil,
      locale: String? = nil,
      effectiveAt: String? = nil
    ) {
      self.name = name
      self.subject = subject
      self.isRequired = isRequired
      self.description = description
      self.detailLink = detailLink
      self.documentVersion = documentVersion
      self.locale = locale
      self.effectiveAt = effectiveAt
    }
}

public typealias Agreement = [AgreementElement]
