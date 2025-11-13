//
//  HTTPRequests.swift
//  altb
//
//  Created by Rajeev Sharma on 08/10/22.
//

import Foundation
import UIKit
import Alamofire

class HTTPRequests {
    /*
     * Search content by text/tag
     * Checked Working
     */
    

    static func searchContentByTag(reAuthorizeForExpiredToken  reAttempt : Bool = true,searchTag : String, maxCount:String,offSet:String, completion : @escaping (APIResponse?) -> Void) {
        
        let encodedString = searchTag.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "!*'();:@&=+$,/?%#[]{} ").inverted)
        if Globals.kDebugLoggingEnable {
            print("encodedString - \(encodedString ?? "")")
        }
//        let url = Constants.server.url + ServerEndPoints.searchByTag + "current_offset/" + offSet + "/max_counter/" + maxCount + "/search_tag/" + "\(encodedString ?? "")"
        let url = MasterApiData.searchByTag + "current_offset/" + offSet + "/max_counter/" + maxCount + "/search_tag/" + "\(encodedString ?? "")"
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""
        }
        print("searchUrl:-", url)
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion (nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelSearchData.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.searchContentByTag(searchTag: searchTag, maxCount: maxCount, offSet: offSet) { response in
                            if response is ModelSearchData {
                                
                                completion(response)
                            }
                            else {
                                completion(nil)
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
        }
    }
    
    static func getShowsDetails(reAuthorizeForExpiredToken  reAttempt : Bool = true, maxCount:String,offSet:String, catId: String, completion : @escaping (APIResponse?) -> Void) {
        
        let url = MasterApiData.searchByTag + "current_offset/" + offSet + "/max_counter/12" + "/cat_id/" + catId
        
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        print("loadMoreShowApiUrl:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion (nil)
            }
            else {
                let ( model, parseError, tokenExpired) = HTTP.doParse(response: response!, type: ModelShowData.self)
                if let e = parseError {
                    completion(nil)
                }
                else if let modelM = model {
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getShowsDetails(maxCount: maxCount, offSet: offSet, catId: catId) { response in
                            if response is ModelShowData {
                                
                                completion(response)
                            }
                            else {
                                completion(nil)
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
        }
    }

    /*
     * Transaction History
     * Checked Working
     */

    static func userTransactionHistory(reAuthorizeForExpiredToken  reAttempt : Bool = true, u_id : String, completion : @escaping ([ModelTransactionHistory]?) -> Void) {
        
        let url = MasterApiData.billing_history + u_id
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""
            print("returnValue",returnValue)


        }
        print("url",url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: u_id) {
                            response in
                            if let res = response {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController userTransactionHistory - \(res)")
                                }
                            }
                        }
                    })
                    return
                }
                return
            }
            else if (response?.code == 1) {
                if let res = response?.result {
                    if Globals.kDebugLoggingEnable {
                        print("doParse result - \(String(describing: response?.result))")
                    }
                    let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT - \(decript)")
                        
                    }
                    
                    
                    if let data = decript.data(using: .utf8) {
                        
                        do {
                            let res = try JSONDecoder().decode(ModelTransactions.self, from: data)
                            if Globals.kDebugLoggingEnable {
                                print("doParse JSONDecoder - \(res)")
                            }
                            completion ( res.billing_history)
                        }
                        catch {
                            if Globals.kDebugLoggingEnable {
                                print("doParse JSONDecoder error - \(error)")
                            }
                            completion ( nil)
                        }
                    }
                    else {
                        print("no data from utf8")
                        completion ( nil)
                    }                }
                else {
                    print("Response code 1 BUT result not found")
                    completion ( nil)
                }
            }
            else {
                completion ( nil)
            }
        }
    }
    
    /*
     * Continue watching API
     * Checked Working
     */
	static func getContinueWatchingList(reAuthorizeForExpiredToken  reAttempt : Bool = true, u_id : String, offset:String, maxCount: String, completion : @escaping (APIResponse?) -> Void) {
        
        let url = MasterApiData.Continue_userrelated + offset + "/type/watching/user_id/" + u_id + "/max_counter/" + maxCount
		
//		"content/userrelated_content/device/ios/current_offset/0/type/watching/user_id/"
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelContinueWatching.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getContinueWatchingList(reAuthorizeForExpiredToken: true, u_id: u_id, offset:offset, maxCount: maxCount) {
                            response in
                            if let res = response as? ContentResponse {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getContinueWatchingList - \(res.cat)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
            
        }
    }
    
    /*
     *  Watchlist API
     *  Checked Working
     */
    static func getWatchList(reAuthorizeForExpiredToken  reAttempt : Bool = true, u_id : String, completion : @escaping (APIResponse?) -> Void) {
        
        let url = MasterApiData.userrelated + u_id + "/max_counter/10"
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelRecommended.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getWatchList(reAuthorizeForExpiredToken: true, u_id: u_id) {
                            response in
                            if let res = response as? ContentResponse {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getContinueWatchingList - \(res.cat)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
        }
    }

    
    /*
     *  Recommended Content API
     *  Checked Working
     */
    static func getRecommendedContentList(reAuthorizeForExpiredToken  reAttempt : Bool = true, u_id : String, completion : @escaping (APIResponse?) -> Void) {
        
        var url = ""
        if u_id.isEmpty {
            url = MasterApiData.recomended
        }
        else {
            url = MasterApiData.recomended + "/" + u_id
        }
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ContentResponse.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getRecommendedContentList(reAuthorizeForExpiredToken: true, u_id: u_id) {
                            response in
                            if let res = response as? ContentResponse {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getRecommendedContentList - \(res.cat)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)

                }
            }
            
        }
    }
    
    /*
     *  Recent Content API
     *  Checked Working
     */
    static func getRecentContentList(reAuthorizeForExpiredToken  reAttempt : Bool = true, u_id : String, maxCount:String, offSet:String, completion : @escaping (APIResponse?) -> Void) {
        
        let url = MasterApiData.recent_search + "/current_offset/" + offSet + "/max_counter/" + maxCount + "/uid/" + u_id

        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelSearchData.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getRecentContentList(reAuthorizeForExpiredToken: true, u_id: u_id, maxCount: maxCount, offSet: offSet) {
                            response in
                            if let res = response as? ModelSearchData {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getRecentContentList - \(res.search_content)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
        }
    }
    
    /*
     *  Popular Content API
     *  Checked Working
     */
    static func getPopularContentList(reAuthorizeForExpiredToken  reAttempt : Bool = true,maxCount:String, offSet:String, completion : @escaping (APIResponse?) -> Void) {
        
        let url = MasterApiData.getPopularSearch + "/current_offset/" + offSet + "/max_counter/" + maxCount

        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""
        }
        
        print("getPopularContentList:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelSearchData.self)
                if let modelM = model {
//                    if Globals.kDebugLoggingEnable {
//                        print("DECRIPT modelM - \(modelM)")
//                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getPopularContentList(reAuthorizeForExpiredToken: true, maxCount: maxCount, offSet: offSet) {
                            response in
                            if let res = response as? ModelSearchData {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getPopularContentList - \(res.search_content)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
            
        }
    }

    /*
     *  Subscription packages list API
     *  Checked Working
     */
    static func getSubscriptionInfo(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?) -> Void) {
        
        let url = Constants.server.url + ServerEndPoints.getSubscriptionList

        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ContentResponse.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getSubscriptionInfo(reAuthorizeForExpiredToken: true) {
                            response in
                            if let res = response as? ModelPackageList {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getSubscriptionInfo - \(res.free_days) - \(res.package_list)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
        }
    }
    
    /*
     *  Subscription package used(active) API
     *  Checked Working
     */
    
    
    func getLastPackage(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?, String?) -> Void) {
        
        if let userId = Globals.loggedInUser?.id {
            let url = MasterApiData.last_package_inapp_purchase + "\(userId)"
            
            let auth = Globals.userAuth
            print("last_package_inapp_purchase:-", url)
            HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
                if response == nil{
                    completion(nil, error)
                }else {
                    let ( model, parseError, tokenExpired) = HTTP.doParse(response: response!, type: userLastPackage_Result.self)
                    if let e = parseError {
                        completion(nil, e)
                    }
                    else if let modelM = model {
                        completion(modelM, error)
                    }
                    else if ( tokenExpired && reAttempt ) {
                        
                        AuthorizationRequest.createAuthorizationToken(completion: {
                            self.getLastPackage(reAuthorizeForExpiredToken: false) { (response, error) in
                                completion(response, error)
                            }
                        })
                    }
                    else {
                        completion(nil, error)
                    }
                }
                
            }
        }else {
//            completion ( nil, error)
        }
        
    }
    
    
//    static func getLastPackage(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (userLastPackage?) -> Void) {
//
//        if let userId = Globals.loggedInUser?.id {
//            let url = MasterApiData.last_package_inapp_purchase + "\(userId)"
//
//            var auth = Globals.userAuth
//            if auth == ""
//            {
//                let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
//                auth = returnValue ?? ""
//            }
//            HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
//
//                if let error = response?.error {
//
//                    if error.lowercased() == "token is expired" {
//                        AuthorizationRequest.createAuthorizationToken(completion: {
//                            HTTPRequests.getSubscribedPackage(reAuthorizeForExpiredToken: true) {
//                                response in
//                                if let res = response {
//
//                                    print("ViewController getSubscribedPackage - \(res)")
//                                }
//                            }
//                        })
//                        return
//                    }
//                    return
//                }
//                else if (response?.code == 1) {
//                    if let res = response?.result {
//                        //print("doParse result - \(String(describing: response?.result))")
//
//                        let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
//                        print("DECRIPT - \(decript)")
//
//                        if Globals.kDebugLoggingEnable {
//                            print("DECRIPT - \(decript)")
//                        }
//                        if let data = decript.data(using: .utf8) {
//
//                            do {
//                                let res = try JSONDecoder().decode(userLastPackage.self, from: data)
//                                if Globals.kDebugLoggingEnable {
//                                    print("doParse JSONDecoder - \(res)")
//                                }
//                                completion ( res)
//                            }
//                            catch {
//                                print("doParse JSONDecoder error - \(error)")
//                                completion ( nil)
//                            }
//                        }
//                        else {
//                            print("no data from utf8")
//                            completion ( nil)
//                        }
//                    }
//                    else {
//                        print("Response code 1 BUT result not found")
//                        completion ( nil)
//                    }
//                }
//                else {
//                    completion ( nil)
//                }
//            }
//        }
//        else {
//            completion ( nil)
//        }
//
//    }
    
    
    static func getSubscribedPackage(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (ModelActivePackage?) -> Void) {
        /*
         {"id":850695,"otp":"7861","username":"","first_name":"sidd","last_name":"sam","gender":"Male","location":"","address":"","lat":"","long":"","contact_no":"","dob":"Sat Nov 12","email":"siddggns@gmail.com","about_me":"","age_group":"0-0","image":"","status":"active","option_code":"","provider":"","country":"india","country_code":"","city":"","state":"","is_parental":0,"restriction_level":0,"check_sms":"1","check_email":"1","check_push":"0","check_whatsapp":"0","is_mail_verify":"0"}
         */
        if let userId = Globals.loggedInUser?.id {
            let url = MasterApiData.user_package + "\(userId)"

            var auth = Globals.userAuth
            if auth == ""
            {
                let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
                auth = returnValue ?? ""
            }
            HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
                
                if let error = response?.error {
                    
                    if error.lowercased() == "token is expired" {
                        AuthorizationRequest.createAuthorizationToken(completion: {
                            HTTPRequests.getSubscribedPackage(reAuthorizeForExpiredToken: true) {
                                response in
                                if let res = response {
                                    
                                    print("ViewController getSubscribedPackage - \(res)")
                                }
                            }
                        })
                        return
                    }
                    return
                }
                else if (response?.code == 1) {
                    if let res = response?.result {
                        //print("doParse result - \(String(describing: response?.result))")

                        let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                        print("DECRIPT - \(decript)")

                        if Globals.kDebugLoggingEnable {
                            print("DECRIPT - \(decript)")
                        }
                        if let data = decript.data(using: .utf8) {
                            
                            do {
                                let res = try JSONDecoder().decode(ModelActivePackage.self, from: data)
                                if Globals.kDebugLoggingEnable {
                                    print("doParse JSONDecoder - \(res)")
                                }
                                completion ( res)
                            }
                            catch {
                                print("doParse JSONDecoder error - \(error)")
                                completion ( nil)
                            }
                        }
                        else {
                            print("no data from utf8")
                            completion ( nil)
                        }                }
                    else {
                        print("Response code 1 BUT result not found")
                        completion ( nil)
                    }
                }
                else {
                    completion ( nil)
                }
            }
        }
        else {
            completion ( nil)
        }

    }
    
   
    /*
     *  Liked API
     *
     */
    static func getLikedList(reAuthorizeForExpiredToken  reAttempt : Bool = true, u_id : String, completion : @escaping (APIResponse?) -> Void) {
        
        let url = MasterApiData.userrelated_Liked + u_id + "/max_counter/10"
        var auth = Globals.userAuth
        if auth == ""
        {
            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
            auth = returnValue ?? ""

        }
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ContentResponse.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        HTTPRequests.getLikedList(reAuthorizeForExpiredToken: true, u_id: u_id) {
                            response in
                            if let res = response as? ContentResponse {
                                if Globals.kDebugLoggingEnable {
                                    print("ViewController getContinueWatchingList - \(res.cat)")
                                }
                            }
                        }
                    })
                }
                else {
                    completion(nil)
                }
            }
            
        }
    }
   
//    /*
//     * Parental control API to restrict content
//     * POST
//     */
//    static func setParentalControl(userId: String, pin: String, statue: String, completionHandler: @escaping (APIResponse?) -> Void) {
//
//        let url = URL(string: Constants.server.url + ServerEndPoints.postCreateParentalControllerPin)
//        guard let requestUrl = url else { fatalError() }
//
//        var request = URLRequest(url: requestUrl)
//        request.httpMethod = HttpMethod.post.rawValue
//
//        let apiRequest = createParentalControlPinRequest(u_id: userId, pin: pin, status: statue)
//        let parameters = try! JSONEncoder().encode(apiRequest)
//
//        request.httpBody = parameters
//
//        var auth = Globals.userAuth
//        if auth == ""
//        {
//            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
//            auth = returnValue ?? ""
//
//        }
//        request.setValue(auth, forHTTPHeaderField: "Authorization")
//
//        print("\(request.httpMethod ?? "") \(String(describing: request.url))")
//        let str = String(decoding: request.httpBody!, as: UTF8.self)
//        print("BODY \n \(str)")
//        print("HEADERS \n \(String(describing: request.allHTTPHeaderFields))")
//
//        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
//            if let error = error {
//                print("Error : \(error.localizedDescription)")
//                completionHandler(nil)
//
//            }
//
//            guard let httpResponse = response as? HTTPURLResponse,
//                  (200...299).contains(httpResponse.statusCode) else {
//
//                completionHandler(nil)
//
//              return
//            }
//
//            if let d = data {
//
//                do {
//                    let httpRes = try JSONDecoder().decode(HTTPResponse.self, from: d)
//                    print("httpRes: \( httpRes)")
//                    let ( model, _, _) = HTTP.doParse(response: httpRes, type: ContentResponse.self)
//                    if let modelM = model {
//
//                        print("DECRIPT modelM - \(modelM)")
//                        completionHandler(modelM)
//                    }
//                    else {
//                        completionHandler(nil)
//                    }
//
//                } catch  {
//                    print(error)
//                    completionHandler(nil)
//                }
//            }
//        }
//        task.resume()
//    }
    
//    /*
//     * Parental control API to restrict level
//     * POST
//     */
//    static func setParentalControlRestrictLevel(userId: String, pin: String, level: String, completionHandler: @escaping (APIResponse?) -> Void) {
//
//        let url = URL(string: MasterApiData.parental_level)
//        guard let requestUrl = url else { fatalError() }
//
//        var request = URLRequest(url: requestUrl)
//        request.httpMethod = HttpMethod.post.rawValue
//
//        let apiRequest = createParentalControlRestrictionLevelRequest(u_id: userId, pin: pin, level: level)
//        let parameters = try! JSONEncoder().encode(apiRequest)
//
//        request.httpBody = parameters
//
//        var auth = Globals.userAuth
//        if auth == ""
//        {
//            let returnValue: String? = UserDefaults.standard.object(forKey: "key_auth_token") as? String
//            auth = returnValue ?? ""
//
//        }
//        request.setValue(auth, forHTTPHeaderField: "Authorization")
//
//        print("\(request.httpMethod ?? "") \(String(describing: request.url))")
//        let str = String(decoding: request.httpBody!, as: UTF8.self)
//        print("BODY \n \(str)")
//        print("HEADERS \n \(String(describing: request.allHTTPHeaderFields))")
//
//        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
//            if let error = error {
//                print("Error : \(error.localizedDescription)")
//                completionHandler(nil)
//
//            }
//
//            guard let httpResponse = response as? HTTPURLResponse,
//                  (200...299).contains(httpResponse.statusCode) else {
//
//                completionHandler(nil)
//
//              return
//            }
//
//            if let d = data {
//
//                do {
//                    let httpRes = try JSONDecoder().decode(HTTPResponse.self, from: d)
//                    print("httpRes: \( httpRes)")
//                    let ( model, _, _) = HTTP.doParse(response: httpRes, type: ContentResponse.self)
//
//                    if let modelM = model {
//
//                        print("DECRIPT modelM - \(modelM)")
//                        completionHandler(modelM)
//                    }
//                    else {
//                        completionHandler(nil)
//                    }
//
//                } catch  {
//                    print(error)
//                    completionHandler(nil)
//                }
//            }
//        }
//        task.resume()
//    }
    
    //cancel subscription
    static func cancelSubscriptions(reAuthorizeForExpiredToken  reAttempt : Bool = true, subscription_id : String, package_id : String, subscriber_id : String,order_id : String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.cancel_subscription

        var params : [String:Any] = [String:Any]()
        params["subscription_id"] = subscription_id
        params["package_id"] = package_id
        params["subscriber_id"] = subscriber_id
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.cancelSubscriptions(reAuthorizeForExpiredToken: false, subscription_id: subscription_id, package_id: package_id, subscriber_id: subscriber_id, order_id: order_id) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                return
            }
            else if (response?.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.error)
            }
        }
    }
    
    //https://apidev-altb.multitvsolution.com:9011/automatorapi/v10/delete/account/user
//    static func deleteUserAccount(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, description : String, completion : @escaping (Bool, String?) -> Void) {
    static func deleteUserAccount(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, description : String, subject: String,email: String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.delete_account

        var params : [String:Any] = [String:Any]()
        params["uid"] = userId
        params["message"] = description
//        params["device"] = "ios"
        params["subject"] = "delete"
        params["email"] = email          //MARK: for masti
       
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.deleteUserAccount(reAuthorizeForExpiredToken: false, userId: userId, description: description, subject: subject, email: email) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                else {
                    completion ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.error)
            }
        }
    }
    //Add Popular content
    static func AddPopularContent(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.popular_add

        var params : [String:Any] = [String:Any]()
        params["uid"] = userId
        params["cid"] = contentId
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.AddPopularContent(reAuthorizeForExpiredToken: false, userId: userId, contentId: contentId) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                else {
                    completion ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.error)
            }
        }
    }

    static func createTicketWithAttachments(email: String,
                                         query: String,
                                         subQuery: String,
                                         description: String,
                                         file: String,
                                         parameters: [String: Any],
                                         completionHandler: @escaping (Bool) -> Void) {
        
//        let url = "https://payment-ms.altt.studio/freshdesk/contactus"
        let url = "https://payment-ms.altt.studio/freshdesk/contactus"
        
        let headers: HTTPHeaders = [
            "Content-Type": "application/x-www-form-urlencoded"
        ]
        
        AF.request(url, method: .post, parameters: parameters, encoding: URLEncoding.default, headers: headers)
            .responseString { response in
                switch response.result {
                case .success(let responseString):
                    print("createTicketWithParameters response - \(responseString)")
                    completionHandler(true)
                case .failure(let error):
                    print("createTicketWithParameters error - \(error)")
                    completionHandler(false)
                }
            }

    }

    
//    static func createTicketWithAttachments(email: String,
//                                     query: String,
//                                     subQuery: String,
//                                     description: String,
//                                     file: String,
//                                     parameters: [[String: Any]],
//                                     completionHandler: @escaping (Bool) -> Void) {
//
//        let boundary = "Boundary-\(UUID().uuidString)"
//        var body = ""
//
//        for param in parameters {
//            if let paramName = param["key"] as? String, let paramType = param["type"] as? String {
//                body += "--\(boundary)\r\n"
//                body += "Content-Disposition: form-data; name=\"\(paramName)\""
//
//                if let contentType = param["contentType"] as? String {
//                    body += "\r\nContent-Type: \(contentType)"
//                }
//
//                if paramType == "text" {
//                    if let paramValue = param["value"] as? String {
//                        body += "\r\n\r\n\(paramValue)\r\n"
//                    }
//                } else {
//                    if let paramSrc = param["src"] as? String, let fileContent = try? String(contentsOf: URL(fileURLWithPath: paramSrc), encoding: .utf8) {
//                        if let data = fileContent.data(using: .utf8) {
//                            body += "; filename=\"\(paramSrc)\"\r\n"
//                                + "Content-Type: \"content-type header\"\r\n\r\n"
//                            body += data.base64EncodedString()
//                            body += "\r\n"
//                        }
//                    }
//                }
//            }
//        }
//        body += "--\(boundary)--\r\n"
//
//        print("createTicketWithAttachments body - \(body)")
//
//        let postData = body.data(using: .utf8)
//
//        var request = URLRequest(url: URL(string: "https://payment-ms.altt.studio/freshdesk/contactus")!,timeoutInterval: Double.infinity)
//
//        request.addValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
//        request.httpMethod = "POST"
//        request.httpBody = postData
//
//        let task = URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error {
//                print("createTicketWithAttachments error - \(error)")
//                completionHandler(false)
//            } else {
//                if let data = data, let responseString = String(data: data, encoding: .utf8) {
//                    print("createTicketWithAttachments response - \(responseString)")
//                    completionHandler(true)
//                } else {
//                    print("createTicketWithAttachments response data is empty")
//                    completionHandler(false)
//                }
//            }
//        }
//
//        task.resume()
//    }

    
    static func createParentalLock(userId: String, pin: String, statue: String, level:String,parental_id:String,title:String, completionHandler:  @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.parental_add

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        if pin.count > 0 {
            params["pin"] = pin
        }
        params["status"] = statue
        params["device"] = "ios"
        params["level"] = level
        params["parental_id"] = parental_id
        params["title"] = title

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.createParentalLock(userId: userId, pin: pin, statue: statue, level: level, parental_id: parental_id, title: title) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func setParentalControlRestrictLevel(userId: String, pin: String, level: String, title:String,parental_id:String, completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.parental_level

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["pin"] = pin
        params["level"] = level
        params["title"] = title
        params["parental_id"] = parental_id


        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.setParentalControlRestrictLevel(userId: userId, pin: pin, level: level, title: title,parental_id: parental_id) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func validateParentalPin(userId: String, pin: String, completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.parental_validate

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["pin"] = pin

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.validateParentalPin(userId: userId, pin: pin) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.result)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func changeParentalLockWithRestrictLevel(id:String, userId: String, pin: String, level: String, title: String, parentalId: String, completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.parental_change
        
        var params : [String:Any] = [String:Any]()
        params["id"] = id
        params["u_id"] = userId
        params["pin"] = pin
        params["level"] = level
        params["device"] = "ios"
        params["title"] = title
        params["parental_id"] = parentalId


        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {

                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.changeParentalLockWithRestrictLevel(id:id, userId: userId, pin: pin, level: level, title:title, parentalId: parentalId) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.error)
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func forgetParentalLockPin(userId: String, completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.parental_forgot

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["device"] = "ios"

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.forgetParentalLockPin(userId: userId) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func forgetParentalPinResetByValidatingOtp(userId: String,pin: String, completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.parental_reset_pin

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["pin"] = pin
        params["device"] = "ios"

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.forgetParentalLockPin(userId: userId) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    /*
     * Edit Profile
     * POST
     */
    
    static func editProfile(userId: String, email: String, firstName: String, lastName: String, contactNo: String, aboutMe: String, gender: String, ageGroup: String, pic: String, ext: String, keywords: String, address: String, lat: String, long: String,isSms: String, isemail:String, ispush:String, iswhatsapp:String, password:String, dob:String, completionHandler: @escaping (Bool, String?) -> Void) {

        let url = MasterApiData.edit

        var params : [String:Any] = [String:Any]()
        params["id"] = userId
        params["email"] = email
        params["first_name"] = firstName
        params["last_name"] = lastName
        params["contact_no"] = contactNo
        params["about_me"] = aboutMe
        params["gender"] = gender
        params["age_group"] = ageGroup
        params["pic"] = pic
        params["ext"] = ext
        params["keywords"] = keywords
        params["address"] = address
        params["lat"] = lat
        params["long"] = long
//        params["check_sms"] = isSms
//        params["check_email"] = isemail
//        params["check_push"] = ispush
//        params["check_whatsapp"] = iswhatsapp
        params["password"] = password
        params["dob"] = dob
        let loginType = Globals.loggedInUser?.login_type
        params["login_type"] = loginType

        

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.editProfile(userId: userId, email: email, firstName: firstName, lastName: lastName, contactNo: contactNo, aboutMe: aboutMe, gender: gender, ageGroup: ageGroup, pic: pic, ext: ext, keywords: keywords, address: address, lat: lat, long: long, isSms: isSms, isemail: isemail, ispush: ispush, iswhatsapp: iswhatsapp, password: password, dob: dob ) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                
                guard let res = response?.result else {
                    completionHandler ( false, response?.error)
                    return
                }
                var decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    print("DECRIPT - \(decript)")
                }
                if decript.contains("\"login_type\":\"\"") {
                    print("exists")
                    let aString = "\"login_type\":\"\(loginType!)\""
                    decript = decript.replacingOccurrences(of: "\"login_type\":\"\"", with: aString, options: .literal, range: nil)
                    
                }
                
                guard let data = decript.data(using: .utf8) else {return}
                
                do {
                    UserDefaults.standard.set(data, forKey: "userData")
                    UserDefaults.standard.set(true, forKey: "isLoggedIn")
                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    if Globals.kDebugLoggingEnable {
                        print("doParse JSONDecoder - \(res)")
                    }
                    Globals.loggedInUser = res
                    if Globals.loggedInUser?.login_type.count == 0 && loginType != nil {
                        Globals.loggedInUser?.login_type = loginType!
                    }
                    
                    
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
                    
                    Globals.loggedInUser?.password = password
                    
                    print(password, "hgdfghd" , Globals.loggedInUser?.password)
                    
                    //Globals.isParentalLockEnabled = (Globals.loggedInUser?.is_parental == 1) ? true : false
                    if Globals.loggedInUser?.is_parental == 1  {
                        Globals.isParentalLockEnabled = true
                    }
                    else {
                        Globals.isParentalLockEnabled = false
                    }
                    completionHandler ( true, "Done")
                    
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completionHandler ( false, response?.error)
                }
                
                
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func setLinkPhoneNumber(userId: String, phone:String, completionHandler: @escaping (Bool, String?) -> Void) {

        let url = MasterApiData.edit

        var params : [String:Any] = [String:Any]()
        params["id"] = userId
        params["contact_no"] = phone

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.setLinkPhoneNumber(userId: userId, phone: phone) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                
                guard (response?.result) != nil else {
                    completionHandler ( false, response?.error)
                    return
                }
                
                if let d = UserDefaults.standard.data(forKey: "userData") {
                    do {
                        if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                            print(jsonObjects)
                            jsonObjects["contact_no"] = phone
                            let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                            UserDefaults.standard.set(data, forKey: "userData")
                        }
                    }catch {
                    }
                }
                
                Globals.loggedInUser?.contact_no = phone

                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)

                completionHandler ( true, "Done")
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func setNewPassword(userId: String, password:String, completionHandler: @escaping (Bool, String?) -> Void) {

        let url = MasterApiData.edit

        var params : [String:Any] = [String:Any]()
        params["id"] = userId
        params["password"] = password

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.setNewPassword(userId: userId, password: password) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                
                guard (response?.result) != nil else {
                    completionHandler ( false, response?.error)
                    return
                }
                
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
                
                Globals.loggedInUser?.password = password

                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)

                completionHandler ( true, "Done")
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func updateSocialConnection(userId: String,isSms: String, isemail:String, ispush:String, iswhatsapp:String, completionHandler: @escaping (Bool, String?) -> Void) {

        let url = MasterApiData.edit

        var params : [String:Any] = [String:Any]()
        params["id"] = userId
        params["check_sms"] = isSms
        params["check_email"] = isemail
        params["check_push"] = ispush
        params["check_whatsapp"] = iswhatsapp

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.updateSocialConnection(userId: userId, isSms: isSms, isemail: isemail, ispush: ispush, iswhatsapp: iswhatsapp) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                
                guard let res = response?.result else {
                    completionHandler ( false, response?.error)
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
                    let res = try JSONDecoder().decode(LoginUser.self, from: data)
                    if Globals.kDebugLoggingEnable {
                        print("doParse JSONDecoder - \(res)")
                    }
                    Globals.loggedInUser = res
                    //Globals.isParentalLockEnabled = (Globals.loggedInUser?.is_parental == 1) ? true : false
                    if Globals.loggedInUser?.is_parental == 1 {
                        Globals.isParentalLockEnabled = true
                    }
                    else {
                        Globals.isParentalLockEnabled = false
                    }
                    completionHandler ( true, "Done")
                    
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completionHandler ( false, response?.error)
                }
                
                
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func emailVerification(userId: String, email: String, type: String, otp: String, completionHandler: @escaping (Bool, String?) -> Void) {
        
        var url = ""
        
        if type == "mail" || type == "phone"{
//           url = MasterApiData.otp_mail_verify
            url = MasterApiData.generate_otp //"https://api.mastii.in/ottapi/v1/user/genrate/otp"
        }
        else if type == "mail_verify"{
            url = MasterApiData.verify_otp
        } else {
           url = MasterApiData.user_verify_otp
        }
//        let url = Constants.server.url + ((type == "mail") ? ServerEndPoints.postSendEmailVerificationCode : ServerEndPoints.postVerifyEmailCode)
        var params : [String:Any] = [String:Any]()
        if type == "mail"
        {
//            params["u_id"] = userId
//            params["email"] = email
//            params["device"] = "ios"
            
            params["user_id"] = userId
            params["payload"] = 200
            params["value"] = email
            params["mode"] = "verify"
            params["device"] = "ios"
            params["type"] = type
            
//            params["u_id"] = userId
//            params["device"] = "ios"
//            params["value"] = email
//            params["mode"] = "resend"
            
        }
        else if type == "mail_verify"
        {
//            params["user_id"] = userId
//            params["device"] = "ios"
//            params["otp"] = otp
            params["user_id"] = userId
//            params["payload"] = 200
//            params["value"] = email 
//            params["mode"] = "verify"
            params["device"] = "ios"
            params["otp"] = otp
            params["type"] = "mail"
            
            
        }
        else
        {
            params["user_id"] = userId
            params["payload"] = 200
            params["value"] = email 
            params["mode"] = "verify"
            params["type"] = type
            
            
        }
        
        
        print("url",url)
        print("params",params)
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.emailVerification(userId: userId, email: email, type: type, otp: otp) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                
                guard let res = response?.result else {
                    completionHandler ( false, response?.error)
                    return
                }
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    print("DECRIPT - \(decript)")
                }
                completionHandler ( true, response?.result)

            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func linkMobileNumberVerification(userId: String, phone: String, type: String, otp: String, completionHandler: @escaping (Bool, String?) -> Void) {

        let url = MasterApiData.verify_otp
        
        var params : [String:Any] = [String:Any]()
        params["user_id"] = userId
        params["otp"] = otp
        params["type"] = type
        params["device"] = "ios"
        params["mode"] = "verify"
        params["payload"] = ""
        
        
        let auth = Globals.userAuth
        
        print("verify_otp_Request:-", params)
        print("verify_otp_Url:-", url)
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.linkMobileNumberVerification(userId: userId, phone: phone, type: type, otp: otp) { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
                
                guard let res = response?.result else {
                    completionHandler ( false, response?.error)
                    return
                }
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    print("DECRIPT - \(decript)")
                }
                completionHandler ( true, response?.result)

            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func postConsent(completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.consent
        let deviceID = UIDevice.current.identifierForVendor?.uuidString

        var params : [String:Any] = [String:Any]()
        params["consent"] = "agree"
        params["device_unique_id"] = "\(deviceID ?? "")"

        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.postConsent() { (result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
               
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    static func verifyOTP(reAuthorizeForExpiredToken  reAttempt : Bool = true, c_id : String, otp : String, type : String, completion : @escaping (Bool, String?) -> Void) {
//user_id: 851664
//    otp: 1111
//    device: web
//    type: phone_verify
        let url = MasterApiData.verify_otp
        
        let params = ["user_id" : c_id,
                      "type" : type,
                      "otp" : otp,
                      "device" : "ios"]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if (response?.code == 1) {
                completion(true, nil)
            }else {
                completion(false, response?.error)
            }
            if let resp = response {
                
                if let error = resp.error {
                    
                    if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.verifyOTP(reAuthorizeForExpiredToken: false, c_id: c_id, otp: otp, type: type) { response, string in
                            completion(true, error)
                            }
                        })
                    }
                    else {
                        completion ( false, error)
                    }
                }
                else if (resp.code == 1) {
                    guard (response?.result) != nil else {
                        completion ( false, resp.error)
                        return
                    }
                    completion(true, nil)
                }
                else {
                    completion ( false, resp.error)
                }
            }
        }
    }
    
    static func resendOTP(reAuthorizeForExpiredToken  reAttempt : Bool = true, c_id : String, contact_no : String, type : String, completion : @escaping (Bool, String?) -> Void) {

        let url = MasterApiData.resend_otp
        
        let params = ["user_id" : c_id,
                      "type" : type,
                      "value" : contact_no]
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { response,  error in
            
            if (response?.code == 1) {
                completion(true, nil)
            }else {
                completion(false, response?.error)
            }
            if let resp = response {
                
                if let error = resp.error {
                    
                    if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.resendOTP(reAuthorizeForExpiredToken: false, c_id: c_id, contact_no: contact_no, type: type) { response, string in
                            completion(true, error)
                            }
                        })
                    }
                    else {
                        completion ( false, error)
                    }
                }
                else if (resp.code == 1) {
                    guard (response?.result) != nil else {
                        completion ( false, resp.error)
                        return
                    }
                    completion(true, nil)
                }
                else {
                    completion ( false, resp.error)
                }
            }
        }
    }
    
    static func updateSettings(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId:String, videoQuality:String,
                               notificatonStatus:String,
                               downlaodStatus:String,
                               autoplayStatus:String,
                               language:String,
                               completionHandler: @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.setting

        var settings : [String:Any] = [String:Any]()
        if !videoQuality.isEmpty {
            settings["quality_key"] = videoQuality
        }
        else {
            if let value = UserDefaults.standard.value(forKey: "isOnHDQualityVideoDownload") as? Bool
            {
                settings["quality_key"] = value ? "1" : "0"
            }
        }
        if !notificatonStatus.isEmpty {
            settings["notificaton_key"] = notificatonStatus
        }
        else {
            if let value = UserDefaults.standard.value(forKey: "isOnNotifications") as? Bool
            {
                settings["notificaton_key"] = value ? "1" : "0"
            }
        }
        if !downlaodStatus.isEmpty {
            settings["downlaod_key"] = downlaodStatus
        }
        else {
            if let value = UserDefaults.standard.value(forKey: "isDownloads") as? Bool
            {
                settings["downlaod_key"] = value ? "1" : "0"
            }
        }
        if !autoplayStatus.isEmpty {
            settings["autoplay_key"] = autoplayStatus
        }
        else {
            if let value = UserDefaults.standard.value(forKey: "isAutoPlay") as? Bool
            {
                settings["autoplay_key"] = value ? "1" : "0"
            }
        }
        if !language.isEmpty {
            settings["language_key"] = language
        }
        else {
            if let name = UserDefaults.standard.value(forKey: "PreferredRegionalLanguage") as? String
            {
                settings["language_key"] = name
            }
        }
        let json = try! JSONSerialization.data(withJSONObject: settings, options: [])
        let decodedSetting = String(data: json, encoding: .utf8) ?? ""
       
        var params : [String:Any] = [String:Any]()
        params["uid"] = userId
        params["payload"] = decodedSetting

        let auth = Globals.userAuth
        
        print("updateSettingsParams:-", params)
        print("updateSettingsUrl:-", url)
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.updateSettings(reAuthorizeForExpiredToken: false, userId: userId, videoQuality: videoQuality, notificatonStatus: notificatonStatus, downlaodStatus: downlaodStatus, autoplayStatus: autoplayStatus, language: language) {(result,message)  in
                            completionHandler ( result, message)
                            return
                        }
                    })
                }
                else {
                    completionHandler ( false, response?.error)
                }
                return
            }
            else if (response?.code == 1) {
               
                completionHandler ( true, response?.error)
            }
            else {
                completionHandler ( false, response?.error)
            }
        }
    }
    
    
    static func getAgeGroupSettings(reAuthorizeForExpiredToken  reAttempt : Bool = true, completionHandler: @escaping ([String:Any]?, String?) -> Void) {
        let url = MasterApiData.age_group

        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            
            if let resp = response {
                
                if let error = resp.error {
                    
                    if error.lowercased() == "token is expired" {
                        
                        AuthorizationRequest.createAuthorizationToken(completion: {
                            HTTPRequests.getAgeGroupSettings() { result, error in
                                completionHandler(result, error)
                            }
                        })
                    }
                    else {
                        completionHandler (nil, error)
                    }
                }
                else if (resp.code == 1) {
                    guard let res = response?.result else {
                        completionHandler ( nil, resp.error)
                        return
                    }
                    let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT - \(decript)")
                    }
                    if let data = decript.data(using: .utf8) {
                        
                        if let jsonObjects = (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)) as? [String :Any] {
                            print(jsonObjects)
                            completionHandler ( jsonObjects, nil)
                        }
                        else {
                            completionHandler ( nil, error)
                        }
                    }
                    else {
                        print("no data from utf8")
                        completionHandler ( nil, "no data")
                    }
                }
                else {
                    completionHandler ( nil, resp.error)
                }
            }
            else {
                completionHandler ( nil, response?.error)
            }
        }
    }
    
    static func getSettings(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId:String, completionHandler: @escaping ([String:Any]?, String?) -> Void) {
        let url = MasterApiData.get_setting + userId

        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            
            if let resp = response {
                
                if let error = resp.error {
                    
                    if error.lowercased() == "token is expired" {
                        
                        AuthorizationRequest.createAuthorizationToken(completion: {
                            HTTPRequests.getSettings(userId: userId) { result, error in
                                completionHandler(result, error)
                            }
                        })
                    }
                    else {
                        completionHandler (nil, error)
                    }
                }
                else if (resp.code == 1) {
                    guard let res = response?.result else {
                        completionHandler ( nil, resp.error)
                        return
                    }
                    let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                    
                    print("DECRIPT - \(decript)")

                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT - \(decript)")
                    }
                    if let data = decript.data(using: .utf8) {
                        
                        if let jsonObjects = (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)) as? [String :Any] {
                            print(jsonObjects)
                            completionHandler ( jsonObjects, nil)
                        }
                        else {
                            completionHandler ( nil, error)
                        }
                    }
                    else {
                        print("no data from utf8")
                        completionHandler ( nil, "no data")
                    }
                }
                else {
                    completionHandler ( nil, resp.error)
                }
            }
            else {
                completionHandler ( nil, response?.error)
            }
        }
    }

}
