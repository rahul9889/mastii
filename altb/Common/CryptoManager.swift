//
//  CryptoManager.swift
//  Agnity Defend
//
//  Created by Rajeev on 15/07/21.
//

import UIKit
import CommonCrypto
import CryptoSwift

class CryptoManager {
    
    
    /// Initialize AES with variant calculated out of key length:
    /// - 16 bytes (AES-128)
    /// - 24 bytes (AES-192)
    /// - 32 bytes (AES-256)
    ///
    /// - parameter key:       Key. Length of the key decides on AES variant.
    /// - parameter iv:        Initialization Vector (Optional for some blockMode values)
    /// - parameter blockMode: Cipher mode of operation
    /// - parameter padding:   Padding method. .pkcs7, .noPadding, .zeroPadding, ...
    ///

    
    static let sharedInstance: CryptoManager = {
        return CryptoManager()
    }()
    
    private init(){}
    
    func encryptData(_ data: Data, iv: String, key: String) -> String?{
        do{
            let encodedData = try data.aesEncrypt(key: key, iv:iv)
            let encryptedString = encodedData.base64EncodedString()
            return encryptedString
        }catch{
            return nil
        }
    }
    
    func decryptData(_ data: Data, iv: String, key:String) -> Data?{
        do{
            let decodedData = try data.aesDecrypt(key: key, iv: iv)
            return decodedData
        }catch{
            return nil
        }
    }
    
    func decryptString(_ data: Data,iv: String, key: String)-> String?{
        if let data = self.decryptData(data, iv: iv, key: key) {
            let str = String(decoding: data, as: UTF8.self)
            return str
        }
        return nil
    }
}

extension Data {
    func aesEncrypt(key: String, iv: String) throws -> Data{
        
        print("AES Key: \(key)")
        print("AES iv: \(iv)")
        let enc = try AES(key: Array(key.utf8), blockMode: CBC(iv: Array(iv.utf8)), padding: .pkcs5).encrypt(self.bytes)
        let encryptedData = Data(enc)
        return encryptedData
    }
    
    func aesDecrypt(key: String, iv: String) throws -> Data {
        print("AES Key: \(key)")
        print("AES iv: \(iv)")

        let dec = try AES(key: key, iv: iv, padding: .pkcs7).decrypt(self.bytes)
        let decryptedData = Data(dec)
        return decryptedData
    }
}

extension String {

    func sha256() -> String{
        if let stringData = self.data(using: String.Encoding.utf8) {
            return hexStringFromData(input: digest(input: stringData as NSData))
        }
        return ""
    }

    private func digest(input : NSData) -> NSData {
        let digestLength = Int(CC_SHA256_DIGEST_LENGTH)
        var hash = [UInt8](repeating: 0, count: digestLength)
        CC_SHA256(input.bytes, UInt32(input.length), &hash)
        return NSData(bytes: hash, length: digestLength)
    }

    private  func hexStringFromData(input: NSData) -> String {
        var bytes = [UInt8](repeating: 0, count: input.length)
        input.getBytes(&bytes, length: input.length)

        var hexString = ""
        for byte in bytes {
            hexString += String(format:"%02x", UInt8(byte))
        }

        return hexString.substring(to: 32)
    }

}
