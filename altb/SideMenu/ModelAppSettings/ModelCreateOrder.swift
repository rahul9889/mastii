//
//  ModelCreateOrder.swift
//  altb
//
//  Created by Sandeep Kumar on 23/07/24.
//

import Foundation
class CreateOrderResponse : APIResponse {
    let admin_ref_id : String?
    let app_id : Int?
    let currency : String?
    let discount_amount : Int?
    let discount_type : String?
    let gateway_ref_id : String?
    let gateway_consent_id : String?
    let gateway_type : Int?
    let id : Int?
    let inapp_plan_id : String?
    let iosplan_id : String
    let order_date : String?
    let package_id : Int?
    let package_mode : Int?
    let pg_name : String?
    let razorpay_plan_id : String?
    let rzrpy_trans_id : String?
    let sub_total : Int?
    let subscriber_id : Int?
    let total : Int?
    let trans_id : String?

    enum CodingKeys: String, CodingKey {

        case admin_ref_id = "admin_ref_id"
        case app_id = "app_id"
        case currency = "currency"
        case discount_amount = "discount_amount"
        case discount_type = "discount_type"
        case gateway_ref_id = "gateway_ref_id"
        case gateway_type = "gateway_type"
        case gateway_consent_id = "gateway_consent_id"
        case id = "id"
        case inapp_plan_id = "inapp_plan_id"
        case iosplan_id = "iosplan_id"
        case order_date = "order_date"
        case package_id = "package_id"
        case package_mode = "package_mode"
        case pg_name = "pg_name"
        case razorpay_plan_id = "razorpay_plan_id"
        case rzrpy_trans_id = "rzrpy_trans_id"
        case sub_total = "sub_total"
        case subscriber_id = "subscriber_id"
        case total = "total"
        case trans_id = "trans_id"
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        admin_ref_id = try values.decodeIfPresent(String.self, forKey: .admin_ref_id)
        app_id = try values.decodeIfPresent(Int.self, forKey: .app_id)
        currency = try values.decodeIfPresent(String.self, forKey: .currency)
        discount_amount = try values.decodeIfPresent(Int.self, forKey: .discount_amount)
        discount_type = try values.decodeIfPresent(String.self, forKey: .discount_type)
        gateway_consent_id = try values.decodeIfPresent(String.self, forKey: .gateway_consent_id)
        gateway_ref_id = try values.decodeIfPresent(String.self, forKey: .gateway_ref_id)
        gateway_type = try values.decodeIfPresent(Int.self, forKey: .gateway_type)
        id = try values.decodeIfPresent(Int.self, forKey: .id)
        inapp_plan_id = try values.decodeIfPresent(String.self, forKey: .inapp_plan_id)
        iosplan_id = try values.decode(String.self, forKey: .iosplan_id)
        order_date = try values.decodeIfPresent(String.self, forKey: .order_date)
        package_id = try values.decodeIfPresent(Int.self, forKey: .package_id)
        package_mode = try values.decodeIfPresent(Int.self, forKey: .package_mode)
        pg_name = try values.decodeIfPresent(String.self, forKey: .pg_name)
        razorpay_plan_id = try values.decodeIfPresent(String.self, forKey: .razorpay_plan_id)
        rzrpy_trans_id = try values.decodeIfPresent(String.self, forKey: .rzrpy_trans_id)
        sub_total = try values.decodeIfPresent(Int.self, forKey: .sub_total)
        subscriber_id = try values.decodeIfPresent(Int.self, forKey: .subscriber_id)
        total = try values.decodeIfPresent(Int.self, forKey: .total)
        trans_id = try values.decodeIfPresent(String.self, forKey: .trans_id)
        super.init()
    }

}

