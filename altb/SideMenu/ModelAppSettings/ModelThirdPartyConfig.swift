//
//  ModelThirdPartyConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class ModelThirdPartyConfig : Encodable, Decodable {
	
	var AmazonPay = ModelThirdPartyAmazonPay()
	var FreshDesk = ModelThirdPartyFreshDesk()
	var MailCHIMP = ModelThirdPartyMailChimp()
	var Mobikwik = ModelThirdPartyMobikwik()
	var Paypal = ModelThirdPartyPaypal()
	var Paytm = ModelThirdPartyPaytm()
	var PayU = ModelThirdPartyPayU()
	var Razorpay = ModelThirdPartyRazorPay()
}

class ModelThirdPartyPaypal : Encodable, Decodable {
	
	var is_allow = 0
	var PAYPAL_CLIENT_ID = ""
	var PAYPAL_SECRET = ""
}

class ModelThirdPartyPaytm : Encodable, Decodable {
	
	var is_allow = 0
	var PAYTM_ENVIRONMENT = ""
	var PAYTM_MERCHANT_KEY = ""
	var PAYTM_MERCHANT_MID = ""
	var PAYTM_MERCHANT_WEBSITE = ""
	var PAYTM_TXN_UR = ""
}

class ModelThirdPartyRazorPay : Encodable, Decodable {
	
	var is_allow = 0
	var APP_KEY_PRODUCTION = ""
	var APP_KEY_STAGING = ""
	var PUBLISH_KEY = ""
	var SECRET_KEY = ""
}

class ModelThirdPartyPayU : Encodable, Decodable {
	
	var is_allow = 0
	var CLIENT_ID : String? = ""
	var CLIENT_SECRET : String? = ""
	var COMPANY_ID : String? = ""
	var PUBLIC_ID : String? = ""
	var SECOND_KEY_MD5 : String? = ""
}

class ModelThirdPartyMobikwik : Encodable, Decodable {
	
	var is_allow = 0
	var MID : String? = ""
	var PASSWORD : String? = ""
	var SECRET_KEY : String? = ""
	var USERNAME : String? = ""
}

class ModelThirdPartyAmazonPay : Encodable, Decodable {
	
	var is_allow = 0
	var AP_CHECKOUTREVIEWRETURNURL = ""
	var AP_PRIVATE_KEY = ""
	var AP_PUBLIC_KEY_ID = ""
	var AP_STOREID = ""
	var MERCHANT_ID = ""
}

class ModelThirdPartyFreshDesk : Encodable, Decodable {
	
	var is_allow = 0
	var FRESHDESK_API_KEY = ""
	var FRESHDESK_CC_EMAIL_1 = ""
	var FRESHDESK_CC_EMAIL_2 = ""
	var FRESHDESK_PASSWORD = ""
	var FRESHDESK_YOURDOMAIN = ""
}

class ModelThirdPartyMailChimp : Encodable, Decodable {
	
	var is_allow = 0
	var MC_APP_KEY = ""
	var MC_FROM_EMAIL = ""
}
