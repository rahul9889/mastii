//
//  ModelAppSettings.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation


class ModelAppSettings: Encodable, Decodable {
	
    var user_logo : String?
    var banner : String?
    var pagination : String?
    var hamburger : Array<Hamburger>?
    var hamburger_navigation : String?
    var menu : Array<MenuItem>?
    var delete_account : Delete?
    var parental_lock : Array<ParentalLockItem>?
    var settings : Array<SettingPage>?
    var account : Array<AccountPage>?
    var download_content : Array<DownloadContent>?
    var free_logo : String?
    var crown_logo : String?
    var banner_type : String = ""
    var toolbar_ads = ToolbarAds()

}

class Hamburger: Encodable, Decodable {
	
	var height = ""
	var width = ""
	var url = ""
	var identifier = ""
}

class MenuItem: Encodable, Decodable {
	
	var id = ""
	var is_allow = 0
	var name = ""
	var type = ""
    var no_content : String?
}

class Delete: Encodable, Decodable {
	
	var is_allow = 0
	var heading = ""
	var content = DeleteContent()
	var email = DeleteEmail()
	var delete_reason = DeleteReason()
}

class DeleteContent: Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class DeleteEmail: Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
	var placeholder = ""
}

class DeleteReason: Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
	var placeholder = ""
	var dropdown : DeleteDropDown?
}

class DeleteDropDown: Encodable, Decodable {
	
	var is_allow = 0
	var values = Array<DeleteDropDownItem>()
}

class DeleteDropDownItem: Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class ParentalLockItem: Encodable, Decodable {
	
	var is_allow : Int? = 0
	var id = ""
	var heading: String? = ""
	var pin_text: String? = ""
	var pin_digit: Int? = 0
	var text: String? = ""
}

class SettingPage: Encodable, Decodable {
    var hd_video_download : SettingPageItem?
    var auto_play : SettingPageItem?
    var continue_watching : SettingPageItem?
    var download : SettingPageItem?
    var notification : SettingPageItem?
    var parental : SettingPageItem?
    var referred_language : SettingPageItem?

}

class SuccessPageItem: Encodable, Decodable {
    
    var is_allow : Int?
    var placeholder : String?
}


class SettingPageItem: Encodable, Decodable {
    
    var is_allow : Int?
    var text : String?
    var text2 : String?
//    var placeholder: String
    var icon: String?
}

class AccountPage: Encodable, Decodable {
    
    var name = AccountItem()
    var password = AccountItem()
    var email = AccountItem()
    var gender = AccountItem()
    var dob = AccountItem()
    var mobile = AccountItem()
    var state = AccountItem()
    var payment_option = 0
    var transaction_history = 0
    var next_billing_option = 0
    var cancle_subscription = 0
    var delete_account = 0
    var notification : NotificationPage?
}

class AccountItem: Encodable, Decodable {
    
    var is_allow = 0
    var text = ""
    var placeholder = ""
}

class NotificationPage: Encodable, Decodable {
    
    var is_allow = 0
    var text = ""
    var options : Array<NotificationOptions>?
}

class NotificationOptions: Encodable, Decodable {
    
    var is_allow = 0
    var option : String?
}

class DownloadContent: Encodable, Decodable {
    
    var is_allow = 0
    var type = ""
    var flavor = ""
}


