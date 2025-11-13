//
//  ModelRegionalLanguageList.swift
//  altb
//
//  Created by Rajeev on 26/11/22.
//

import Foundation

class ModelRegionalLanguageList : Encodable, Decodable {
    
    var is_allow: Int?
    var name : String? = ""
    var page_title : String? = ""
    var selected: Bool?
    
}
class language : Encodable, Decodable {
    
    var is_allow: Int?
    var text : String? = ""
    var type : String? = ""
    var url  : Bool?
    
}
