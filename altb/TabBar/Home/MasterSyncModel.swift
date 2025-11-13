//
//  MasterSyncModel.swift
//  altb
//
//  Created by Multi TV on 08/07/23.
//

import Foundation

struct MasterApiData: Codable {
    
    static  func saveMasterApi(data:[String : Any]?) {
        
        let userDefaults = UserDefaults.standard
        userDefaults.setValue(data, forKey: "masterApis")
        userDefaults.synchronize()
        
    }
    
    static  func getMasterApiData() -> MasterSyncModel? {
        
        if let data = UserDefaults.standard.object(forKey: "masterApis") as? [String : Any] {
            do {
                let dataNew = JsonConverter.jsonToNSData(json: data)
                
                if let mainData = dataNew as? Data {
                    let config = try JSONDecoder().decode(MasterSyncModel.self, from: mainData)
                    return config
                }
                
            }catch {
                return nil
            }
            
        }
        return nil
    }
//    static  var ipApi : String {
//        return (getMasterApiData()?.result?.ip_location ?? Constants.server.url3 + ServerEndPoints.ip_location ) + "/device/ios/"
//    }
    
    static  var home4 : String {
        return (getMasterApiData()?.result?.home4 ?? Constants.server.url + ServerEndPoints.home4 ) + "/device/ios/"
    }
    static  var continue_watching : String {
        return (getMasterApiData()?.result?.continue_watching ?? Constants.server.analytics_BASE_URL + ServerEndPoints.continueWatching) + "/device/ios/"
    }
    static  var watchlist : String {
        return (getMasterApiData()?.result?.watchlist ?? Constants.server.url + ServerEndPoints.watchList) + "/device/ios/"
    }
    static  var add_watchlist : String {
        return (getMasterApiData()?.result?.add_watchlist ?? Constants.server.url + ServerEndPoints.addToWatchList)/* + "/device/ios"*/
    }
    
    static  var clear_watchlist : String {
        return (getMasterApiData()?.result?.clear_watchlist ?? Constants.server.url + ServerEndPoints.clearWatchList)
    }
    static  var analytics_mservice : String {
        return (getMasterApiData()?.result?.analytics_mservice ?? Constants.server.analytics_BASE_URL + ServerEndPoints.analytics_Msservices) + "/device/ios"
    }
    static  var lang_content : String {
        return (getMasterApiData()?.result?.lang_content ?? Constants.server.analytics_BASE_URL + ServerEndPoints.home_Language) + "/device/ios/"
    }
    static  var list : String {
        return (getMasterApiData()?.result?.list ?? Constants.server.url + ServerEndPoints.similarContentList) + "/device/ios/"
    }
    static  var activation_validate : String {
        return (getMasterApiData()?.result?.activation_validate ??  Constants.server.url + ServerEndPoints.activationURL)
    }
    static  var otp_mail_verify : String {
        return (getMasterApiData()?.result?.otp_mail_verify ??  Constants.server.url + ServerEndPoints.postSendEmailVerificationCode)
    }
    static  var generate_otp : String {
        return (getMasterApiData()?.result?.generate_otp ??  Constants.server.url + ServerEndPoints.postSendEmailVerificationCode)
    }
    static  var user_verify_otp : String {
        return (getMasterApiData()?.result?.user_verify_otp ??  Constants.server.url + ServerEndPoints.postVerifyEmailCode)
    }
    static  var verify_otp : String {
        return (getMasterApiData()?.result?.verify_otp ??  Constants.server.url2 + ServerEndPoints.postVerifyLinkMobileCode)
    }
    static  var edit : String {
        return (getMasterApiData()?.result?.edit ??  Constants.server.url + ServerEndPoints.postEditProfile) + "/device/ios"
    }
    static  var search : String {
        return (getMasterApiData()?.result?.search ??  Constants.server.url + ServerEndPoints.searchByTag) + "/device/ios/"
    }
    static  var billing_history : String {
        return (getMasterApiData()?.result?.billing_history ??  Constants.server.url + ServerEndPoints.getTransactionHistoryList) + "/device/ios/u_id/"
    }
    static  var userrelated : String {
        return (getMasterApiData()?.result?.userrelated ??  Constants.server.url + ServerEndPoints.getWatchList) + "/device/ios/current_offset/0/type/watchlist/user_id/"
    }
    static  var userrelated_Liked : String {
        return (getMasterApiData()?.result?.userrelated ??  Constants.server.url + ServerEndPoints.getLikedList) + "/device/ios/current_offset/0/type/liked/user_id/"
    }
    static  var recomended : String {
        return (getMasterApiData()?.result?.recomended ??  Constants.server.url + ServerEndPoints.getRecommendedContentList) + "/device/ios/current_offset/0/max_counter/10"
    }
//    static  var getPopularSearch : String {
//        return (getMasterApiData()?.result?.recomended ??  Constants.server.url + ServerEndPoints.getPopularSearch) + "/device/ios"
//    }
    static  var getPopularSearch : String {
        return (Constants.server.url + ServerEndPoints.getPopularSearch) + "/device/ios"
    }

    static  var recent_search : String {
        return (getMasterApiData()?.result?.recent_search ??  Constants.server.url + ServerEndPoints.getRecentSearch) + "/device/ios"
    }
    static  var extra_list : String {
        return (getMasterApiData()?.result?.extra_list ??  Constants.server.url + ServerEndPoints.getSceneContent) + "/device/ios/"
    }
    static  var delete_account : String {
        return (getMasterApiData()?.result?.delete_account ??  Constants.server.url + ServerEndPoints.deleteAccount)
    }
    static  var subs_package_list : String {
        return (getMasterApiData()?.result?.subs_package_list ??  Constants.server.masterSyncApi_BASE_URL + ServerEndPoints.getSubscriptionList) + "/ios/loc/"
    }
    static  var popular_add : String {
        return (getMasterApiData()?.result?.popular_add ??  Constants.server.url + ServerEndPoints.addToPopular)
    }
    
//    static  var active_subs_package_list : String {
//        return (getMasterApiData()?.result?.subs_package_list ?? ServerEndPoints.getActiveSubscriptionPackage) + "/ios/uid/"
//    }
    static  var cancel_subscription : String {
        return (getMasterApiData()?.result?.cancel_subscription ?? ServerEndPoints.cancelActiveSubscriptionPackage) + "/device/ios"
    }
    
    static  var subs_complete_order_onetime : String {
        return (getMasterApiData()?.result?.subs_complete_order_onetime ?? ServerEndPoints.onetime_complete_order) + "/device/ios"
    }
    static  var parental_add : String {
        return (getMasterApiData()?.result?.parental_add ??  Constants.server.url + ServerEndPoints.postCreateParentalControllerPin)
    }
    static  var parental_level : String {
        return (getMasterApiData()?.result?.parental_level ??  Constants.server.url + ServerEndPoints.postSetParentalControllerRestrictionLevel)
    }
    static  var parental_validate : String {
        return (getMasterApiData()?.result?.parental_validate ??  Constants.server.url + ServerEndPoints.postValidateParentalPin) + "/device/ios"
    }
    static  var parental_change : String {
        return (getMasterApiData()?.result?.parental_change ??  Constants.server.url + ServerEndPoints.postChangeParentalPin) 
    }
    static  var parental_forgot : String {
        return (getMasterApiData()?.result?.parental_forgot ??  Constants.server.url + ServerEndPoints.postForgetPinSendOtp)
    }
    static  var parental_reset_pin : String {
        return (getMasterApiData()?.result?.parental_reset_pin ??  Constants.server.url + ServerEndPoints.postForgetPinResetByValidatingOtp)
    }
    static  var consent : String {
        return (getMasterApiData()?.result?.consent ??  Constants.server.url + ServerEndPoints.postConsent)
    }
    static  var setting : String {
        return (getMasterApiData()?.result?.setting ??  Constants.server.url + ServerEndPoints.updateSettings)
    }
    static  var get_setting : String {
        return (getMasterApiData()?.result?.get_setting ??  Constants.server.url + ServerEndPoints.getUserSettings) + "/device/ios/u_id/"
    }
    static  var age_group : String {
        return (getMasterApiData()?.result?.age_group ??  Constants.server.url + ServerEndPoints.getAgeGroup) + "/device/ios"
    }
    static  var lookup : String {
        return (getMasterApiData()?.result?.lookup ??  Constants.server.url2 + ServerEndPoints.lookup)
    }
    // 40
    static  var createorder : String {
        return (getMasterApiData()?.result?.subs_create_order_onetime ?? ServerEndPoints.onetime_create_order) + "/device/ios"
    }
    static  var resend_otp : String {
        return (getMasterApiData()?.result?.resend_otp ?? Constants.server.url + ServerEndPoints.resendOTP)
    }
    static  var forgot : String {
        return (getMasterApiData()?.result?.forgot ?? Constants.server.url2 + ServerEndPoints.forgotOTP)
    }
    static  var reset_password : String {
        return (getMasterApiData()?.result?.reset_password ?? Constants.server.url + ServerEndPoints.resetPassword)
    }
    static  var forgot_link : String {
        return (getMasterApiData()?.result?.forgot_link ?? Constants.server.url + ServerEndPoints.userLink)
    }
    static  var logout : String {
        return (getMasterApiData()?.result?.logout ?? Constants.server.url + ServerEndPoints.logOut)
    }
    static  var social : String {
        return (getMasterApiData()?.result?.social ?? Constants.server.url + ServerEndPoints.socialLogin)
    }
    static  var login_phone : String {
        return (getMasterApiData()?.result?.login_phone ?? Constants.server.url + ServerEndPoints.phonelogin) + "/device/ios"
    }
    static  var ifallowed : String {
        return (getMasterApiData()?.result?.ifallowed ?? Constants.server.url + ServerEndPoints.contentifAllowed) 
    }
    static  var device_ifallowed : String {
        return (getMasterApiData()?.result?.device_ifallowed ?? Constants.server.url + ServerEndPoints.deviceIfAllowed)
    }
    static  var contact_us : String {
        return (getMasterApiData()?.result?.contact_us ?? ServerEndPoints.contactUsSupport)
    }
        //MARK: Added for MAsti contact Us
    static  var Support : String {
        return (getMasterApiData()?.result?.contact_us ?? ServerEndPoints.support)
        
    }
  
    static  var getEpisodesForSeason : String {
        return (getMasterApiData()?.result?.list ?? Constants.server.url + ServerEndPoints.getEpisodesForSeason) + "/device/ios/"
    }
    static  var clear_continue_watching : String {
        return (getMasterApiData()?.result?.clear_continue_watching ?? Constants.server.url + ServerEndPoints.clearContinueWatchlist)
    }
    static  var user_behavior : String {
        return (getMasterApiData()?.result?.user_behavior ?? Constants.server.url + ServerEndPoints.contentUserBehavior) + "/device/ios/"
    }
    static  var user_content_data : String {
        return (getMasterApiData()?.result?.user_content_data ?? Constants.server.analytics_BASE_URL + ServerEndPoints.user_content_Detail) + "/device/ios"
    }
    static  var detail : String {
        return (getMasterApiData()?.result?.detail ?? Constants.server.url + ServerEndPoints.contentDetail) + "/device/ios/content_id/"
    }
    static  var home_cat : String {
        return (getMasterApiData()?.result?.home_cat ?? Constants.server.url + ServerEndPoints.home3) + "/device/ios/"
    }
    static  var catlist : String {
        return (getMasterApiData()?.result?.catlist ?? Constants.server.url + ServerEndPoints.catList) + "/device/ios"
    }
    static  var auth_access_token : String {
        return (getMasterApiData()?.result?.auth_access_token ?? Constants.server.url +  ServerEndPoints.access_Token)
    }
    static  var searchByTag : String {
        return (getMasterApiData()?.result?.list ?? Constants.server.url +  ServerEndPoints.searchByTag) + "/device/ios/"
    }
    static  var Continue_userrelated : String {
        return (getMasterApiData()?.result?.userrelated ??  Constants.server.url + ServerEndPoints.getWatchList) + "/device/ios/current_offset/"
    }
    static  var login : String {
        return (getMasterApiData()?.result?.login ?? Constants.server.url + ServerEndPoints.login) + "/device/ios"
    }
    static  var add : String {
        return (getMasterApiData()?.result?.add ?? Constants.server.url + ServerEndPoints.add) + "/device/ios"
    }
    
    static  var user_package : String {
        return (getMasterApiData()?.result?.subs_user_subscriptions ?? Constants.server.masterSyncApi_BASE_URL + ServerEndPoints.subs_user_subscriptions) + "/device/ios/uid/"
    }
    
    static  var last_package_inapp_purchase : String {
        return (getMasterApiData()?.result?.last_package_inapp_purchase ?? Constants.server.url + ServerEndPoints.last_Package) + "/device/ios/uid/"
    }
    static  var stream_url : String {
        return (getMasterApiData()?.result?.stream_url ?? Constants.server.url + ServerEndPoints.stream_url)
    }
    
    static  var genre_list : String {
        return (getMasterApiData()?.result?.genre_list ?? Constants.server.url + ServerEndPoints.stream_url)
        
    }
    
    static  var abuse : String {
        return (getMasterApiData()?.result?.abuse ?? "")
    }
    static  var get_shorts : String {
        return (getMasterApiData()?.result?.get_shorts ?? Constants.server.url + ServerEndPoints.getShorts)
    }
    static  var Restore_Purchase : String {
        return (getMasterApiData()?.result?.restore_purchase ?? "https://subs.mastii.in/ott_subscription/v1/ios/restore/purchase")
    }
}

class MasterSyncModel : APIResponse {
    var result : MasterSync_Result?

    enum CodingKeys: String, CodingKey {

        case result = "result"
    }

    init(result : MasterSync_Result) {
        self.result = result
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        result = try values.decodeIfPresent(MasterSync_Result.self, forKey: .result)
        try super.init(from: decoder)
    }

}
struct MasterSync_Result : Decodable {
    var abuse : String?
    var activation_code : String?
    var add : String?
    var add_watchlist : String?
    var addetail : String?
    var advance_search : String?
    var age_group : String?
    var analytics : String?
    var analytics_mservice : String?
    var autosuggest : String?
    var billing_history : String?
    var cancel_subscription : String?
    var catlist : String?
    var channel_detail : String?
    var channel_list : String?
    var clear_continue_watching : String?
    var clear_watchlist : String?
    var comment_add : String?
    var comment_list : String?
    var consent : String?
    
    var contact_us : String?
    var coupon_validate : String?
    var csession : String?
    var delete_account : String?
    var detail : String?
    var user_content_data : String?
    var deviceinfo : String?
    var dislike : String?
    var dob_complete_order : String?
    var drm : String?
    var edit : String?
    var extra_list : String?
    var favlist : String?
    var favorite : String?
    var user_favorite_content : String?
    var feedback : String?
    var forgot : String?
    var forgot_link : String?
    var genre : String?
    var genre_list : String?
    var get_setting : String?
    var home : String?
    var home_cat : String?
    var home4 : String?
    var continue_watching : String?
    var lang_content : String?
    var ifallowed : String?
    var device_ifallowed : String?
    var isplaybackallowed : String?
    var like : String?
    var list : String?
    var live : String?
    var login : String?
    var logout : String?
    var device_list : String?
    var login_phone : String?
    var lookup : String?
    var menu : String?
    var otp_generate : String?
    var otp_mail_verify : String?
    var generate_otp : String?
    var pages : String?
    var parental_add : String?
    var parental_change : String?
    var parental_forgot : String?
    var parental_level : String?
    var parental_reset_pin : String?
    var parental_validate : String?
    var playlist : String?
    var popular_add : String?
    var popular_search : String?
    var privacy_policy : String?
    var push_content : String?
    var rating : String?
    var recent_search : String?
    var recomended : String?
    var renew_download : String?
    var reset_password : String?
    var reset_password_link : String?
    var search : String?
    var setting : String?
    var social : String?
    var subs_cancel_subscription : String?
    var subs_complete_gift_order : String?
    var subs_complete_order_autorenewl : String?
    var subs_complete_order_onetime : String?
    var subs_create_gift_order : String?
    var subs_create_order_autorenewl : String?
    var subs_create_order_onetime : String?
    var subs_free_subscription : String?
    var subs_package_list : String?
    var subs_paytm_checksum : String?
    var subs_paytm_verifychecksum : String?
    var subs_redeem_coupon : String?
    var subs_redeem_refferal : String?
    var subs_user_subscriptions : String?
    var subscribe : String?
    var t_c : String?
    var udatedevice : String?
    var unsubscribe : String?
    var user_behavior : String?
    var userrelated : String?
    var verify_otp : String?
    var user_verify_otp : String?
    var resend_otp : String?
    var version : String?
    var version_check : String?
    var watchduration : String?
    var watchlist : String?
    var createorder : String?
    var paytm_otp_verify_recurring : String?
    var paypal_complete_order : String?
    var mobikwik : String?
    var activation_validate : String?
    var auth_access_token : String?
    var lazypay_otp_resend : String?
    var lazypay_payment : String?
    var count_otp_email : String?
    var user_package : String?
    var count_otp_contact : String?
    var paytm_verify_payment : String?
    var mobikwik_verify_payment : String?
    var payu_verify_payment : String?
    var check_email : String?
    var last_package_inapp_purchase : String?
    var stream_url: String
    var get_shorts : String?
    var restore_purchase : String?
//    var ip_location: String?
}

class JsonConverter {
   
   static func nsdataToJSON(data: NSData) -> [String : Any]? {
        do {
            return try JSONSerialization.jsonObject(with: data as Data, options: .mutableContainers) as? [String : Any]
        } catch let myJSONError {
            print(myJSONError)
        }
        return nil
    }

    // Convert from JSON to nsdata
   static func jsonToNSData(json: [String : Any]) -> NSData? {
        do {
            return try JSONSerialization.data(withJSONObject: json, options: JSONSerialization.WritingOptions.prettyPrinted) as NSData
        } catch let myJSONError {
            print(myJSONError)
        }
        return nil
    }
}
