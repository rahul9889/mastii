//
//  ActivePackage.swift
//  altb
//
//  Created by Rajeev Sharma on 18/10/22.
//

import Foundation
//DECRIPT - {"free_days":"0","gift":"0","is_subscriber":"0","packages_list":[],"subs_live_item":[],"subs_vod_item":[]}

struct ModelActivePackage: Decodable {
    let expire_days : Int?
    let free_days : String?
    let gift : String?
    let is_subscriber : String?
    let packages_list : [ModelPackageInfo]
    let subs_live_item : [String]?
    let subs_vod_item : [String]?
    let user_days : Int?

    enum CodingKeys: String, CodingKey {

        case expire_days = "expire_days"
        case free_days = "free_days"
        case gift = "gift"
        case is_subscriber = "is_subscriber"
        case packages_list = "packages_list"
        case subs_live_item = "subs_live_item"
        case subs_vod_item = "subs_vod_item"
        case user_days = "user_days"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        expire_days = try values.decodeIfPresent(Int.self, forKey: .expire_days)
        free_days = try values.decodeIfPresent(String.self, forKey: .free_days)
        gift = try values.decodeIfPresent(String.self, forKey: .gift)
        is_subscriber = try values.decodeIfPresent(String.self, forKey: .is_subscriber)
        packages_list = try values.decode([ModelPackageInfo].self, forKey: .packages_list)
        subs_live_item = try values.decodeIfPresent([String].self, forKey: .subs_live_item)
        subs_vod_item = try values.decodeIfPresent([String].self, forKey: .subs_vod_item)
        user_days = try values.decodeIfPresent(Int.self, forKey: .user_days)
    }

}

class userLastPackage_Result : APIResponse {
    let package_detail : lastPackage_Package_detail?
    
    private  enum CodingKeys: String, CodingKey {
        
        case package_detail = "package_detail"
       
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        package_detail = try values.decodeIfPresent(lastPackage_Package_detail.self, forKey: .package_detail)
       
        
        try super.init(from: decoder)
    }
    
}
class lastPackage_Package_detail : Decodable {
    
    var cancelled_at : String?
    var circle : String?
    var country_code : String?
    var description : String?
    var discount_type : String?
    var discount_val : String?
    var end_date : String?
    var final_price : String?
    var have_discount : String?
    var inappplan_id : String?
    var ios_discount_val : String?
    var ios_have_discount : String?
    var ios_price : String?
    var ios_price_without_discnt : String?
    var iosplan_id : String?
    var is_cancelled : String?
    var is_special : Int?
    var is_subscriber : String?
    var left_days : String?
    var left_new_pack_price : String?
    var left_old_pack_price : String?
    var p_currency : String?
    var p_name : String?
    var p_price : String?
    var package_id : String?
    var package_mode : String?
    var package_type : String?
    var paisa : String?
    var period : String?
    var period_interval : String?
    var price_without_discnt : String?
    var recommend : String?
    var start_date : String?
    var subscription_end_date : String?
    var subscription_id : String?
    var subscription_start_date : String?
    var tax_value : String?

    init(cancelled_at : String, circle : String, country_code : String, description : String, discount_type : String, discount_val : String, end_date : String, final_price : String, have_discount : String, inappplan_id : String, ios_discount_val : String, ios_have_discount : String, ios_price : String, ios_price_without_discnt : String, iosplan_id : String, is_cancelled : String, is_special: Int, is_subscriber : String, left_days : String, left_new_pack_price : String, left_old_pack_price : String, p_currency : String, p_name : String, p_price : String, package_id : String, package_mode : String, package_type : String, paisa : String, period : String, period_interval : String, price_without_discnt : String, recommend : String, start_date : String, subscription_end_date : String, subscription_id : String, subscription_start_date : String, tax_value : String ) {
        
        self.cancelled_at = cancelled_at
        self.circle = circle
        self.country_code = country_code
        self.description = description
        self.discount_type = discount_type
        self.discount_val = discount_val
        self.end_date = end_date
        self.final_price = final_price
        self.have_discount = have_discount
        self.inappplan_id = inappplan_id
        self.ios_discount_val = ios_discount_val
        self.ios_have_discount = ios_have_discount
        self.ios_price = ios_price
        self.ios_price_without_discnt = ios_price_without_discnt
        self.iosplan_id = iosplan_id
        self.is_cancelled = is_cancelled
        self.is_special = is_special
        self.is_subscriber = is_subscriber
        self.left_days = left_days
        self.left_new_pack_price = left_new_pack_price
        self.left_old_pack_price = left_old_pack_price
        self.p_currency = p_currency
        self.p_name = p_name
        self.p_price = p_price
        self.package_id = package_id
        self.package_mode = package_mode
        self.package_type = package_type
        self.paisa = paisa
        self.period = period
        self.period_interval = period_interval
        self.price_without_discnt = price_without_discnt
        self.recommend = recommend
        self.start_date = start_date
        self.subscription_end_date = subscription_end_date
        self.subscription_id = subscription_id
        self.subscription_start_date = subscription_start_date
        self.tax_value = tax_value
   
    }

    
}
