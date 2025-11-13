//
//  ModelConfigurations.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class ModelConfigurations: Encodable, Decodable {
    
    var Player = Array<ModelPlayerSettings>()
    var App = Array<ModelAppSettings>()
    //var language = Array<ModelRegionalLanguageList>()
    var language : String?
    var Form = Array<ModelFormConfig>()
    var Others : OthersConfigurations?
    
    
    //var ThirdParty = Array<ModelThirdPartyConfig>()
    //var payment_providers = Array<ModelPaymentProviderConfig>()

}

//
class ModelInnerConfigurations: Encodable, Decodable {
    
    var App = Array<ModelTroubleshoot>()
    var Form = Array<ModelInnerFormConfig>()
    var payment_providers = Array<ModelPaymentProviderConfig>()
}

class ModelErrorMessageConfigurations: Encodable, Decodable {
    
    var messages = Array<ModelMessages>()
    
}

class ModelPopupConfigurations: Encodable, Decodable {
    
    var PopupList = Array<ModelPopupList>()
    
}




class OthersConfigurations: Encodable, Decodable {
    
    var ContinueFree : ContinueFreeConfiguration?
    var password_policy : PasswordPolicyConfigurations?
    var restore_purchase: RestorePurchaseConfiguration?
    var restore_subscription: RestoreSubscriptionConfiguration?
    var cooling_time: cooling_timefiguration?
    var api_ip_request : Int?
    var ios_force_update: IosForceUpdate?
}
class IosForceUpdate: Encodable, Decodable {
    var is_allow: Int?
    var update_msg: String?
    var update_version: String?
    var update_button: ButtonConfiguration?
    var close_button: ButtonConfiguration?
}
class ButtonConfiguration: Encodable, Decodable {
    var is_allow: Int?
    var text: String?
}

class cooling_timefiguration: Encodable, Decodable{
    var is_allow : Int?
    var duration_sec : Int?
}

class ContinueFreeConfiguration: Encodable, Decodable{
    var is_allow : Int?
    var text1 : String?
    var text2 : String?
}

class ToolbarAds: Encodable, Decodable{
    var is_allow : Int?
    var icon : String?
    var navigation : String?
}

class PasswordPolicyConfigurations: Encodable, Decodable {
    
    var is_allow : Int?
    var description : String?
    var rule : String?
    
}

class RestorePurchaseConfiguration: Encodable, Decodable {
    
    var is_allow : Int?
    var heading : String?
    var btn : String?
    var text: String?
    
}

class RestoreSubscriptionConfiguration: Encodable, Decodable {
    
    var is_allow : Int?
    var text: String?
    
}



struct GenreConfigurations: Codable {
    let code: Int
    let result: Result

    struct Result: Codable {
        let category: [ModelCategory]

        struct ModelCategory: Codable {
            let title: String
            let id: String
            let index: String
        }
    }
}
