//
//  ModelRegion.swift
//  altb
//
//  Created by Rajeev on 28/11/22.
//

import Foundation

class GlobalSetting: Codable {
    var is_allow: Int = 1
    var is_email_login: Int = 1
    var is_mobile_login: Int = 1
    var is_custom: Int = 0
    var india_mobile_length: Int = 10
    var ROW_mobile_length: Int = 15
    var sms_max_hour_limit: Int = 5
    var sms_max_day_limit: Int = 5
}

class ModelRegion: Codable {
    var global_setting: GlobalSetting = GlobalSetting()
    var country: [ModelCountries] = []
    var state: [ModelStates] = []
}

class ModelCountries: Codable {
    var is_allow: Int = 1
    var name: String = ""
    var dial_code: String = ""
    var mobile_length: Int = 0
    var is_email_login: Int = 1
    var is_mobile_login: Int = 1
    var sms_max_hour_limit: Int = 5
    var sms_max_day_limit: Int = 5
}

class ModelStates: Codable {
    var is_allow: Int = 1
    var name: String = ""
}
