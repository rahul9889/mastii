//
//  ModelInnerConfig.swift
//  altb
//
//  Created by Racit on 04/03/23.
//

import Foundation


class ModelTroubleshoot: Encodable, Decodable {
    var troubleshoot : [String]?
}

class ModelTroubleshootInfo: Encodable, Decodable {
    var question : String = ""
    var is_allow = 1
    var answer : String = ""
}

class InnerAboutConfig: Encodable, Decodable {
    var term_of_use = ModelTermOfUse()
    var privacy_policy = ModelPrivacyPolicy()
}

class ModelTermOfUse: Encodable, Decodable {
    var text : String = ""
}

class ModelPrivacyPolicy: Encodable, Decodable {
    var text : String = ""
}

class InnerInvestorRelationsConfig: Encodable, Decodable {
    var type : String = ""
    var is_allow = 1
    var is_sub_category = 1
    var sub_category_list = Array<ModelInnerSubCategoryList>()
    //var data = Array<ModelTroubleshootInfo>()
}

class ModelInnerSubCategoryList: Encodable, Decodable {
    var name : String = ""
    var is_allow = 1
    var data = Array<ModelInnerSubCategoryListData>()
}

class ModelInnerSubCategoryListData: Encodable, Decodable {
    var text : String = ""
    var is_allow = 1
    var link : String = ""
}

class isAllowContent: Encodable, Decodable {
    
    var is_allow : Int?
}
