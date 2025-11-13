//
//  PackageList.swift
//  altb
//
//  Created by Rajeev Sharma on 18/10/22.
//

import Foundation

class ModelPackageList : APIResponse {
    
    var package_list = Array< ModelPackageInfo>()
    var free_days = "free_days"
    private enum CodingKeys: String, CodingKey {
            case package_list = "package_list"
            case free_days = "free_days"
        }
    
    init(package_list : Array< ModelPackageInfo>, free_days : String) {
        self.package_list = package_list
        self.free_days = free_days
        super.init()

    }
    
    required init(from decoder: Decoder) throws {
        
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        package_list = try container.decode([ModelPackageInfo].self, forKey: .package_list)
        free_days = try container.decode(String.self, forKey: .free_days)
        
        try super.init(from: decoder)

        }
}

class ModelPackage: Decodable {
    var package_id: String = ""
    var package_type: String = ""
    var period: String = ""
    var period_interval: String = ""
    var p_name: String = ""
    var circle: String = ""
    var start_date: String =  ""
    var end_date: String = ""
    var p_currency: String = ""
    var p_price: String = ""
    var tax_value: String = ""
    var paisa: String = ""
    var is_subscriber: String = ""
    var subscription_id: String = ""
    var subscription_start_date: String = ""
    var subscription_end_date: String = ""
    var have_discount: String = ""
    var price_without_discnt: String = ""
    var discount_type: String = ""
    var discount_val: String = ""
    var ios_have_discount: String = ""
    var ios_price_without_discnt: String = ""
    var ios_discount_val: String = ""
    var cancelled_at: String = ""
    var is_cancelled: String = ""
    var is_special: Int64 = 0
    var package_mode: String = ""
    var left_days: String = ""
    var left_old_pack_price: String = ""
    var left_new_pack_price: String = ""
    var final_price: String = ""
    
    init(package_id : String, package_type : String, period : String, period_interval : String, p_name : String, circle: String, start_date : String, end_date:String, p_currency: String, p_price:String, tax_value:String, paisa:String, is_subscriber:String, subscription_id:String, subscription_start_date:String, subscription_end_date:String, have_discount:String, price_without_discnt:String, discount_type:String, discount_val:String, ios_have_discount:String, ios_price_without_discnt:String, ios_discount_val:String, cancelled_at:String, is_cancelled:String, is_special:Int64, package_mode:String, left_days:String, left_old_pack_price:String,left_new_pack_price:String,final_price:String) {
    
        self.package_id = package_id
        self.package_type = package_type
        self.period = period
        self.period_interval = period_interval
        self.p_name = p_name
        self.circle = circle
        self.start_date =  start_date
        self.end_date = end_date
        self.p_currency = p_currency
        self.p_price = p_price
        self.tax_value = tax_value
        self.paisa = paisa
        self.is_subscriber = is_subscriber
        self.subscription_id = subscription_id
        self.subscription_start_date = subscription_start_date
        self.subscription_end_date = subscription_end_date
        self.have_discount = have_discount
        self.price_without_discnt = price_without_discnt
        self.discount_type = discount_type
        self.discount_val = discount_val
        self.ios_have_discount = ios_have_discount
        self.ios_price_without_discnt = ios_price_without_discnt
        self.ios_discount_val = ios_discount_val
        self.cancelled_at = cancelled_at
        self.is_cancelled = is_cancelled
        self.is_special = is_special
        self.package_mode = package_mode
        self.left_days = left_days
        self.left_old_pack_price = left_old_pack_price
        self.left_new_pack_price = left_new_pack_price
        self.final_price = final_price
    }
}

class ModelPackageInfo: Decodable {
    let autorenew : String?
    let base_pkg_id : String?
    let cancelled_at : String?
    let content_id : String?
    let country_code : [String]?
    let coupon_code : String?
    let currency : String
    let description : String?
    let device_restriction : String?
    let discount_type : String?
    let discount_val : Int?
    let discounted_price : String?
    let download_limit : String?
    let end_date : String?
    let gateway_type : Int?
    let have_discount : String?
    let invoice_url : String?
    let is_cancelled : String?
    let is_special : Int?
    let local_user : String?
    let order_id : String
    let package_id : String
    let package_mode : String?
    let package_type : String?
    let period : String?
    let period_interval : String?
    let pg_mode : String?
    let pg_name : String?
    let pg_ref_id : String?
    let price : String
    let region_type : Int?
    let restriction_type : String?
    let start_date : String?
    let state_code : String?
    let status : String?
    let subscription_end : String
    let subscription_id : String
    let subscription_start : String
    let tax_value : String?
    let title : String?
    let trans_id : String?
    let u_currency : String?
    let u_price : String?

    enum CodingKeys: String, CodingKey {

        case autorenew = "autorenew"
        case base_pkg_id = "base_pkg_id"
        case cancelled_at = "cancelled_at"
        case content_id = "content_id"
        case country_code = "country_code"
        case coupon_code = "coupon_code"
        case currency = "currency"
        case description = "description"
        case device_restriction = "device_restriction"
        case discount_type = "discount_type"
        case discount_val = "discount_val"
        case discounted_price = "discounted_price"
        case download_limit = "download_limit"
        case end_date = "end_date"
        case gateway_type = "gateway_type"
        case have_discount = "have_discount"
        case invoice_url = "invoice_url"
        case is_cancelled = "is_cancelled"
        case is_special = "is_special"
        case local_user = "local_user"
        case order_id = "order_id"
        case package_id = "package_id"
        case package_mode = "package_mode"
        case package_type = "package_type"
        case period = "period"
        case period_interval = "period_interval"
        case pg_mode = "pg_mode"
        case pg_name = "pg_name"
        case pg_ref_id = "pg_ref_id"
        case price = "price"
        case region_type = "region_type"
        case restriction_type = "restriction_type"
        case start_date = "start_date"
        case state_code = "state_code"
        case status = "status"
        case subscription_end = "subscription_end"
        case subscription_id = "subscription_id"
        case subscription_start = "subscription_start"
        case tax_value = "tax_value"
        case title = "title"
        case trans_id = "trans_id"
        case u_currency = "u_currency"
        case u_price = "u_price"
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        autorenew = try values.decodeIfPresent(String.self, forKey: .autorenew)
        base_pkg_id = try values.decodeIfPresent(String.self, forKey: .base_pkg_id)
        cancelled_at = try values.decodeIfPresent(String.self, forKey: .cancelled_at)
        content_id = try values.decodeIfPresent(String.self, forKey: .content_id)
        country_code = try values.decodeIfPresent([String].self, forKey: .country_code)
        coupon_code = try values.decodeIfPresent(String.self, forKey: .coupon_code)
        currency = try values.decode(String.self, forKey: .currency)
        description = try values.decodeIfPresent(String.self, forKey: .description)
        device_restriction = try values.decodeIfPresent(String.self, forKey: .device_restriction)
        discount_type = try values.decodeIfPresent(String.self, forKey: .discount_type)
        discount_val = try values.decodeIfPresent(Int.self, forKey: .discount_val)
        discounted_price = try values.decodeIfPresent(String.self, forKey: .discounted_price)
        download_limit = try values.decodeIfPresent(String.self, forKey: .download_limit)
        end_date = try values.decodeIfPresent(String.self, forKey: .end_date)
        gateway_type = try values.decodeIfPresent(Int.self, forKey: .gateway_type)
        have_discount = try values.decodeIfPresent(String.self, forKey: .have_discount)
        invoice_url = try values.decodeIfPresent(String.self, forKey: .invoice_url)
        is_cancelled = try values.decodeIfPresent(String.self, forKey: .is_cancelled)
        is_special = try values.decodeIfPresent(Int.self, forKey: .is_special)
        local_user = try values.decodeIfPresent(String.self, forKey: .local_user)
        order_id = try values.decode(String.self, forKey: .order_id)
        package_id = try values.decode(String.self, forKey: .package_id)
        package_mode = try values.decodeIfPresent(String.self, forKey: .package_mode)
        package_type = try values.decodeIfPresent(String.self, forKey: .package_type)
        period = try values.decodeIfPresent(String.self, forKey: .period)
        period_interval = try values.decodeIfPresent(String.self, forKey: .period_interval)
        pg_mode = try values.decodeIfPresent(String.self, forKey: .pg_mode)
        pg_name = try values.decodeIfPresent(String.self, forKey: .pg_name)
        pg_ref_id = try values.decodeIfPresent(String.self, forKey: .pg_ref_id)
        price = try values.decode(String.self, forKey: .price)
        region_type = try values.decodeIfPresent(Int.self, forKey: .region_type)
        restriction_type = try values.decodeIfPresent(String.self, forKey: .restriction_type)
        start_date = try values.decodeIfPresent(String.self, forKey: .start_date)
        state_code = try values.decodeIfPresent(String.self, forKey: .state_code)
        status = try values.decodeIfPresent(String.self, forKey: .status)
        subscription_end = try values.decode(String.self, forKey: .subscription_end)
        subscription_id = try values.decode(String.self, forKey: .subscription_id)
        subscription_start = try values.decode(String.self, forKey: .subscription_start)
        tax_value = try values.decodeIfPresent(String.self, forKey: .tax_value)
        title = try values.decodeIfPresent(String.self, forKey: .title)
        trans_id = try values.decodeIfPresent(String.self, forKey: .trans_id)
        u_currency = try values.decodeIfPresent(String.self, forKey: .u_currency)
        u_price = try values.decodeIfPresent(String.self, forKey: .u_price)
    }

}
