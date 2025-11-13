//
//  Constants.swift
//  altb
//
//  Created by Raju Panwar on 03/10/22.
//

import Foundation
import UIKit

struct Constants {
	
	static let decryptKeys = DecryptKeys()
	static let auth = Auth()
	static let server = ServerRes()
    static let endPoint = ServerEndPoints()
    static var isFromViewAll = false
    //static let tempUserId = "850294"
    static let dropDownIdentifier = "DropDown"
    static let cellHeight = 165

}

struct DecryptKeys {
	
	let iv = "0543737198408118"
	let key = "89H49I12T20E5424"
}

struct Auth {
	
	//let key = "abd07061a3dd9851e3c9dd551e68e268e178fbf858c0e1218d8ca3a7bb203b0b0e3c002cd7b4977d39a370b0514b09eb489e348747a8f3c0490c90debaa1c795da199aced680dd981fe01500081afe69"  //for masti app
    
    let key = "abd07061a3dd9851e3c9dd551e68e268e178fbf858c0e1218d8ca3a7bb203b0b0e3c002cd7b4977d39a370b0514b09eb489e348747a8f3c0490c90debaa1c795da199aced680dd981fe01500081afe69"
    //"abd07061a3dd9851e3c9dd551e68e26838b29e87b2baa479c0eb53c95cac2e6be625bb88a3c9fa98fff51dd55526a5976b4cb720e4a388a1d9931df943b3668b24542478711d637037f73721257a79d9"
    
//    let appsFlyerDevKey = "GPTdhY4ynZknEDQM3S8VLE"
    let appsFlyerDevKey = "KEYvFYnUNoNGjm3fxfSYaS"

//    let appleAppID = "1659265340"
    let appleAppID = "1080276092"

    let kAppGroupName = "group.com.multitv.altbalaji.WEGNotificationGroup"
    
    let CONVIVA_PRODUCTION_CUSTOMER_KEY = "667adf8e6386aec1b5f06cb8e393ac48e2354685"

    let AdMobAppID = "ca-app-pub-9747334080460700~5490956631"
    let AdMobUnitID = "ca-app-pub-9747334080460700/9473066699"

    let CastAppID = "569D3387"
}

struct ServerRes {
    //let url = "https://api-altb.multitvsolution.com:9010/automatorapi/v10/master/url_static/device/ios/"

//	let url = "https://staging.multitvsolution.com:9011/automatorapi/v9/"
//  let url = "https://api-altb.multitvsolution.com:9010/automatorapi/v10/" // Previous
//    let url = "https://api.altt.studio/automatorapi/v10/" // UAT
//    let url = "https://preprod.altt.co.in:9018/automatorapi/v10/"
//    let url  = "https://creatorapi.creatorott.com/ottapi/v1/"//master/cloudfront/url_static/device/ios"                     //MARK:  for masti app
    let url  = "https://api.mastii.in/ottapi/v1/"
      let url2 = "https://api.mastii.in/ottapi/v1/"
    let url3 = "https://api.mastii.in/ottapi/v1/"
   //let url = "https://apidev-altb.multitvsolution.com:9011/automatorapi/v10/"
    
    let analytics_BASE_URL =  ""//https://analytics.altt.studio/mserviceapi/v10
//    let masterSyncApi_BASE_URL = "https://creatorapi.creatorott.com/configration/1061/"
//    let masterSyncApi_BASE_URL = "https://preprod.altt.co.in/"
//    let masterSyncApi_BASE_URL = "https://creatorsubs.creatorott.com/ott_subscription/v1/"
    let masterSyncApi_BASE_URL = "https://json.mastii.in/configuration/"
}

struct ServerEndPoints {
    // POST API's
    static let postSendEmailVerificationCode = "user/genrate/otp"//"send/otp"
    static let postVerifyEmailCode = "verify/otp"
   // static let postVerifyLinkMobileCode = "user/verify/otp"//"user/verify_otp"
    static let postVerifyLinkMobileCode = "user/verify/otp"//"forgot/user/verify/otp"// MARK: for masti
    static let postEditProfile = "user/edit"
    
    // GET API's
    static let searchByTag = "content/list"
    static let searchById = "content/list/device/ios/current_offset/0/max_counter/10/season_id/"
    
    //VOD List
    static let getVODList = "content/list/device/ios/current_offset/0/max_counter/10/cat_id/"
    
    //Transaction History ( My Account)
    static let getTransactionHistoryList = "billing/history"
    
    //Continue watching API
    static let getContinueWatching = "content/userrelated_content/device/ios/current_offset/0/type/watching/user_id/"
    //Continue watchlist API
    static let getWatchList = "content/userrelated_content"
    //Continue Liked List API
    static let getLikedList = "content/userrelated_content"
    //Recommended content with and without userid
    static let getRecommendedContentList = "content/recomended"
    
    //Billing history of subscription plan
    //static let getBillingHistoryOfSubscriptionPlan = "billing/history/u_id/"
    
    //Popular Search
    static let getPopularSearch = "content/popularsearch"

    //Recent search
    static let getRecentSearch = "content/recentsearch"
    
    static let getSceneContent = "content/assets"
    
//    static let deleteAccount = "delete/account/user"
    static let deleteAccount = "contactus/send"                       //MARK: for masti"
    
    //1) Subscription packages list
    static let getSubscriptionList = "spackage/subscription/device"
    
    static let addToPopular = "popular/content/add" //"add/popular/content"
    
//    static let getActiveSubscriptionPackage = "https://subsapi-altb.multitvsolution.com:8084/subscriptionapi/v9/spackage/user_packages/device"
    
//    static let cancelActiveSubscriptionPackage = "https://creatorapi.creatorott.com/ottapi/v1/subscriptionapi/v9/subscription/cancel_subscription"
    static let cancelActiveSubscriptionPackage = "https://creatorsubs.creatorott.com/ott_subscription/v1/subscription/cancel_subscription"
    static let onetime_create_order = "https://subs.mastii.in/ott_subscription/v1/subscription/onetime_create_order/device/ios"
    
    /*"https://subsapidev-altb.multitvsolution.com:8084/subscriptionapi/v9/subscription/onetime_create_order/device/ios"*/
    
//    static let onetime_complete_order = "https://creatorapi.creatorott.com/ottapi/v1/subscriptionapi/v9/subscription/onetime_complete_order"
    static let onetime_complete_order = "https://creatorsubs.creatorott.com/ott_subscription/v1/subscription/onetime_complete_order"
    
    //Parental control API to restrict content
    static let postCreateParentalControllerPin = "parental/create/pin"
    // Parental Control Set restriction level
    static let postSetParentalControllerRestrictionLevel = "parental/restriction/level"
    static let postValidateParentalPin = "parental/auth"
    static let postChangeParentalPin = "parental/pin/change"
    static let postForgetPinSendOtp = "parental/forget/otp/send"
    static let postForgetPinResetByValidatingOtp = "parental/forget/pin"
    
    // Development
    //static let APP_CONFIGURATION_JSON =  "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-main-dev.json"
    // Production
//    static let APP_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-main.json"
//    static let APP_CONFIGURATION_JSON = "https://creatorapi.creatorott.com/configration/1061/config-main.json"
    static let APP_CONFIGURATION_JSON = "https://static.creatorott.com/configration/1099/config-main.json"//MARK: for masti
       
    
    static let APP_GET_GENRE_DATA = "https://creatorapi.creatorott.com/configration/1061/genre_category.json"

    //Inner Json
    //static let APP_INNER_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-inner-dev.json"
//    static let APP_INNER_CONFIGURATION_JSON = "https://creatorapi.creatorott.com/configration/1061/config-inner.json"
    static let APP_INNER_CONFIGURATION_JSON = "https://static.creatorott.com/configration/1099/config-inner.json"  //MARK: for masti
    
  
    //Country Json
    //static let COUNTRY_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-country-dev.json"
//    static let COUNTRY_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-country.json"
//    static let COUNTRY_CONFIGURATION_JSON = "https://creatorapi.creatorott.com/configration/1061/config-country.json"  //old 
    static let COUNTRY_CONFIGURATION_JSON = "https://static.creatorott.com/configration/1099/config-country.json"//MARK: for masti
    
    
    //Error Messages
    //static let APP_ERROR_MESSAGE_CONFIGURATION_JSON  = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-error-messages-dev.json"

//    static let APP_ERROR_MESSAGE_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-error-messages.json"
//    static let APP_ERROR_MESSAGE_CONFIGURATION_JSON = "https://creatorapi.creatorott.com/configration/1061/config-error-messages.json"
    static let APP_ERROR_MESSAGE_CONFIGURATION_JSON = "https://static.creatorott.com/configration/1099/config-error-messages.json" //MARK: for masti
    
    //Popups
    //static let APP_POPUP_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-popup-dev.json"
//    static let APP_POPUP_CONFIGURATION_JSON = "https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/config-popup.json"
    
//    static let APP_POPUP_CONFIGURATION_JSON = "https://creatorapi.creatorott.com/configration/1061/config-popup.json"
    static let APP_POPUP_CONFIGURATION_JSON = "https://static.creatorott.com/configration/1099/config-popup.json" //MARK: for masti
    //"https://d396a7nqq8wyns.cloudfront.net/multitv/configration/1061/configuration_local.json"
        
    static let postConsent = "consent/add"
    
    static let updateSettings = "settings"
    
    static let getUserSettings = "get/settings"
    
    static let getAgeGroup = "age_group/list"
    
    static let lookup = "user/lookup"
    
    static let verifyOTP = "user/verify/otp"//"user/verify_otp"
    
    static let resendOTP = "user/genrate/otp"//"user/resend/otp"
    
    static let forgotOTP = "user/genrate/otp"//"forgot/user/verify/otp"//"user/forgot/otp"
    
    static let resetPassword = "user/resetpassword"
    
    static let userLink = "user/forgot/link"
    static let logOut = "auth/device/logout"

    
    
    static let support = "https://api.mastii.in/ottapi/v1/contactus/send" //MARK: for masti
    
    
    
    
    
    
    
    
    
    static let socialLogin = "user/social"
    static let phonelogin = "user/login/phone"
    static let contentifAllowed = "content/ifallowed"
    static let deviceIfAllowed = "device/ifallowed"
    static let activationURL = "activation/validate"
    static let contactUsSupport = "https://payment-ms.altt.studio/freshdesk/contactus"
    static let getEpisodesForSeason = "content/list"
    static let addToWatchList = "content/addwatchlist"
    static let clearWatchList = "clear/watchlist"
    static let clearContinueWatchlist = "clear/continue/watching"
    static let watchList = "content/watchlist"
    static let contentUserBehavior = "content/user_behavior"
    static let contentRecomended = "content/recomended"
    static let similarContentList =  "content/list"
    static let contentDetail = "content/detail"///device/ios/content_id/"//MARK: 
    static let user_content_Detail = "user/content/data"
    static let home3 = "content/home3"
    
    static let home4 = "content/home4"
    static let catList = "content/catlist"
    static let continueWatching = "content/continue_watching"
    static let home_Language = "content/LangContent"
    static let maaster_Sync = "master_prod.json"
    static let analytics_Msservices = "analyticapi/analytics-data"
    static let access_Token = "auth/access/token"
    static let userrelated_Content = "content/userrelated_content"
    static let login = "user/login"
    static let add = "user/add"
    static let getShorts = "get_shorts"
    
    static let subs_user_subscriptions = "spackage/user_packages"//"subscriptionapi/v9/spackage/user_packages"
    static let last_Package = "get/last/package"
    static let stream_url = "get/stream"
    static let genre_list = "content/genre/list"
    
}

struct AppMessages {
    static let kNoNetworkTitle = "No internet connection"
    static let kNoNetworkMessage = "The Internet connection appears to be offline." //"Please check your internet connection and try again."
}

enum HttpMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

//WebEngage Licence code - 82617b95
