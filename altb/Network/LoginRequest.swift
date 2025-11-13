//
//  LoginRequest.swift
//  altb
//
//  Created by Shubhasheesh Patel on 21/10/22.
//

import UIKit
import GoogleSignIn

class LoginRequest {
    func hitSocialLoginRequest(user : GIDGoogleUser, reAuthorizeForExpiredTokenreAttempt : Bool = true,isComingFromSubscription : Bool, completion : @escaping (LoginUser?) -> Void) {
        
        let url = MasterApiData.social
        
        let gmailDetails = ["id": user.userID, "first_name": user.profile?.givenName, "image" : user.profile?.imageURL(withDimension: 120)?.absoluteString ?? "", "last_name": user.profile?.familyName, "gender": "", "link": "", "locale":"", "name": user.profile?.name, "email": user.profile?.email, "location":"", "dob": ""] as [String : Any]
        
        let jsonDataGD = try! JSONSerialization.data(withJSONObject: gmailDetails, options: [])
        let decodedGD = String(data: jsonDataGD, encoding: .utf8)
        
        
        var params : [String:Any] = [String:Any]()
        
        params = ["type" : "social",
                  "provider" : "google",
                  "social" : decodedGD!,
                  "dod" : Utils.getDeviceOtherDetails(),
                  "dd" : Utils.getDeviceDetails(),
                  "device" : "ios"]
        print("Parameters: ", params)
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.hitSocialLoginRequest(user: user,isComingFromSubscription: isComingFromSubscription) { data in
                            completion(data)
                            return
                        }
                    })
                }
                else {
                    completion (nil)
                }
            }
            else if (response?.code == 1) {
                
                guard let res = response?.result else {
                    completion (nil)
                    return
                }
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    print("DECRIPT - \(decript)")
                }
                guard let data = decript.data(using: .utf8) else {return}
                
                do {
                    UserDefaults.standard.set(data, forKey: "userData")
                    UserDefaults.standard.set(true, forKey: "isLoggedIn")
                    UserDefaults.standard.set(true, forKey: "isAgeGroup18")

                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    print("doParse JSONDecoder - \(res)")
               
                    self.getSubscriptionDetail (res: res, isComingFromSubscription: isComingFromSubscription)

                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
                
                
            }else {
                completion (nil)
            }
        }
    }
    
    func checkLogginAllowed () {
        if let userId = Globals.loggedInUser?.id,
            let devices = Globals.activeSubscribe?.packages_list.first?.device_restriction,
           let type = Globals.activeSubscribe?.packages_list.first?.restriction_type {
            DispatchQueue.global().async {
                
                HomeRequest().ifAllowedDevice(userId: "\(userId)", type: type, devices: devices) { (status, error) in
                    
                    if ( status == false ) {
                        
                        DispatchQueue.main.async {
                          
                            let story = UIStoryboard(name: "Login", bundle: nil)
                            if let vc = story.instantiateViewController(withIdentifier: "ClearDeviceViewController") as? ClearDeviceViewController {
                                vc.modalPresentationStyle = .overCurrentContext
                                vc.modalTransitionStyle = .crossDissolve
                                
                                if let topController = UIApplication.topViewController() {
                                    print("The view controller you're looking at is: \(topController)")
                                    if topController.isKind(of: ClearDeviceViewController.self) == false
                                    {
                                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                           
                                        })
                                    }
                                }
                            }
                        }
                    }
                    else {
                     
                        DispatchQueue.main.async {
                            AppDelegate().setAllSetting()
                            SceneDelegate.getSceneDelegate().showDashboard()
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "SubscribeInfoNotification"), object: nil, userInfo: nil)
                        }
                    }
                }
            }
        }
    }
    
    func hitFacebookLoginRequest(userData : NSDictionary,isComingFromSubscription : Bool, reAuthorizeForExpiredTokenreAttempt : Bool = true, completion : @escaping (LoginUser?) -> Void) {
        
        let url = MasterApiData.social
        
        let fbDetails = ["id": userData["id"] as! String,
                            "first_name": userData["name"] as! String,
                            "last_name": "",
                            "gender": "",
                            "link": "",
                            "locale":"",
                            "name": userData["name"] as! String ,
                            "email": userData["email"] as! String,
                            "location":"","dob": ""]
        
        let jsonDataGD = try! JSONSerialization.data(withJSONObject: fbDetails, options: [])
        let decodedGD = String(data: jsonDataGD, encoding: .utf8)
        
        
        var params : [String:Any] = [String:Any]()
        
        params = ["type" : "social",
                  "provider" : "facebook",
                  "social" : decodedGD!,
                  "dod" : Utils.getDeviceOtherDetails(),
                  "dd" : Utils.getDeviceDetails(),
                  "device" : "ios"]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.hitFacebookLoginRequest(userData: userData, isComingFromSubscription: isComingFromSubscription) { data in
                            completion(data)
                            return
                        }
                    })
                }
                else {
                    completion (nil)
                }
            }
            else if (response?.code == 1) {
                
                guard let res = response?.result else {
                    completion (nil)
                    return
                }
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                guard let data = decript.data(using: .utf8) else {return}
                do {
                    UserDefaults.standard.set(data, forKey: "userData")
                    UserDefaults.standard.set(true, forKey: "isLoggedIn")
                    UserDefaults.standard.set(true, forKey: "isAgeGroup18")


                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    print("doParse JSONDecoder - \(res)")
                
                    self.getSubscriptionDetail (res: res, isComingFromSubscription: isComingFromSubscription)

                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
            }else {
                completion (nil)
            }
        }
    }
    
    
    
    
    func hitAppleLoginRequest(userId : String, email: String,isComingFromSubscription : Bool, completion : @escaping (LoginUser?) -> Void) {
        
        let url = MasterApiData.social
        
        let appleDetails = ["id": userId,
                            "first_name": "",
                            "last_name": "",
                            "gender": "",
                            "link": "",
                            "locale":"",
                            "name": "",
                            "email": email,
                            "location":"","dob": ""]
        
        let jsonDataGD = try! JSONSerialization.data(withJSONObject: appleDetails, options: [])
        let decodedGD = String(data: jsonDataGD, encoding: .utf8)
        
        
        var params : [String:Any] = [String:Any]()
        
        params = ["type" : "social",
                  "provider" : "apple",
                  "social" : decodedGD!,
                  "dod" : Utils.getDeviceOtherDetails(),
                  "dd" : Utils.getDeviceDetails(),
                  "device" : "ios"]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitAppleLoginRequest(userId: userId, email: email, isComingFromSubscription: isComingFromSubscription) { data in
                            completion(data)
                            return
                        }
                    })
                }
                else {
                    completion (nil)
                }
            }
            else if (response?.code == 1) {
                                
                guard let res = response?.result else {
                    completion (nil)
                    return
                }
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                guard let data = decript.data(using: .utf8) else {return}
                
                do {
                    UserDefaults.standard.set(data, forKey: "userData")
                    UserDefaults.standard.set(true, forKey: "isLoggedIn")
                    UserDefaults.standard.set(true, forKey: "isAgeGroup18")

                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    print("doParse JSONDecoder - \(res)")
               
                    self.getSubscriptionDetail (res: res, isComingFromSubscription: isComingFromSubscription)

                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
            }else {
                completion (nil)
            }
        }
    }
    
    func hitLookRequest(contact : String, type:String, reAuthorizeForExpiredTokenreAttempt : Bool = true,completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.lookup
        var params = [String:String]()
        if type == "phone"{
            params = ["phone" : contact]
        }else{
            params = ["email" : contact]
        }
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let error = response?.error {
                print(params)
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitLookRequest(contact: contact, type: type) { status, error in
                            completion(status, error)
                            return
                        }
                    })
                }
                else {
                    completion (false, response?.error)
                }
            }
            else if (response?.code == 1) {
                print(response)
                Globals.LookUpuserId = response?.user_id ?? 0
//                Globals.isloggedIn = true
                completion(true, response?.error)
            }else {
                completion(false, response?.result)
            }
        }
    }
    
    
    func hitLoginRequest(email : String,
                         password : String,
                         name: NameDetail?,
                         gender: String,
                         location: String,
                         dob: String,
                         latitude: String,
                         longitude: String,
                         isAlreadyLoginUser : Bool,
                         isChecked: Bool,
                         isComingFromSubscription : Bool,
                         reAuthorizeForExpiredTokenreAttempt : Bool = true,completion : @escaping (LoginUser?) -> Void) {
        
        var endPoint = ""
        
        if isAlreadyLoginUser {
            endPoint = MasterApiData.login
        }else{
            endPoint = MasterApiData.add
            
        }
        var params = [String : Any]()

        if isChecked{
           
            params = ["email" : email,
                      "password" : password,
                      "devicedetail" : Utils.getDeviceDetails(),
                      "first_name" : name?.firstName ?? "",
                      "name": name?.fullName ?? "",
                      "state": location,
                      "address": location,
                      "lat": latitude,
                      "long": longitude,
                      "phone" : "",
                      "device_other_detail" : Utils.getDeviceOtherDetails(),"age_concent": 1] as [String : Any]
            
            
            
            
//            params = ["email" : email,
//                      "password" : password,
//                      "devicedetail" : Utils.getDeviceDetails(),
//                      "first_name" : name?.firstName ?? "",
//                      "last_name" : name?.lastName ?? "",
//                      "name": name?.fullName ?? "",
//                      "phone" : "",
//                      "gender": gender,
//                      "state": location,
//                      "address": location,
//                      "lat": latitude,
//                      "long": longitude,
//                      "dob": dob,
//                      "device_other_detail" : Utils.getDeviceOtherDetails(),"age_concent": 1, "check_sms": 1, "check_email": 1, "check_push": 1, "check_whatsapp": 1] as [String : Any]
        }else{
            params = ["email" : email,
                      "password" : password,
                      "devicedetail" : Utils.getDeviceDetails(),
                      "first_name" : name?.firstName ?? "",
                      "name": name?.fullName ?? "",
                      "state": location,
                      "address": location,
                      "lat": latitude,
                      "long": longitude,
                      "phone" : "",
                      "device_other_detail" : Utils.getDeviceOtherDetails(),"age_concent": 0] as [String : Any]
            
            
//            params = ["email" : email,
//                      "password" : password,
//                      "devicedetail" : Utils.getDeviceDetails(),
//                      "first_name" : name?.firstName ?? "",
//                      "last_name" : name?.lastName ?? "",
//                      "name": name?.fullName ?? "",
//                      "phone" : "",
//                      "gender": gender,
//                      "state": location,
//                      "address": location,
//                      "lat": latitude,
//                      "long": longitude,
//                      "dob": dob,
//                      "device_other_detail" : Utils.getDeviceOtherDetails(),"age_concent": 0, "check_sms": 0, "check_email": 0, "check_push": 0, "check_whatsapp": 0] as [String : Any]
        }
        
        print(params)
        let auth = Globals.userAuth
        
        
        HTTP.doPost(urlString: endPoint, authorization: auth, params:params as [String : Any]) { response,  error in
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitLoginRequest(email: email, password: password, name: name, gender: gender, location: location, dob: dob, latitude: latitude, longitude: longitude, isAlreadyLoginUser: isAlreadyLoginUser, isChecked: isChecked, isComingFromSubscription: isComingFromSubscription, reAuthorizeForExpiredTokenreAttempt: false) { data in
                         
                            completion(data)
                            return
                        }
                    })
                }
                else {
                    completion (nil)
                }
            }
            else if (response?.code == 1) {
                guard let res = response?.result else {return}
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    print("DECRIPT - \(decript)")
                }
                guard let data = decript.data(using: .utf8) else {return}
                do {
                    UserDefaults.standard.set(data, forKey: "userData")
                    UserDefaults.standard.set(true, forKey: "isLoggedIn")
                    UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                    UserDefaults.standard.set(false, forKey: "isAutoPlay")
                    
                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    print("doParse JSONDecoder - \(res)")
                    res.password = password
               
                    if let d = UserDefaults.standard.data(forKey: "userData") {
                        do {
                            if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                                print(jsonObjects)
                                jsonObjects["password"] = password
                                let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                                UserDefaults.standard.set(data, forKey: "userData")
                            }
                        }catch {
                        }
                    }
                    
                    Globals.loggedInUser = res
                    Globals.loggedInUser?.password = password
                    
                    if Globals.loggedInUser?.is_parental == 1 {
                        Globals.isParentalLockEnabled = true
                        UserDefaults.standard.set(Globals.isParentalLockEnabled, forKey: "isParentalLockEnabled")
                    }
                    else {
                        Globals.isParentalLockEnabled = false
                        UserDefaults.standard.set(Globals.isParentalLockEnabled, forKey: "isParentalLockEnabled")
                    }
                    
                    
                    Globals.isloggedIn = true
                    Globals.isSubscribe = false
                    self.getSubscriptionDetail (res: res, isComingFromSubscription: isComingFromSubscription)
                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
            }else {
                completion(nil)
            }
        }
    }

    func getSubscriptionDetail (res : LoginUser,isComingFromSubscription : Bool) {
        
        DispatchQueue.global(qos: .background).async {
            
            // Background Thread
            HTTPRequests.getSubscribedPackage { response in
                if let res = response {
                    Globals.isloggedIn = true
                    Globals.activeSubscribe = res
                    Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                    if Globals.isSubscribe == true {
                        self.checkLogginAllowed()
                    }
                    if Globals.isSubscribe{
                        UserDefaults.standard.set(false, forKey: "isAutoPlay")
                        Globals.isAutoPlay = false
                    }
                    else {
                        DispatchQueue.main.async {
                            AppDelegate().setAllSetting()
                            if isComingFromSubscription == false{
                                
                                SceneDelegate.getSceneDelegate().showDashboard()
                            }
                           
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "SubscribeInfoNotification"), object: nil, userInfo: nil)
                        }
                    }
                }
                else {
                    DispatchQueue.main.async {
                        AppDelegate().setAllSetting()
                        if isComingFromSubscription == false{
                            SceneDelegate.getSceneDelegate().showDashboard()
                        }
                    }
                }
            }
        }
    }
    
    func getSubscriptionDetailNew(res : LoginUser, completionHandler: @escaping (_ success:Bool) -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            
            // Background Thread
            HTTPRequests.getSubscribedPackage { response in
                if let res = response {
                    Globals.isloggedIn = true
                    Globals.activeSubscribe = res
                    Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                    if Globals.isSubscribe == true {
                        self.checkLogginAllowed()
//                        completionHandler(false)
                    }
                    else {
                        completionHandler(true)
                    }
                }
                else {
                    completionHandler(false)
//                    DispatchQueue.main.async {
//                        SceneDelegate.getSceneDelegate().showDashboard()
//                    }
                }
            }
        }
    }
    
//    func moveToPaymentScreen() {
//        let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptionPaymentViewController") as? SubscriptionPaymentViewController
//        vc?.package = self.package
//        self.navigationController?.pushViewController(vc!, animated: true)
//    }
    
    func getSubscriptionDetailNew() {
        
        DispatchQueue.global(qos: .background).async {
            
            // Background Thread
            HTTPRequests.getSubscribedPackage { response in
                if let res = response {
                    if response?.packages_list.count ?? 0 > 0{
                        DispatchQueue.main.async {
                            UIApplication.shared.open(URL(string: "https://apps.apple.com/account/subscriptions")!, options: [:], completionHandler: nil)
                        }
                    }else{
                        Utils.showAlert(message: "You have not subscribed any package yet") {
                            print("Hello")
                        }
                    }
                }
                else {
                    print("Error")
                }
            }
        }
    }
    
    func userLink(reAuthorizeForExpiredToken  reAttempt : Bool = true, user_id : String, email : String, completion : @escaping (String?, String?) -> Void) {

        let url = MasterApiData.forgot_link
        
        let params = ["user_id" : user_id,
                      "email" : email]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let resp = response {
                
                if let error = resp.error {
                    
                    if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.userLink(reAuthorizeForExpiredToken: false, user_id: user_id, email: email) { response, string in
                            completion(response, error)
                            return
                            }
                        })
                    }
                    else {
                        completion ( nil, error)
                    }
                }
                else if (resp.code == 1) {
                    guard (response?.msg) != nil else {
                        completion ( nil, resp.error)
                        return
                    }
                    completion(response?.msg, nil)
                }
                else {
                    completion ( nil, resp.error)
                }
            }
        }
    }
    
    func hitOtpRequest(phone : String, countryCode : String, reAuthorizeForExpiredTokenreAttempt : Bool = true,completion : @escaping (LoginUser?) -> Void) {
        
        let url = MasterApiData.login_phone
        
        let params = ["country_code" : countryCode,
                      "device" : "ios",
                      "phone" : phone,
                      "type" : "phone",
                      "dd" : Utils.getDeviceDetails(),
                      "dod" : Utils.getDeviceOtherDetails()]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitOtpRequest(phone: phone, countryCode: countryCode) { data in
                            
                            completion(data)
                            return
                        }
                    })
                }
                else {
                    completion ( nil)
                }
            }
            else if (response?.code == 1) {
                guard let res = response?.result else {return}
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                print("decript - \(decript)")

                guard let data = decript.data(using: .utf8) else {return}
                do {
                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    print("doParse JSONDecoder - \(res)")
                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
            }
            else if (response?.code == 0) || response?.result?.lowercased() == "too many requests"{
                Utils.showAlert(message: "Your OTP limit has been exceeded. Please try again after 24 hours", completion: nil)
                
            }
        }
    }
    
    func hitOtpRequestNew(phone : String, gender: String, dob: String, state: String, isChecked: Bool, countryCode : String, reAuthorizeForExpiredTokenreAttempt : Bool = true,completion : @escaping (LoginUser?) -> Void) {
        
        let url = MasterApiData.login_phone
        var params = [String : Any]()
        if isChecked{
            params = ["country_code" : countryCode,
                      "device" : "ios",
                      "phone" : phone,
                      "type" : "phone",
                      "dd" : Utils.getDeviceDetails(),
                      "dod" : Utils.getDeviceOtherDetails(), "gender": gender, "dob": dob, "state": state, "check_sms": 1, "check_email": 1, "check_push": 1, "check_whatsapp": 1] as [String : Any]
        }else{
            params = ["country_code" : countryCode,
                      "device" : "ios",
                      "phone" : phone,
                      "type" : "phone",
                      "dd" : Utils.getDeviceDetails(),
                      "dod" : Utils.getDeviceOtherDetails(), "gender": gender, "dob": dob, "state": state, "check_sms": 0, "check_email": 0, "check_push": 0, "check_whatsapp": 0] as [String : Any]
        }
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitOtpRequestNew(phone: phone, gender: gender, dob: dob, state: state, isChecked: isChecked, countryCode: countryCode) { data in
                            
                            completion(data)
                            return
                        }
                    })
                } else {
                    completion ( nil)
                }
            } else if (response?.code == 1) {
                guard let res = response?.result else {return}
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                print("decript - \(decript)")
                
                guard let data = decript.data(using: .utf8) else {return}
                do {
                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    print("doParse JSONDecoder - \(res)")
                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
            }
        }
    }
    
    func hitVerifyOtp(loginModel : LoginUser? = nil, otp : String, userId : Int64  = 0, type : String,isComingFromSubscription : Bool,completion : @escaping (LoginUser?) -> Void) {
        
        let url = MasterApiData.verify_otp
        
        let params = ["user_id" : "\(loginModel?.id ?? userId)",
                      "otp" : otp,
                      "device" : "ios",
                      "type" : type
        ]
        let auth = Globals.userAuth

        print("hitVerifyOtp:-", url)
        print("hitVerifyRequest:-", params)
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.hitVerifyOtp(loginModel : loginModel, otp: otp, type : type,isComingFromSubscription: isComingFromSubscription){ (response) in
                            completion (response)
                            return
                        }
                    })
                }
                else {
                    completion ( nil)
                }
            }
            else if (response?.code == 1) {
                guard let res = response?.result else {return}
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                guard let data = decript.data(using: .utf8) else {return}
                do {
                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    if loginModel != nil {
                        UserDefaults.standard.set(data, forKey: "userData")
                        UserDefaults.standard.set(true, forKey: "isLoggedIn")
                        UserDefaults.standard.set(true, forKey: "isAgeGroup18")

                        print("doParse JSONDecoder - \(res)")
                        
                        Globals.loggedInUser = res
                                                
                        if Globals.loggedInUser?.is_parental == 1 {
                            Globals.isParentalLockEnabled = true
                        }
                        else {
                            Globals.isParentalLockEnabled = false
                        }
                        UserDefaults.standard.set(Globals.isParentalLockEnabled, forKey: "isParentalLockEnabled")
                        Globals.isloggedIn = true
                        Globals.isSubscribe = false
                        self.getSubscriptionDetail (res: res, isComingFromSubscription: isComingFromSubscription)

                    }
                    completion (res)
                } catch {
                    completion ( nil)
                }
            }else {
                completion ( nil)
            }
        }
    }
    
    func hitResendOtp(/*userID : String,*/ contactNo: String, type: String, reAuthorizeForExpiredTokenreAttempt : Bool = true, completion : @escaping (Bool) -> Void) {
        
        let url = MasterApiData.resend_otp
        var params = [String: Any]()
        if type == "phone"{
//            params = ["user_id" : "\(userID)",
//                          "type" : "mobile",
//                          "value" : "\(contactNo)"]
         
            params = [/*"user_id" : "\(userID)",*/
                      "type" : "phone",
                      "device" : "ios",
                      "mode" : "resend",
                      "value" : "\(contactNo)"]
            
            
            
        }else{
//            params = ["user_id" : "\(userID)",
//                          "type" : "mail",
//                          "value" : "\(contactNo)"]
            params = [/*"user_id" : "\(userID)",*/
                      "type" : "mail",
                      "device" : "ios",
                      "mode" : "resend",
                      "value" : "\(contactNo)"]
        }
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitResendOtp(/*userID: userID, */contactNo: contactNo, type: type) { response in
                            completion (response)
                            return
                        }
                    })
                }
                else {
                    completion ( false)
                }
            }
            else if (response?.code == 1) {
                completion(true)
            }else {
                guard let error = response?.error else {return}
                Utils.showAlert(message: error, completion: nil)
                completion(false)
            }
        }
    }
    
    func hitLogout(userID : String, logout_type: String, reAuthorizeForExpiredTokenreAttempt : Bool = true, completion : @escaping (Bool) -> Void) {
        
        let url = MasterApiData.logout
        
        let deviceID = UIDevice.current.identifierForVendor?.uuidString
        let params = ["user_id" : "\(userID)",
                      "type" : logout_type,
                      "device_unique_id" : "\(deviceID ?? "")"]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitLogout(userID: userID, logout_type:logout_type, completion: { response in
                            completion (response)
                            return
                        })
                    })
                }
                else {
                    completion ( false)
                }
            }
            else if (response?.code == 1) {
                completion(true)
            }else {
                guard let error = response?.error else {return}
                Utils.showAlert(message: error, completion: nil)
                completion(false)
            }
        }
    }
    
    func hitForgotPassword(userID: String, email : String, type: String, reAuthorizeForExpiredTokenreAttempt : Bool = true,completion : @escaping (Bool,String) -> Void) {
        
        let url = MasterApiData.forgot
        
//        let params = ["email" : email, "type" : type]
        let params = ["value" : email,
                      "type" : "mail",
                      "device" : "ios",
                      "user_id" : userID,
                        "mode" : "forgot" ]
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitForgotPassword(userID: String(userID), email: email, type: type) { status, result in
                            completion(status, result)
                            return
                        }
                    })
                }
                else {
                    completion (false, response?.error ?? "")
                }
            }
            else if (response?.code == 1) {
                completion (true, response?.result ?? "")
            }else {
                completion (false, response?.error ?? "")

            }
        }
    }
    
    func hitResetPassword(loginModel : LoginUser? = nil, newPassword : String,  reAuthorizeForExpiredTokenreAttempt : Bool = true,completion : @escaping (Bool) -> Void) {
        
        let url = MasterApiData.reset_password
        
        let deviceID = UIDevice.current.identifierForVendor?.uuidString

        let params = ["newpassword" : newPassword,
                      "uid" : "\(loginModel?.id ?? 0)",
                      "device_unique_id" : "\(deviceID ?? "")"]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.hitResetPassword(loginModel: loginModel, newPassword: newPassword){ (status) in
                            completion(status)
                            return
                        }
                    })
                }
                else {
                    completion (false)
                }
            }
            else if (response!.code == 1) {
                completion(true)
            }else {
                Utils.showAlert(message: response?.error ?? "", completion: nil)
                completion (false)
            }
        }
    }
}

