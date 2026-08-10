//
//  AuthResult.swift
//  AuthInterface
//
//  Created by Kanghos on 12/15/24.
//

import Foundation

// AuthRootNavigation
public enum AuthNavigation {
  case signUp(PendingUser)
  case verifiedPhoneSignUp(PendingUser, verificationToken: String)
  case main
}
