//
//  KeychainHelper.swift
//  altb
//
//  Created by Money.mahesh on 20/02/23.
//

import Foundation
import AuthenticationServices

struct AppleAccountDetail: Codable {
    var name: NameDetail?
    var email: String
    var userId: String
}

struct NameDetail: Codable {
    var profileImage : String?
    var firstName: String?
    var lastName: String?
    var fullName: String {
        let _firstName = firstName ?? ""
        let _lastName = lastName ?? ""
        let _profileImage = profileImage ?? ""
        if !_firstName.isEmpty && !_lastName.isEmpty {
            return _firstName + " " + _lastName
        }
        else if !_firstName.isEmpty {
            return _firstName
        }
        else {
            return _lastName
        }
        if !_profileImage.isEmpty{
            
        }else{
            return _profileImage
        }
    }
}

class KeychainHelper {
    
    class func saveAppleCredential(_ credential: ASAuthorizationAppleIDCredential?, key: String) -> AppleAccountDetail? {
        var accountDetail: AppleAccountDetail?
        if let credential, let email = credential.email, !email.isEmpty {
            accountDetail = AppleAccountDetail(name: NameDetail(firstName: credential.fullName?.givenName, lastName: credential.fullName?.familyName), email: email, userId: credential.user)
            saveCredential(accountDetail!, key: key)
        }
        else {
            accountDetail = getAppleEmailId(key: key)
        }
        return accountDetail
    }
    
    class private func saveCredential(_ credentials: AppleAccountDetail, key: String) {
        KeychainWrapper.shared.save(credentials, service: key)
    }
    
    class func getAppleEmailId(key: String) -> AppleAccountDetail? {
        return KeychainWrapper.shared.read(service: key, type: AppleAccountDetail.self)
    }
}
