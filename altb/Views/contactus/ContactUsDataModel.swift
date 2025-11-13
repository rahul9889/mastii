//
//  ContactUsDataModel.swift
//  altb
//
//  Created by Mukul Chauhan  on 10/05/23.
//

import Foundation

struct ContactUsDataModel{
    internal init(account_type: String = "anonymous", attached_screen_shot: [String] = [], app_version: String = "", payment_gateway: String = "", subject: String = "", user_platform: String = "", web_browser_render_engine: String = "", description: String = "", query_type: String = "", priority: String = "", query_sub_type: String = "", user_timezone: String = "", app_name: String = "MASTII", input: String = "1", web_browser_version: String = "", web_browser_name: String = "", web_browser_feature_silverlight: String = "", web_browser_language: String = "", web_browser_cookies: String = "", other_payment_gateway: String = "", email: String = "", status: String = "") {
        self.account_type = account_type
        self.attached_screen_shot = attached_screen_shot
        self.app_version = app_version
        self.payment_gateway = payment_gateway
        self.subject = subject
        self.user_platform = user_platform
        self.web_browser_render_engine = web_browser_render_engine
        self.description = description
        self.query_type = query_type
        self.priority = priority
        self.query_sub_type = query_sub_type
        self.user_timezone = user_timezone
        self.app_name = app_name
        self.input = input
        self.web_browser_version = web_browser_version
        self.web_browser_name = web_browser_name
        self.web_browser_feature_silverlight = web_browser_feature_silverlight
        self.web_browser_language = web_browser_language
        self.web_browser_cookies = web_browser_cookies
        self.other_payment_gateway = other_payment_gateway
        self.email = email
        self.status = status
    }
    
    var account_type = "anonymous"
    var attached_screen_shot: [String] = []
    var app_version = ""
    var payment_gateway = ""
    var subject = ""
    var user_platform = ""
    var web_browser_render_engine = ""
    var description = ""
    var query_type = ""
    var priority = ""
    var query_sub_type = ""
    var user_timezone = ""
    var app_name = "MASTII"
    var input = "1"
    var web_browser_version = ""
    var web_browser_name = ""
    var web_browser_feature_silverlight = ""
    var web_browser_language = ""
    var web_browser_cookies = ""
    var other_payment_gateway = ""
    var email = ""
    var status = ""
}

struct Item {
    var key  = ""
    var value = ""
    var type = ""
    
    internal init(key: String = "", value: String = "", type: String = "") {
        self.key = key
        self.value = value
        self.type = type
    }
}
