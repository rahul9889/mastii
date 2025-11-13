//
//  AppHelper.swift
//  altb
//
//  Created by Shubhasheesh Patel on 03/11/22.
//

import Foundation


class AppHelper: NSObject {
    
    class func getRangeOfSubString(subString: String, fromString: String) -> NSRange {
        let sampleLinkRange = fromString.range(of: subString)!
        let startPos = fromString.distance(from: fromString.startIndex, to: sampleLinkRange.lowerBound)
        let endPos = fromString.distance(from: fromString.startIndex, to: sampleLinkRange.upperBound)
        let linkRange = NSMakeRange(startPos, endPos - startPos)
        return linkRange
    }
    class func isValidPhone(phone: String) -> Bool {
        let phoneRegex = "^[0-9+]{0,1}+[0-9]{5,16}$"
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phoneTest.evaluate(with: phone)
    }
    
    class func isValidEmail(email: String) -> Bool {
        let emailRegEx = "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: email)
    }
    class func isValidPassword(password: String) -> Bool {
        let passwordRegex =
        "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[d$@$!%*?&#])[A-Za-z\\dd$@$!%*?&#]{8,}"
        let passwordText = NSPredicate(format: "SELF MATCHES %@", passwordRegex)
        return passwordText.evaluate(with: password)
    }
    
    class func getUserData() -> LoginUser? {
        if let data = UserDefaults.standard.data(forKey: "userData") {
            do {
                let response = try JSONDecoder().decode(LoginUser.self, from: data)
                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                return response
            }catch {
                Utils.removedLoggedInInformation()

                return nil
            }
        }
        return nil
    }
}
