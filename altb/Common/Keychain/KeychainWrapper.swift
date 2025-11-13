//
//  KeychainWrapper.swift
//  altb
//
//  Created by Money.mahesh on 20/02/23.
//

import Foundation
import AuthenticationServices

class KeychainWrapper {
    let account = "com.multitv.altbalaji"
    
    static var shared = KeychainWrapper()
//    @available(iOS 13.0, *)
//    class func save
//    class func setCheckAppleUser(data: [String: Any?]) -> [String: Any?]? {
//        let keyChain = KeychainWrapper()
//        let data: [String: Any?] = keyChain.read(service: data) {
//
//        }
//        if let data = try? keyChain.getData("com.multitv.altbalaji.\(user.user)") {
//            if let dict = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers) as? [String: Any?] {
//
//                if user.email == nil || user.email!.isEmpty {
//                    return dict
//                }
//
//                //Update and then return
//                return Utility.saveAppleUserInKeychain(user: user, keyChain: keyChain)
//            }
//        } else {
//            //not exists, save and return
//            return Utility.saveAppleUserInKeychain(user: user, keyChain: keyChain)
//        }
//        return nil
//    }
//
//    @available(iOS 13.0, *)
//    class func saveAppleUserInKeychain(user: ASAuthorizationAppleIDCredential, keyChain: Keychain) -> [String: Any?]?  {
//        var dict = [String: Any?]()
//        dict["id"] = user.user
//        dict["email"] = user.email
//        dict["givenName"] = user.fullName?.givenName
//        dict["familyName"] = user.fullName?.familyName
//        if let jsonData = try? JSONSerialization.data(withJSONObject: dict, options: .fragmentsAllowed) {
//            do {
//                try keyChain.set(jsonData, key: "com.multitv.altbalaji.\(user.user)")
//                return dict
//            } catch {
//                return nil
//            }
//        }
//        return nil
//    }
    
}

extension KeychainWrapper {
    func save<T>(_ item: T?, service: String) where T : Codable {
        guard let item else {
            delete(service: service)
            return
        }
        do {
            // Encode as JSON data and save in keychain
            let data = try JSONEncoder().encode(item)
            save(data, service: service)
            
        } catch {
            assertionFailure("Fail to encode item for keychain: \(error)")
        }
    }
    
    func read<T>(service: String, type: T.Type) -> T? where T : Codable {
        
        // Read item data from keychain
        guard let data = read(service: service) else {
            return nil
        }
        
        // Decode JSON data to object
        do {
            let item = try JSONDecoder().decode(type, from: data)
            return item
        } catch {
            assertionFailure("Fail to decode item for keychain: \(error)")
            return nil
        }
    }
    
    func delete(service: String) {
        
        let query = [
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecClass: kSecClassGenericPassword,
        ] as CFDictionary
        
        // Delete item from keychain
        SecItemDelete(query)
    }
}

extension KeychainWrapper {
    private func save(_ data: Data, service: String) {
        
        // Create query
        let query = [
            kSecValueData: data,
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
        ] as CFDictionary
        
        // Add data in query to keychain
        let status = SecItemAdd(query, nil)
        
        if status != errSecSuccess {
            // Print out the error
            print("Error: \(status)")
        }
        
        if status == errSecDuplicateItem {
            // Item already exist, thus update it.
            let query = [
                kSecAttrService: service,
                kSecAttrAccount: account,
                kSecClass: kSecClassGenericPassword,
            ] as CFDictionary

            let attributesToUpdate = [kSecValueData: data] as CFDictionary

            // Update existing item
            SecItemUpdate(query, attributesToUpdate)
        }
    }
    
    private func read(service: String) -> Data? {
        
        let query = [
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecClass: kSecClassGenericPassword,
            kSecReturnData: true
        ] as CFDictionary
        
        var result: AnyObject?
        SecItemCopyMatching(query, &result)
        
        return (result as? Data)
    }
}
