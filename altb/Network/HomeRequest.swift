//
//  HomeRequest.swift
//  altb
//
//  Created by Raju Panwar on 12/10/22.
//

import Foundation
import UIKit
import FirebaseCore
import Firebase
import FirebaseCrashlytics


class HomeRequest {
    var catId = ""
    let semaphore = DispatchSemaphore(value: 1)
    // Define a flag to indicate whether a request is in progress
    var isFetchingData = false
    var latestRequestTime: Date?

    // Modify the getHomeData function
    func getHomeData(reAuthorizeForExpiredToken reAttempt: Bool = true, maxCount: String, offSet: String, catId: String, completion: @escaping (APIResponse?, String?) -> Void) {
        semaphore.wait()
        // Get the current time to track the latest request
        let currentTime = Date()

        // Check if there is a latest request and if it's within a reasonable timeframe
        if let latestRequestTime = latestRequestTime, currentTime.timeIntervalSince(latestRequestTime) < 5 {
            // If there is a recent request, ignore the current one
            completion(nil, "Another request is in progress.")
            semaphore.signal()
            return
        }

        // Set the current request time as the latest
        latestRequestTime = currentTime

        guard !isFetchingData else {
            completion(nil, "Another request is in progress.")
            return
        }
        isFetchingData = true
        
      
        
        var contentCount: String = "10"
//        if catId == "4990" {
//            contentCount = "12"
//        } else {
//            contentCount = "20"
//        }
       
        
       // var url = MasterApiData.home4 + "display_offset/" + offSet + "/display_limit/" + maxCount + "/content_count/\(contentCount)/cat_id/" + "5078" + "/session/0"
        var url = MasterApiData.home4 + "display_offset/" + offSet + "/display_limit/" + maxCount + "/content_count/\(contentCount)/cat_id/" + catId + "/session/0"
        
        print("Home url:-- \(url)")
        if Globals.isloggedIn == true {
            // Log the home_page_open event to Firebase
            let analyticsManager = AnalyticsManager.shared
            analyticsManager.logEvent(eventId: "home_page_open", parameters: [
                "user_id": Globals.loggedInUser?.id ?? "0",
                "device" : "ios"
                ])
            url = MasterApiData.home4 + "display_offset/" + offSet + "/display_limit/" + maxCount + "/content_count/\(contentCount)/cat_id/" + catId + "/session/1"
            
            if Globals.preferredRegionalLanguage.isEmpty == false {
                let lang = Globals.preferredRegionalLanguage.components(separatedBy: " - ")
                if lang[0] != "None" {
                    let encodedString = lang[0].addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "!*'();:@&=+$,/?%#[]{} ").inverted)
                    let language = "/lang/" + encodedString!
                    url = MasterApiData.home4 + "display_offset/" + offSet + "/display_limit/" + maxCount + "/content_count/\(contentCount)/cat_id/" + catId + language + "/session/1"
                }
            }
        }
        
        let auth = Globals.userAuth
        print("homeApiUrl:-", url)
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            
            if response == nil {
                completion(nil, error)
            } else {
                let (model, parseError, tokenExpired) = HTTP.doParse(response: response!, type: ModelHomeData.self)
                if let e = parseError {
                    self.isFetchingData = false // Reset the flag after the request is complete
                    self.semaphore.signal()
                    completion(nil, e)
                } else if let modelM = model {
                    self.isFetchingData = false // Reset the flag after the request is complete
                    self.semaphore.signal()
                    completion(modelM, error)
                } else if (tokenExpired && reAttempt) {
                    self.isFetchingData = false // Reset the flag after the request is complete
                    self.semaphore.signal()
                    AuthorizationRequest.createAuthorizationToken {
                        self.getHomeData(reAuthorizeForExpiredToken: false, maxCount: maxCount, offSet: offSet, catId: catId) { (response, error) in
                            completion(response, error)
                        }
                    }
                } else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func getLeftMenuData(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.catlist
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if response == nil
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelLeftMenu.self)
                if let modelM = model {
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getLeftMenuData(reAuthorizeForExpiredToken: false) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
            }
        }
    }
    
    func getStreamData(reAuthorizeForExpiredToken  reAttempt : Bool = true, catId:String, completion : @escaping (APIResponse?) -> Void) {
        var url:String = ""
        if let userId = Globals.loggedInUser?.id{
            url = MasterApiData.stream_url + "/id/" + catId + "/user_id/" + "\(userId)" + "/device/ios"
        }else{
            url = MasterApiData.stream_url + "/id/" + catId + "/device/ios"
        }
        
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if response == nil
            {
                completion(nil)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelStreamResult.self)
                if let modelM = model {
                    completion(modelM)
                }else if tokenExpired{
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getStreamData(catId: catId, completion: { response in
                            completion(response)
                        })
                    })
                }
            }
        }
    }




    
    func getGenreData(reAuthorizeForExpiredToken  reAttempt : Bool = true, maxCount:String, offSet:String, genre_id : String,catID : String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.list + "current_offset/0/max_counter/35/genre_id/" + genre_id/* + "/cat_id/" + catID*/
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelSearchData.self)
                if let modelM = model {
                    
                  print("DECRIPT modelM - \(modelM)")
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getGenreData(reAuthorizeForExpiredToken: false, maxCount: maxCount, offSet: offSet, genre_id: genre_id, catID: catID) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func getVODData(reAuthorizeForExpiredToken  reAttempt : Bool = true, maxCount:String, offSet:String, content_id : String, isFromLanguage : Bool, completion : @escaping (APIResponse?, String?) -> Void) {
        
        var url = MasterApiData.list + "current_offset/\(offSet)/max_counter/\(maxCount)/cat_id/" + content_id
        
        if isFromLanguage {
            let lang = Globals.preferredRegionalLanguage.components(separatedBy: " - ")
            if lang[0] != "None"{
                let encodedString = lang[0].addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "!*'();:@&=+$,/?%#[]{} ").inverted)
                let language = "/lang/" + encodedString!
                url = MasterApiData.lang_content + "content_count/\(maxCount)/current_offset/\(offSet)" + language
            }
           
        }
        
        let auth = Globals.userAuth
        print("viewAllUrl:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, errorr, tokenExpired) = HTTP.doParse(response: response!, type: ModelSearchData.self)
                if let modelM = model {
                    
//                  print("DECRIPT modelM - \(modelM)")
                    completion(modelM, errorr)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getVODData(reAuthorizeForExpiredToken: false, maxCount: maxCount, offSet: offSet, content_id: content_id, isFromLanguage: isFromLanguage) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
   
    func getContentWatchAndFavouriteDetail(reAuthorizeForExpiredToken  reAttempt : Bool = true, content_id : String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        var url = MasterApiData.user_content_data
        if let userId = Globals.loggedInUser?.id, Globals.isloggedIn == true {
            url = url + "/userid/" + "\(userId)"
        }
        url = url + "/content_id/" + content_id
        
        let auth = Globals.userAuth
        
        print("getContentWatchAndFavouriteDetail:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: NewContentDetailModal.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getContentWatchAndFavouriteDetail(reAuthorizeForExpiredToken: false, content_id: content_id) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    
    func getContentDetail(reAuthorizeForExpiredToken  reAttempt : Bool = true, content_id : String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        var url = MasterApiData.detail + content_id
//        if let userId = Globals.loggedInUser?.id, Globals.isloggedIn == true {
//            url = url + "/user_id/" + "\(userId)"
//        }
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelContent.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getContentDetail(reAuthorizeForExpiredToken: false, content_id: content_id) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    
    
    func getSeasonDetail(reAuthorizeForExpiredToken  reAttempt : Bool = true, content_id : String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.list + "current_offset/0/max_counter/10/season_id/" + content_id
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelContentSeason.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getSeasonDetail(reAuthorizeForExpiredToken: false, content_id: content_id) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    

    
    func getContentSimilar(reAuthorizeForExpiredToken reAttempt: Bool = true, content_ids: Array<String>, completion: @escaping (APIResponse?, String?) -> Void) {

        // Extracting the first content_id separately
        var url = MasterApiData.list + "current_offset/0/max_counter/50/genre_id/"
        if let firstContentId = content_ids.first {
            url += firstContentId + "/"
        }

        // Joining the rest of the content_ids with a comma separator
        if content_ids.count > 1 {
            url += "cid/" + content_ids.dropFirst().joined(separator: ",")
        }

        let auth = Globals.userAuth

        print("getContentSimilar:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil) {
                completion(nil, error)
            } else {
                let (model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelRecommended.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRYPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                } else if (tokenExpired && reAttempt) {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getContentSimilar(reAuthorizeForExpiredToken: false, content_ids: content_ids) { (response, error) in
                            completion(response, error)
                        }
                    })
                } else {
                    completion(nil, error)
                }
            }
        }
    }
    func getScenceContentList(reAuthorizeForExpiredToken  reAttempt : Bool = true,maxCount:String, offSet:String, cid:String, type:String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.extra_list + "current_offset/" + offSet + "/max_counter/" + maxCount + "/cid/" + "\(cid)" + "/tp/" + "\(type)"

        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ModelSeasonEpisodes.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getScenceContentList(maxCount: maxCount, offSet: offSet, cid: cid, type: type) { response, error in
                            completion(response, error)
                        }
                        
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func getContentRecommended(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String?, completion : @escaping (APIResponse?, String?) -> Void) {
        
        var url = MasterApiData.recomended
        
        if let id = userId {
            url = url + "/user_id/" + id
        }
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelRecommended.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.getContentRecommended(reAuthorizeForExpiredToken: false, userId: userId) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    /*
     Get Content watchlist active for a user  "favorite" =1 then selected
     https://apidev-altb.multitvsolution.com:9011/automatorapi/v10/content/user_behavior/user_id/850470/content_id/105615
     
     DECRIPT - {"behaviour":{"likes":"0","is_disliked":"0","favorite":"1","is_playback_allowed":"0","abused":"0","is_subscriber":"0","notification":"1","modified_date":"0"}}

     */
    
    func getUserBehaviour(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.user_behavior + "user_id/" + "\(userId)" + "/content_id/" + "\(contentId)"
       
        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelUserBehaviour.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.getUserBehaviour(userId: userId, contentId: contentId) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func getWatchlistData(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, type : String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.watchlist + "current_offset/0/max_counter/10/user_id/" + "\(userId)" + "/type/\(type)"
//        let url = "https://api.mastii.in/ottapi/v1/content/watchlist/device/ios/current_offset/0/max_counter/10/user_id/117/type/watchlist"
        
        print("watchlist without Category Id",url)
        print(MasterApiData.getMasterApiData()?.result?.watchlist)

        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelWatchList.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.getWatchlistData(reAuthorizeForExpiredToken: false, userId: userId, type: type) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func getWatchlistViaCategoryId(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, categoryId:String, maxCount:String, offSet:String, isFrom:String, completion : @escaping (APIResponse?, String?) -> Void) {
        
        
        var url = MasterApiData.watchlist + "current_offset/" + offSet + "/max_counter/" + maxCount + "/user_id/" + userId + "/type/watchlist/cat_id/" + categoryId
        
        if isFrom == "continue_watching" {
            url =  MasterApiData.watchlist + "current_offset/" + offSet + "/max_counter/" + maxCount + "/user_id/" + userId + "/type/watching"
        }
//        /cat_id/" + categoryId
        print("watchlist with Category Id",url)

        let auth = Globals.userAuth
        
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelWatchList.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.getWatchlistViaCategoryId(reAuthorizeForExpiredToken: false, userId: userId, categoryId:categoryId, maxCount:maxCount, offSet:offSet, isFrom:isFrom) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func clearContinueWatchList(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, cat_id: String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.clear_continue_watching

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["c_id"] = contentId
        params["cat_id"] = cat_id
        
        let auth = Globals.userAuth
        
        print("clearContinueWatchingUrl:-",url)
        print("clearcontinueWatchingParam:-",params)
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.clearWatchList(reAuthorizeForExpiredToken: false, userId: userId, contentId: contentId) { (resp,string)  in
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
    
    func clearWatchList(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.clear_watchlist

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["c_id"] = contentId
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.clearWatchList(reAuthorizeForExpiredToken: false, userId: userId, contentId: contentId) { (resp,string)  in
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
    
    
    func addToWatchList(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, categoryId:String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.add_watchlist

        var params : [String:Any] = [String:Any]()
        params["user_id"] = userId
        params["content_id"] = contentId //"105617"
        params["watchlist"] = "1"
        params["cat_id"] = categoryId
        params["content_type"] = "video"
        params["device"] = "ios"
        
        let auth = Globals.userAuth
        
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.addToWatchList(reAuthorizeForExpiredToken: false, userId: userId, contentId: contentId, categoryId: categoryId) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                return
            }
            else if (response!.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.error)
            }
        }
    }
    
    
     func getEpisodesForSeason(reAuthorizeForExpiredToken  reAttempt : Bool = true, seasonId : String, maxCount:String, offSet:String, completion : @escaping (APIResponse?, String?) -> Void) {
         
         let url = MasterApiData.getEpisodesForSeason + "current_offset/" + offSet + "/max_counter/" + maxCount + "/season_id/" + seasonId
         let auth = Globals.userAuth
         
         print("getEpisodesForSeason:-", url)
         
         HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
             if (response == nil)
             {
                 completion(nil, error)
             }
             else {
                 let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: ModelSeasonEpisodes.self)
                 if let modelM = model {
                     if Globals.kDebugLoggingEnable {
                         
                         print("DECRIPT modelM - \(modelM)")
                     }
                     completion(modelM, error)
                 }
                 else if ( tokenExpired && reAttempt ) {
                     
                     AuthorizationRequest.createAuthorizationToken(completion: {
                         self.getEpisodesForSeason(reAuthorizeForExpiredToken: false, seasonId: seasonId,maxCount:maxCount,offSet:offSet) {  (response, error) in
                             completion(response, error)
                         }
                     })
                 }
                 else {
                     completion(nil, error)
                 }
             }
         }
     }
    
    //    func sendContactUs(reAuthorizeForExpiredToken  reAttempt : Bool = true, payment_mode : String, query_type : String, question : String, email : String, uid : String, pic: [String]?, completion : @escaping (Bool, String?) -> Void) {
        func support(reAuthorizeForExpiredToken  reAttempt : Bool = true, email : String, uid : String, message : String, subject: String, completion : @escaping (Bool, String?) -> Void) {
            
            let url = MasterApiData.Support

            
    //    description: hello
    //    priority: 1
    //    status: 2
    //    custom_fields[app_name]: ALTT
    //    custom_fields[app_version]: 2.7.10.6890
    //    custom_fields[account_type]: Subscribed
    //    custom_fields[user_platform]: Android
    //    custom_fields[user_timezone]: India Standard Time
    //    custom_fields[device_model]: SM-M315F
    //    custom_fields[device_make]: samsung
    //    custom_fields[mobile_os_version]: 12
    //    custom_fields[mobile_carrier_name]: ""
    //    custom_fields[input]: 1
    //    custom_fields[query_type]: Other Query
    //    custom_fields[query_sub_type]: Other Query
    //    subject: Unable to view videos
    //    custom_fields[payment_gateway]: ALTT
    //    custom_fields[other_payment_gateway]: ALTT
    //    email: mailto:dev.altbalaji@gmail.com
    //    attached_screen_shot[]: /data/user/0/com.balaji.alt/cache/images/IMG_2023-07-10_16:41:03109_.png
            
            
            var params : [String:Any] = [String:Any]()
            params["uid"] = uid
            params["email"] = email
            params["subject"] = subject
            params["message"] = message
    //        params["question"] = question
    //        params["payment_mode"] = payment_mode
    //        params["query_type"] = query_type
    //        if let image = pic {
    //
    //            params["pic"] = image
    //            params["ext"] = "jpeg"
    //        }
            print(params)
            let auth = Globals.userAuth
            
            HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
                
                if let resp = response {
                    
                    if let error = resp.error {
                        
                        if error.lowercased() == "token is expired" {
                        
                        AuthorizationRequest.createAuthorizationToken(completion: {
    //                        self.sendContactUs(reAuthorizeForExpiredToken: false, payment_mode: payment_mode, query_type: query_type, question: question, email: email, uid:uid, pic:pic) { response, string in
    //                            completion(response, error)
    //                            }
                            
                            self.support(reAuthorizeForExpiredToken: false, email: email, uid:uid, message: message, subject: subject) { response, string in
                                completion(response, error)
                                }
                            
                            
                            })
                        }
                        else {
                            completion ( false, error)
                        }
                }
                    else if (resp.code == 1) {
                    completion ( true, resp.error)
                }
                else {
                    completion ( false, resp.error)
                }
            }
                else {
                    completion ( false, response?.error)
                }
            }
        }
    func sendContactUs(reAuthorizeForExpiredToken  reAttempt : Bool = true, payment_mode : String, query_type : String, question : String, email : String, uid : String, pic: [String]?, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.contact_us

        
//    description: hello
//    priority: 1
//    status: 2
//    custom_fields[app_name]: ALTT
//    custom_fields[app_version]: 2.7.10.6890
//    custom_fields[account_type]: Subscribed
//    custom_fields[user_platform]: Android
//    custom_fields[user_timezone]: India Standard Time
//    custom_fields[device_model]: SM-M315F
//    custom_fields[device_make]: samsung
//    custom_fields[mobile_os_version]: 12
//    custom_fields[mobile_carrier_name]: ""
//    custom_fields[input]: 1
//    custom_fields[query_type]: Other Query
//    custom_fields[query_sub_type]: Other Query
//    subject: Unable to view videos
//    custom_fields[payment_gateway]: ALTT
//    custom_fields[other_payment_gateway]: ALTT
//    email: mailto:dev.altbalaji@gmail.com
//    attached_screen_shot[]: /data/user/0/com.balaji.alt/cache/images/IMG_2023-07-10_16:41:03109_.png
        
        
        var params : [String:Any] = [String:Any]()
        params["uid"] = uid
        params["email"] = email
        params["question"] = question
        params["payment_mode"] = payment_mode
        params["query_type"] = query_type
        if let image = pic {
            
            params["pic"] = image
            params["ext"] = "jpeg"
        }
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let resp = response {
                
                if let error = resp.error {
                    
                    if error.lowercased() == "token is expired" {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.sendContactUs(reAuthorizeForExpiredToken: false, payment_mode: payment_mode, query_type: query_type, question: question, email: email, uid:uid, pic:pic) { response, string in
                            completion(response, error)
                            }
                        })
                    }
                    else {
                        completion ( false, error)
                    }
            }
                else if (resp.code == 1) {
                completion ( true, resp.error)
            }
            else {
                completion ( false, resp.error)
            }
        }
            else {
                completion ( false, response?.error)
            }
        }
    }
    
    func addContinueWatching(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, td:Int, pd:Int, cat_id: String,content_title: String, completion : @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.analytics_mservice
       
        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["c_id"] = contentId //"105617"
        params["total_duration"] = td
        params["cat_id"] = cat_id
        params["pd"] = pd
        params["type"] = "2"
        params["content_title"] = content_title
        params["dd"] = Utils.getDeviceDetails()
        params["dod"] = Utils.getDeviceOtherDetails()
        params["customer_name"] = ""
        params["country_code"] =  "IN"
        params["country"] =  "India"
        params["city"] =  "Other"
        params["customer_name"] = Globals.loggedInUser?.email
        params["age_group"] = "other"
        params["gender"] = "other"
        
        let auth = Globals.userAuth
        
        print("addContinueWatchingApiUrl:-", url)
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.addContinueWatching(reAuthorizeForExpiredToken: false, userId: userId, contentId: contentId, td:td, pd:pd, cat_id: cat_id, content_title: content_title) { (resp,string)  in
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
    
    
    func ifAllowed(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, contentId : String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.ifallowed
        
        let deviceID = UIDevice.current.identifierForVendor?.uuidString

        var params : [String:Any] = [String:Any]()
        params["customer_id"] = userId
        params["device_unique_id"] = deviceID
        params["session_status"] = "1"
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.ifAllowed(reAuthorizeForExpiredToken: false, userId: userId, contentId: contentId) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                else {
                    return
                }
            }
            else if (response?.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.error)
            }
        }
    }
    
    
    func ifAllowedDevice(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String,type : String, devices : String, completion : @escaping (Bool, String?) -> Void) {
        
        let url = MasterApiData.device_ifallowed
        let deviceID = UIDevice.current.identifierForVendor?.uuidString

        var params : [String:Any] = [String:Any]()
        params["customer_id"] = userId
        params["device_unique_id"] = deviceID
        params["session_status"] = "1"
        params["device"] = "mobile"
        params["type"] = type
        params["device_count"] = devices
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.ifAllowedDevice(reAuthorizeForExpiredToken: false, userId: userId, type: type, devices: devices) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                else {
                    completion ( false, response?.error)
                }
            }
            else if (response?.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.result)
            }
        }
    }
    
    
    func validateTvActivationCode(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, code : String, completion : @escaping (Bool, String?) -> Void) {
        
        let deviceID = UIDevice.current.identifierForVendor?.uuidString

        let url = MasterApiData.activation_validate

        var params : [String:Any] = [String:Any]()
        params["u_id"] = userId
        params["device_unique_id"] = deviceID
        params["activation_code"] = code
        
        let auth = Globals.userAuth
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.validateTvActivationCode(reAuthorizeForExpiredToken: false, userId: userId, code: code) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                else {
                    completion ( false, response?.error)
                }
            }
            else if (response?.code == 1) {
                completion ( true, response?.error)
            }
            else {
                completion ( false, response?.result)
            }
        }
    }
    
    func createOrder(reAuthorizeForExpiredToken  reAttempt : Bool = true, c_id : String, cart : [String:String], payment_mode : String, mobile_number : String, state: String, location: NSMutableDictionary, completion : @escaping (APIResponse?, String?) -> Void) {

        let url = MasterApiData.createorder
          
        var someCart = [[String:String]]()
        someCart.append(cart)

        let OtherDetail = ["items":someCart]
        let jsonDataDOD = try! JSONSerialization.data(withJSONObject: OtherDetail, options: [])
        let decodedDOD = String(data: jsonDataDOD, encoding: .utf8) ?? ""
        var params : [String:Any] = [String:Any]()
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: location)
            if let json = String(data: jsonData, encoding: .utf8) {
                params["location"] = json
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        params["c_id"] = c_id
        params["country"] = location.value(forKey: "loc_country")
        params["cart"] = decodedDOD
        params["paymentgateway"] = "apple_inapp_purchase"
        params["region_type"] = payment_mode
        params["coupon_code"] = ""
        params["user_role"] = "1"
        params["mode"] = ""
        params["device"] = "ios"
        params["state"] = state
        params["is_recurring"] = "1"
        params["country_code"] = location.value(forKey: "country_code")


        print("params for create order:::::======\(params)")
        print("Url for create order:::::======\(url)")
        let auth = Globals.userAuth

        HTTP.doPost(urlString: url, authorization: auth, params: params) { response,error in
            
            
            if (response == nil)
            {
                completion(nil, error)
            }
            else {
                let ( model, _, tokenExpired) = HTTP.doParse(response: response!, type: CreateOrderResponse.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        self.createOrder(reAuthorizeForExpiredToken: false,c_id: c_id,cart : cart, payment_mode : payment_mode,mobile_number : mobile_number,state: state,location : location) {  (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
        }
    }
    
    func completeOrder(reAuthorizeForExpiredToken  reAttempt : Bool = true, c_id : String, subscription_id : String, order_id : String, trans_id : Any?, paymentData: Any?,status :Bool,receiptData:String, completion : @escaping ([String:Any]?, String?) -> Void) {

        let url =  MasterApiData.subs_complete_order_onetime

        
        guard let validPaymentData = paymentData,
              JSONSerialization.isValidJSONObject(validPaymentData) else {
            completion(nil, "Invalid paymentData")
            return
        }

        
        let jsonDataDOD = try! JSONSerialization.data(withJSONObject: validPaymentData, options: [])
        let decodedDOD = String(data: jsonDataDOD, encoding: .utf8) ?? ""
        var params : [String:Any] = [String:Any]()
        params["c_id"] = c_id
        params["subscription_id"] = subscription_id
        params["paymentgateway"] = "apple_inapp_purchase"
        params["order_id"] = order_id

            params["trans_id"] = order_id

        params["pg_payment_data"] = decodedDOD
        params["pg_ref_id"] = ""
        params["device"] = "ios"
        params["status"] = status ? "1" : "0"
        params["receipt_data"] = receiptData
       
        #if DEBUG
        print("App is running in Debug mode")
        params["env"] = "sandbox"
        #else
        print("App is running in Release mode")
        params["env"] = ""
         #endif

       

//        package_name
//        purchase_token
        print("➡️ API URL: \(url)")
        print("➡️ Headers: [Authorization: \(Globals.userAuth)]")
        print("➡️ Raw Params: \(params)")
        
        
        let auth = Globals.userAuth

        let boundary = "Boundary-\(UUID().uuidString)"
        var data = Data()
        var error: Error? = nil
        for (key, value) in params {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            data.append("\(value as! String)\r\n".data(using: .utf8)!)
        }
        data.append("--\(boundary)--\r\n".data(using: .utf8)!)
        print(data)
        var request = URLRequest(url: URL(string: url)!)
        request.addValue(auth, forHTTPHeaderField: "Authorization")
        request.addValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = data
        
        print("➡️ Final Request: \(request)")

        let _ = URLSession.shared.dataTask(with: request) { (data, response, error) in
            
            if let error = error {
                print("❌ Request failed: \(error)")
                return
            }
            
            
            if let response = response as? HTTPURLResponse {
                print(" Response Status: \(response.statusCode)")
                print(" Response Headers: \(response.allHeaderFields)")
            }
            
            guard let data = data else { return }
            if let responseStr = String(data: data, encoding: .utf8) {
                print(" Response Body: \(responseStr)")
            }
            
            
            print(String(data: data, encoding: .utf8)!)
            
            
            do {
                let _ = String(data: data, encoding: .utf8)
                if let jsonObjects = try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String :Any] {
                    print(jsonObjects)
                    completion(jsonObjects, nil)
                }else{
                    print("skjdksjfbvksjbdkvbksdj")
                }
            } catch {
                print("Couldn't create the audio player for file \(error)")
            }
        }.resume()
    }
    
    
//    func completeOrder(reAuthorizeForExpiredToken  reAttempt : Bool = true, c_id : String, subscription_id : String, order_id : String, trans_id : Any?, paymentData: Any?,status :Bool,receiptData:String, completion : @escaping ([String:Any]?, String?) -> Void) {
//
//        let url =  MasterApiData.subs_complete_order_onetime
//
//
//        guard let validPaymentData = paymentData,
//              JSONSerialization.isValidJSONObject(validPaymentData) else {
//            completion(nil, "Invalid paymentData")
//            return
//        }
//
//        let res = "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"
//
//        let jsonDataDOD = try! JSONSerialization.data(withJSONObject: validPaymentData, options: [])
//        let decodedDOD = String(data: jsonDataDOD, encoding: .utf8) ?? ""
//        var params : [String:Any] = [String:Any]()
//        params["c_id"] = "942989"
//        params["subscription_id"] = "1358149"
//        params["paymentgateway"] = "apple_inapp_purchase"
//        params["order_id"] = "1358149"
//
//            params["trans_id"] = "1358149"
//
//      //  params["pg_payment_data"] = decodedDOD
//        params["pg_ref_id"] = ""
//        params["device"] = "ios"
//        params["status"] = status ? "1" : "0"
//        params["receipt_data"] = res
//
////        #if DEBUG
////        print("App is running in Debug mode")
////        params["env"] = "sandbox"
////        #else
////        print("App is running in Release mode")
////        params["env"] = ""
////         #endif
//
//
//
////        package_name
////        purchase_token
//        print("➡️ API URL: \(url)")
//        print("➡️ Headers: [Authorization: \(Globals.userAuth)]")
//        print("➡️ Raw Params: \(params)")
//
//
//        let auth = Globals.userAuth
//
//        let boundary = "Boundary-\(UUID().uuidString)"
//        var data = Data()
//        var error: Error? = nil
//        for (key, value) in params {
//            data.append("--\(boundary)\r\n".data(using: .utf8)!)
//            data.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
//            data.append("\(value as! String)\r\n".data(using: .utf8)!)
//        }
//        data.append("--\(boundary)--\r\n".data(using: .utf8)!)
//        print(data)
//        var request = URLRequest(url: URL(string: url)!)
//        request.addValue(auth, forHTTPHeaderField: "Authorization")
//        request.addValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
//        request.httpMethod = "POST"
//        request.httpBody = data
//
//        print("➡️ Final Request: \(request)")
//
//        let _ = URLSession.shared.dataTask(with: request) { (data, response, error) in
//
//            if let error = error {
//                print("❌ Request failed: \(error)")
//                return
//            }
//
//
//            if let response = response as? HTTPURLResponse {
//                print(" Response Status: \(response.statusCode)")
//                print(" Response Headers: \(response.allHeaderFields)")
//            }
//
//            guard let data = data else { return }
//            if let responseStr = String(data: data, encoding: .utf8) {
//                print(" Response Body: \(responseStr)")
//            }
//
//
//            print(String(data: data, encoding: .utf8)!)
//
//
//            do {
//                let _ = String(data: data, encoding: .utf8)
//                if let jsonObjects = try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String :Any] {
//                    print(jsonObjects)
//                    completion(jsonObjects, nil)
//                }else{
//                    print("skjdksjfbvksjbdkvbksdj")
//                }
//            } catch {
//                print("Couldn't create the audio player for file \(error)")
//            }
//        }.resume()
//    }
    
    
    func getContinueWatchingData(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.continue_watching + "user_id/" + "\(Globals.loggedInUser?.id ?? 0)"
        print("Continue Watching API ",  MasterApiData.getMasterApiData()?.result?.continue_watching)
        print("Continue Watching API ",  url)
        let auth = Globals.userAuth
        print("getContinueWatchingApiUrl:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if response == nil
            {
                completion(nil, error)
            }
            else {
                let ( model, parseError, tokenExpired) = HTTP.doParse(response: response!, type: ModalContinueWatchingData.self)
                if let e = parseError {
                    completion(nil, e)
                }
                else if let modelM = model {
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getContinueWatchingData(reAuthorizeForExpiredToken: false) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
            
        }
    }
    
    func getHomelanguageData(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?, String?) -> Void) {
        var url = ""
        let lang = Globals.preferredRegionalLanguage.components(separatedBy: " - ")
        if lang[0] != "None"{
            let encodedString = lang[0].addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "!*'();:@&=+$,/?%#[]{} ").inverted)
            let language = "/lang/" + encodedString!
            url = MasterApiData.lang_content + "content_count/10/current_offset/0" + language
        }
        
        let auth = Globals.userAuth
        print("homeLanguageUrl:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if response == nil
            {
                completion(nil, error)
            }
            else {
                let ( model, parseError, tokenExpired) = HTTP.doParse(response: response!, type: ModalHomeLanguageData.self)
                if let e = parseError {
                    completion(nil, e)
                }
                else if let modelM = model {
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getHomelanguageData(reAuthorizeForExpiredToken: false) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
            
        }
    }
    
    func getGenreData(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?, String?) -> Void) {
        
        let url = MasterApiData.genre_list
        
        let auth = Globals.userAuth
        print("getContinueWatchingApiUrl:-", url)
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if response == nil
            {
                completion(nil, error)
            }
            else {
                let ( model, parseError, tokenExpired) = HTTP.doParse(response: response!, type: ModalGenreData.self)
                if let e = parseError {
                    completion(nil, e)
                }
                else if let modelM = model {
                    completion(modelM, error)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.getGenreData(reAuthorizeForExpiredToken: false) { (response, error) in
                            completion(response, error)
                        }
                    })
                }
                else {
                    completion(nil, error)
                }
            }
            
        }
    }
    
    
    func getShortContentData(reAuthorizeForExpiredToken reAttempt: Bool = true, currentOffset: Int, maxCounter: Int, completion: @escaping (APIResponse?, String?) -> Void) {
           
           // Prevent multiple requests at the same time
           semaphore.wait()
           
           defer {
               self.semaphore.signal()
               self.isFetchingData = false
           }
           
           let currentTime = Date()
           
           // Ensure safe access to latestRequestTime
           DispatchQueue.global(qos: .background).sync {
               if let latestRequestTime = latestRequestTime, currentTime.timeIntervalSince(latestRequestTime) < 5 {
                   completion(nil, "Another request is in progress.")
                   return
               }
               latestRequestTime = currentTime
           }
           
           guard !isFetchingData else {
               completion(nil, "Another request is in progress.")
               return
           }
           
           isFetchingData = true
        var url = ""
        if Globals.reelsFromDeeplink{
            if Globals.reelsFromDeeplink, let deepLinkUrl = Globals.navigationFromDeepLinkUrl {
                if let urlC = URL(string: deepLinkUrl), let lastPathComponent = urlC.pathComponents.last {
                    url = MasterApiData.get_shorts + "/device/ios/" + "current_offset/\(currentOffset)/max_counter/\(maxCounter)/c_id/\(lastPathComponent)"
                }
            }
        }
        else{
            url = MasterApiData.get_shorts + "/device/ios/" + "current_offset/\(currentOffset)/max_counter/\(maxCounter)"
        }
           
           print("Short Content API URL: \(url)")
           
           let auth = Globals.userAuth  // If authentication is required
           
           HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
               guard let response = response else {
                   completion(nil, error)
                   return
               }
               
               let (model, parseError, tokenExpired) = HTTP.doParse(response: response, type: ShortContentResult.self)
               
               if let parseError = parseError {
                   print("❌ Parsing Error: \(parseError)")
                   completion(nil, parseError)
               } else if let model = model {
                   print("API Success: \(model)")
                   completion(model, nil)
               } else if tokenExpired && reAttempt {
                   print("🔄 Token Expired: Re-authenticating...")
                   AuthorizationRequest.createAuthorizationToken {
                       self.getShortContentData(reAuthorizeForExpiredToken: false, currentOffset: currentOffset, maxCounter: maxCounter, completion: completion)
                   }
               } else {
                   print("❌ API Failed: \(error ?? "Unknown error")")
                   completion(nil, error ?? "Unknown error")
               }
           }
       }
    func InAPPRestorePurchase(reAuthorizeForExpiredToken  reAttempt : Bool = true, userId : String, recipt_data : String, completion : @escaping (Bool, String?) -> Void) {
        let url = MasterApiData.Restore_Purchase
        var params : [String:Any] = [String:Any]()
        params["c_id"] = userId
        params["receipt_data"] = recipt_data
#if DEBUG
print("App is running in Debug mode")
params["env"] = "sandbox"
#else
print("App is running in Release mode")
params["env"] = ""
 #endif
        
        let auth = Globals.userAuth
        
        print("InAPPRestorePurchaseApiUrl:-", url)
        print("InAPPRestorePurchasepram:-", params)
        
        HTTP.doPost(urlString: url, authorization: auth, params:params) { (response, error) in
            
            if let error = response?.error {
                
                if error.lowercased() == "token is expired" {
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        self.InAPPRestorePurchase(reAuthorizeForExpiredToken: false, userId: userId, recipt_data: recipt_data) { (resp,string)  in
                            completion(resp, error)
                            return
                        }
                    })
                }
                else{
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
}
