
import Foundation

struct SubscriptionInfoModel : Codable {
	let free_days : String?
	var package_list : [Package_list]?
	let version : String?
    
	enum CodingKeys: String, CodingKey {

		case free_days = "free_days"
		case package_list = "package_list"
		case version = "version"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		free_days = try values.decodeIfPresent(String.self, forKey: .free_days)
		package_list = try values.decodeIfPresent([Package_list].self, forKey: .package_list)
		version = try values.decodeIfPresent(String.self, forKey: .version)
	}

}
struct Package_list : Codable {
    let s_name : String?
    let s_id : String?
    let package_id : String?
	var product_id = ""
    let s_subscription_validity : String?
    let s_package : S_package?
    var isSelected = false


    enum CodingKeys: String, CodingKey {

        case s_name = "s_name"
        case s_id = "s_id"
        case package_id = "package_id"
		case product_id = "product_id"
        case s_subscription_validity = "s_subscription_validity"
        case s_package = "s_package"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        s_name = try values.decodeIfPresent(String.self, forKey: .s_name)
        s_id = try values.decodeIfPresent(String.self, forKey: .s_id)
        package_id = try values.decodeIfPresent(String.self, forKey: .package_id)
		product_id = try values.decodeIfPresent(String.self, forKey: .product_id) ?? ""
        s_subscription_validity = try values.decodeIfPresent(String.self, forKey: .s_subscription_validity)
        s_package = try values.decodeIfPresent(S_package.self, forKey: .s_package)
    }

}
struct S_package : Codable {
    let inappplan_id : String
    let recommend : String?
    let package_id : String?
    let package_type : String?
    let period : String?
    let period_interval : String?
    let p_name : String?
    let description : String?
    let circle : String?
    let start_date : String?
    let end_date : String?
    let p_currency : String?
    let p_price : String?
    let tax_value : String?
    let paisa : String?
    let is_subscriber : String?
    let subscription_id : String?
    let subscription_start_date : String?
    let subscription_end_date : String?
    let have_discount : String?
    let price_without_discnt : String?
    let discount_type : String?
    let discount_val : String?
    let ios_have_discount : String?
    let ios_price : String?
    let ios_price_without_discnt : String?
    let ios_discount_val : String?
    let cancelled_at : String?
    let is_cancelled : String?
    let is_special : Int?
    let package_mode : String?
    let left_days : String?
    let left_old_pack_price : String?
    let left_new_pack_price : String?
    let final_price : String?
    let country_code : [String]?
    let iosplan_id : String?
    let discounted_price : String?

    enum CodingKeys: String, CodingKey {

        case inappplan_id = "inappplan_id"
        case recommend = "recommend"
        case package_id = "package_id"
        case package_type = "package_type"
        case period = "period"
        case period_interval = "period_interval"
        case p_name = "p_name"
        case description = "description"
        case circle = "circle"
        case start_date = "start_date"
        case end_date = "end_date"
        case p_currency = "p_currency"
        case p_price = "p_price"
        case tax_value = "tax_value"
        case paisa = "paisa"
        case is_subscriber = "is_subscriber"
        case subscription_id = "subscription_id"
        case subscription_start_date = "subscription_start_date"
        case subscription_end_date = "subscription_end_date"
        case have_discount = "have_discount"
        case price_without_discnt = "price_without_discnt"
        case discount_type = "discount_type"
        case discount_val = "discount_val"
        case ios_have_discount = "ios_have_discount"
        case ios_price = "ios_price"
        case ios_price_without_discnt = "ios_price_without_discnt"
        case ios_discount_val = "ios_discount_val"
        case cancelled_at = "cancelled_at"
        case is_cancelled = "is_cancelled"
        case is_special = "is_special"
        case package_mode = "package_mode"
        case left_days = "left_days"
        case left_old_pack_price = "left_old_pack_price"
        case left_new_pack_price = "left_new_pack_price"
        case final_price = "final_price"
        case country_code = "country_code"
        case iosplan_id = "iosplan_id"
        case discounted_price = "discounted_price"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        inappplan_id = try values.decodeIfPresent(String.self, forKey: .inappplan_id) ?? ""
        recommend = try values.decodeIfPresent(String.self, forKey: .recommend)
        package_id = try values.decodeIfPresent(String.self, forKey: .package_id)
        package_type = try values.decodeIfPresent(String.self, forKey: .package_type)
        period = try values.decodeIfPresent(String.self, forKey: .period)
        period_interval = try values.decodeIfPresent(String.self, forKey: .period_interval)
        p_name = try values.decodeIfPresent(String.self, forKey: .p_name)
        description = try values.decodeIfPresent(String.self, forKey: .description)
        circle = try values.decodeIfPresent(String.self, forKey: .circle)
        start_date = try values.decodeIfPresent(String.self, forKey: .start_date)
        end_date = try values.decodeIfPresent(String.self, forKey: .end_date)
        p_currency = try values.decodeIfPresent(String.self, forKey: .p_currency)
        p_price = try values.decodeIfPresent(String.self, forKey: .p_price)
        tax_value = try values.decodeIfPresent(String.self, forKey: .tax_value)
        paisa = try values.decodeIfPresent(String.self, forKey: .paisa)
        is_subscriber = try values.decodeIfPresent(String.self, forKey: .is_subscriber)
        subscription_id = try values.decodeIfPresent(String.self, forKey: .subscription_id)
        subscription_start_date = try values.decodeIfPresent(String.self, forKey: .subscription_start_date)
        subscription_end_date = try values.decodeIfPresent(String.self, forKey: .subscription_end_date)
        have_discount = try values.decodeIfPresent(String.self, forKey: .have_discount)
        price_without_discnt = try values.decodeIfPresent(String.self, forKey: .price_without_discnt)
        discount_type = try values.decodeIfPresent(String.self, forKey: .discount_type)
        discount_val = try values.decodeIfPresent(String.self, forKey: .discount_val)
        ios_have_discount = try values.decodeIfPresent(String.self, forKey: .ios_have_discount)
        ios_price = try values.decodeIfPresent(String.self, forKey: .ios_price)
        ios_price_without_discnt = try values.decodeIfPresent(String.self, forKey: .ios_price_without_discnt)
        ios_discount_val = try values.decodeIfPresent(String.self, forKey: .ios_discount_val)
        cancelled_at = try values.decodeIfPresent(String.self, forKey: .cancelled_at)
        is_cancelled = try values.decodeIfPresent(String.self, forKey: .is_cancelled)
        is_special = try values.decodeIfPresent(Int.self, forKey: .is_special)
        package_mode = try values.decodeIfPresent(String.self, forKey: .package_mode)
        left_days = try values.decodeIfPresent(String.self, forKey: .left_days)
        left_old_pack_price = try values.decodeIfPresent(String.self, forKey: .left_old_pack_price)
        left_new_pack_price = try values.decodeIfPresent(String.self, forKey: .left_new_pack_price)
        final_price = try values.decodeIfPresent(String.self, forKey: .final_price)
        country_code = try values.decodeIfPresent([String].self, forKey: .country_code)
        iosplan_id = try values.decodeIfPresent(String.self, forKey: .iosplan_id)
        discounted_price = try values.decodeIfPresent(String.self, forKey: .discounted_price)
    }

}
